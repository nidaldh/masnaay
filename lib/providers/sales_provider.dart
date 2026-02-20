import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/api_uris.dart';

// import 'package:mahaly/main.dart'; // Removed mainContext import
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:dio/dio.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart'; // Added import for PaymentState
import 'package:provider/provider.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';

class SalesProvider extends BasePaymentProvider {
  Map<ProductModel, num> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  bool showDiscountField = false;
  List<ProductModel> products = [];
  final TextEditingController searchController = TextEditingController();

  final TextEditingController discountAmountController =
      TextEditingController();

  final OfflineService _offlineService = OfflineService();

  @override
  num get unpaidAmount {
    return netTotalPrice;
  }

  @override
  num get paymentTotal {
    return getCashAmount + getChecksTotal + contactCredit;
  }

  @override
  num get contactCredit {
    if (selectedContact == null) {
      return 0;
    }

    final creditAmount = selectedContact!.creditAmount;

    if (unpaidAmount < creditAmount) {
      return unpaidAmount;
    }

    return creditAmount;
  }

  SalesProvider();

  void initializeProducts(List<ProductModel> initialProducts) {
    products = initialProducts;
    notifyListeners();
  }

  void addProduct(ProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = selectedProducts[product]! + 1;
    } else {
      selectedProducts[product] = 1;
    }

