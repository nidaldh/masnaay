import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:dio/dio.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';

class SalesProvider extends BasePaymentProvider {
  Map<ProductModel, num> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  @override
  String? errorMessages;
  bool showDiscountField = false;
  ContactModel? selectedContact;
  List<ProductModel> products = [];
  final TextEditingController searchController = TextEditingController();

  final TextEditingController discountAmountController =
      TextEditingController();

  // IPaymentProvider State
  bool _isLoading = false;

  // IPaymentProvider State
  List<PaymentEnum> _selectedPaymentMethods = []; // Prefixed with underscore
  Map<dynamic, CheckModel> _selectedChecks = {}; // Prefixed with underscore
  List<CheckModel> checks = []; // Explicitly declare checks

  @override
  bool get isLoading => _isLoading;

  @override
  num get unpaidAmount => requiredAmount;

  @override
  List<PaymentEnum> get selectedPaymentMethods =>
      _selectedPaymentMethods; // Use prefixed name

  @override
  Map<dynamic, CheckModel> get selectedChecks => _selectedChecks;

  @override
  ContactModel? get contact => selectedContact;

  // IPaymentProvider Calculated Getters
  @override
  num get paymentTotal => getPaidAmount;

  @override
  num get totalPaidAmount => getPaidAmount;

  @override
  num get getCashAmount {
    return double.tryParse(cashAmountController.text) ?? 0;
  }

  @override
  num get checksTotal {
    return checks.fold(0, (sum, check) => sum + check.amount);
  }

  final TextEditingController cashAmountController = TextEditingController();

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

  num get usedContactCredit {
    final credit = selectedContact?.balance ?? 0;
    if (credit < 0) {
      if (credit.abs() > netTotalPrice) {
        return netTotalPrice;
      } else {
        return credit.abs();
      }
    }
    return 0;
  }

  @override
  num get getUnpaidAmount {
    return requiredAmount;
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

  num get getPaidAmount {
    return getCashAmount + checksTotal;
  }

  @override
  num get remainingAmount {
    return requiredAmount - getPaidAmount;
  }

  num get requiredAmount {
    return netTotalPrice - usedContactCredit;
  }

  @override
  Future<bool> addPayment({bool fullyPaid = false}) async {
    if (!validatePayment()) {
      return false;
    }
    _isLoading = true;
    notifyListeners();
    try {
      Map paymentDetails = {};

      if (!fullyPaid) {
        paymentDetails = {'cash': getCashAmount};

        if (checks.isNotEmpty) {
          paymentDetails['checks'] = checks
              .map((check) => {
                    'bank_id': check.bank!.id,
                    'check_number': check.checkNumber,
                    'amount': check.amount,
                    'due_date': dateFormatter.format(check.dueDate!),
                    'issuer_name': check.issuerName,
                  })
              .toList();
        }
      } else {
        paymentDetails = {'cash': requiredAmount};
      }

      if (usedContactCredit > 0) {
        paymentDetails['contact_credit'] = usedContactCredit;
      }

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
        'totalDiscount': discountAmount, //todo: discount issue on bottom sheet
        'contact_id': selectedContact?.id,
        'name': selectedContact?.name,
        'paymentDetails': paymentDetails,
      };

      final response = await ApiClient.post('/api/v1/orders', order);

      if (response.statusCode == 200) {
        selectedProducts.clear();
        customPrices.clear();
        discountAmountController.clear();
        selectedContact = null;
        cashAmountController.clear();
        checks.clear();
        mainContext.read<ProductProvider>().fetchProducts();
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
          errorSnackBar(errorResponse.message ?? 'حدث خطأ ما');
        }
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> editOrder(orderId) async {
    if (!validatePayment(isEdit: true)) {
      return false;
    }
    _isLoading = true;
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
        successSnackBar('تم تعديل الطلب بنجاح');
        mainContext.read<ProductProvider>().fetchProducts();
        mainContext.pop();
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
          errorSnackBar(errorResponse.message ?? 'حدث خطأ ما');
        }
        errorMessages = errorResponse.message ?? 'حدث خطأ ما';
      } else {
        errorMessages = 'حدث خطأ ما';
        ApiClient.logError(e, s);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  void setProductQuantity(ProductModel product, num intQuantity) {
    selectedProducts[product] = intQuantity;
    notifyListeners();
  }

  @override
  bool validatePayment(
      {bool validateProductOnly = false, bool isEdit = false}) {
    errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    if (!isEdit) {
      for (var entry in selectedProducts.entries) {
        var product = entry.key;
        var quantity = entry.value;

        if (product.isCountable) {
          if (quantity > product.quantity) {
            validationMessages[product] =
                'الكمية المطلوبة ($quantity) تتجاوز الكمية المتاحة في المخزون (${product.quantity}).';
            isValid = false;
          } else if (quantity <= 0) {
            validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر.';
            isValid = false;
          }
        }
      }
    }
    if (!validateProductOnly) {
      if (discountAmount > getTotalPrice) {
        errorMessages = 'الخصم يجب أن يكون أقل من قيمة الفاتورة.';
        isValid = false;
      } else if (paymentTotal > requiredAmount && usedContactCredit == 0) {
        errorMessages =
            'المبلغ المدفوع يجب أن يكون أقل من أو يساوي قيمة الفاتورة.';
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

  @override
  void dispose() {
    cashAmountController.dispose();
    discountAmountController.dispose();
    searchController.dispose();
    super.dispose();
  }
}