    customPrices[product] = product.salePrice;
    notifyListeners();
  }

  void removeProduct(ProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts.remove(product);
      customPrices.remove(product);
    }
    notifyListeners();
  }

  void setCustomPrice(ProductModel product, num price) {
    customPrices[product] = price;
    notifyListeners();
  }

  num get discountAmount {
    return discountAmountController.text.isNotEmpty
        ? double.tryParse(discountAmountController.text) ?? 0
        : 0;
  }

  void toggleDiscountField() {
    showDiscountField = !showDiscountField;
    notifyListeners();
  }

  double get getTotalPrice {
    double total = 0.0;
    selectedProducts.forEach((product, quantity) {
      num price = customPrices[product] ?? product.salePrice;
      total += price * quantity;
    });
    return total;
  }

  num get netTotalPrice {
    return getTotalPrice - discountAmount;
  }

  void setSelectedContact(ContactModel? contact) {
    selectedContact = contact;
    notifyListeners();
  }

  @override
  num get remainingAmount {
    return requiredAmount - paymentTotal;
  }

  @override
  num get requiredAmount {
    return netTotalPrice - contactCredit;
  }

  @override
  Future<bool> addPayment({
    required BuildContext context,
    PaymentState paymentState = PaymentState.fullyPaid,
  }) async {
    if (!validatePayment()) {
      return false;
    }
    isLoading = true;
    notifyListeners();
    try {
      if (paymentState == PaymentState.fullyPaid) {
        cashAmountController.text = requiredAmount.toString();
      } else if (paymentState == PaymentState.notPaid) {
        cashAmountController.text = '0';
      }

      Map paymentDetails = preparePaymentDetails(useCredit: true);
      final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];
      var order = {
        'products': selectedProducts.entries.map((entry) {
          String name = entry.key.name +
              invoiceAttributes.map((attribute) {
                if (entry.key.attributes[attribute.key] == null) return '';
                final value = entry.key.attributes[attribute.key];
                return " /$value";
              }).join('  ');
          Map<String, dynamic> product = {
            'productId': entry.key.id,
            'name': name,
            'quantity': entry.value,
            'price': customPrices[entry.key] ?? entry.key.salePrice,
            'costPrice': entry.key.costPrice,
          };
          return product;
        }).toList(),
        'totalPrice': netTotalPrice,
        'totalDiscount': discountAmount,
        'contact_id': selectedContact?.id,
        'name': selectedContact?.name,
        'paymentDetails': paymentDetails,
        "notes": noteController.text,
        'payment_status': paymentState.name,
      };

      if (_shouldCreateSaleOnline()) {
        // Online: Create sale via API
        await _createSaleOnline(order);
        _resetSaleForm(context);
        successSnackBar(context, 'تم إضافة الطلب بنجاح');
        return true;
      } else {
        // Offline: Queue for later sync (only if offline is supported)
        await _createSaleOffline(order);
        _resetSaleForm(context);
        successSnackBar(context, 'تم إضافة الطلب (بانتظار الاتصال)');
        return true;
      }
    } catch (e, s) {
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        if (errorResponse.errors.containsKey('products')) {
          if (errorResponse.errors['products'].isEmpty) {
            errorMessages = errorResponse.message ?? 'حدث خطأ ما';
          }
          if (errorResponse.errors['products'] is String) {
            errorMessages = errorResponse.errors['products'];
          } else {
            errorResponse.errors['products'].forEach((productId, errorMessage) {
              final product = selectedProducts.keys
                  .firstWhere((product) => product.id == productId);
              validationMessages[product] = errorMessage;
            });
          }
          errorSnackBar(context, errorResponse.message ?? 'حدث خطأ ما');
        }
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> editOrder(BuildContext context, dynamic orderId) async {
    // Added context, changed orderId type
    if (!validatePayment(isEdit: true)) {
      return false;
    }
    isLoading = true;
    notifyListeners();
    try {
      final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];
      var order = {
        'products': selectedProducts.entries.map((entry) {
          String name = entry.key.name +
              invoiceAttributes.map((attribute) {
                if (entry.key.attributes[attribute.key] == null) return '';
                final value = entry.key.attributes[attribute.key];
                return " /$value";
              }).join('  ');
          Map<String, dynamic> product = {
            'productId': entry.key.id,
            'name': name,
            'quantity': entry.value,
            'price': customPrices[entry.key] ?? entry.key.salePrice,
            'costPrice': entry.key.costPrice,
          };
          return product;
        }).toList(),
        'totalPrice': netTotalPrice,
        'totalDiscount': discountAmount,
      };

      final response = await ApiClient.put('/api/v1/orders/$orderId', order);

      if (response.statusCode == 200) {
        selectedProducts.clear();
        customPrices.clear();
        discountAmountController.clear();
        selectedContact = null;
        cashAmountController.clear();
        checks.clear();
        noteController.clear();
        successSnackBar(context, 'تم تعديل الطلب بنجاح'); // Added context
        context.read<ProductProvider>().fetchProducts(); // Added context
        GoRouter.of(context).pop(); // Used GoRouter.of(context)
        return true;
      }
      final errorResponse = FailedResponseModel.fromJson(response.data);
      if (errorResponse.errors.containsKey('products')) {
        errorResponse.errors['products'].forEach((productId, errorMessage) {
          final product = selectedProducts.keys
              .firstWhere((product) => product.id == productId);
          validationMessages[product] = errorMessage;
        });
      }
      // Show error message
      // Consider showing errorResponse.message if available
      errorSnackBar(
          context, errorResponse.message ?? 'فشل تعديل الطلب'); // Added context
      return false;
    } catch (e, s) {
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        if (errorResponse.errors.containsKey('products')) {
          errorResponse.errors['products'].forEach((productId, errorMessage) {
            final product = selectedProducts.keys
                .firstWhere((product) => product.id == productId);
            validationMessages[product] = errorMessage;
          });
          errorSnackBar(
              context, errorResponse.message ?? 'حدث خطأ ما'); // Added context
        }
        errorMessages = errorResponse.message ?? 'حدث خطأ ما';
      } else {
        errorMessages = 'حدث خطأ ما';
        ApiClient.logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  void setProductQuantity(ProductModel product, num intQuantity) {
    selectedProducts[product] = intQuantity;
    notifyListeners();
  }

  @override
  bool validatePayment({
    bool validateProductOnly = false,
    bool isEdit = false,
  }) {
    errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    if (!isEdit) {
      // for (var entry in selectedProducts.entries) {
      //   // var product = entry.key;
      //   // var quantity = entry.value;
      //
      //   // if (product.isCountable) {
      //   //   if (quantity > product.quantity) {
      //   //     validationMessages[product] =
      //   //         'الكمية المطلوبة ($quantity) تتجاوز الكمية المتاحة في المخزون (${product.quantity}).';
      //   //     isValid = false;
      //   //   } else if (quantity <= 0) {
      //   //     validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر.';
      //   //     isValid = false;
      //   //   }
      //   // }
      // }
    }
    if (!validateProductOnly) {
      if (discountAmount > getTotalPrice) {
        errorMessages = 'الخصم يجب أن يكون أقل من قيمة الفاتورة.';
        isValid = false;
      } else if (discountAmount < 0) {
        errorMessages = 'الخصم يجب أن يكون أكبر من صفر.';
        isValid = false;
      } else if (validationMessages.isNotEmpty) {
        isValid = false;
        errorMessages = 'الرجاء التأكد من البيانات المدخلة.';
      }
    }
    notifyListeners();
    return isValid;
  }

  void handleCashAmountChange() {
    notifyListeners();
  }

  @override
  void dispose() {
    cashAmountController.dispose();
    discountAmountController.dispose();
    searchController.dispose();
    noteController.dispose(); // Ensure noteController is disposed
    super.dispose();
  }

  /// Determine if sale should be created online
  bool _shouldCreateSaleOnline() {
    final isConnected = _offlineService.connectivityService.isConnected;

    // If offline is not supported, always try online
    if (!OfflineFeatureHelper.isModuleOfflineSupported('sales')) {
      return true;
    }

    // If connected, prefer online
    return isConnected;
  }

  /// Create sale online via API
  Future<void> _createSaleOnline(Map<String, dynamic> order) async {
    await ApiClient.post(ApiUris.sales, order);
    OfflineFeatureHelper.logOfflineOperation(
        'sales', 'created_online', 'Sale created via API');
  }

  /// Create sale offline (queue for sync)
  Future<void> _createSaleOffline(Map<String, dynamic> order) async {
    if (!OfflineFeatureHelper.isModuleOfflineSupported('sales')) {
      throw Exception(OfflineFeatureHelper.getOfflineDisabledMessage(
          'create sale',
          module: 'sales'));
    }

    await _offlineService.addToQueue(
      OperationType.create,
      'sales',
      order,
    );
    OfflineFeatureHelper.logOfflineOperation(
        'sales', 'queued_offline', 'Sale queued for sync');
  }

  /// Reset sale form after successful creation
  void _resetSaleForm(BuildContext context) {
    selectedProducts.clear();
    customPrices.clear();
    discountAmountController.clear();
    selectedContact = null;
    cashAmountController.clear();
    checks.clear();
    noteController.clear();
    context.read<ProductProvider>().fetchProducts();
  }
}
