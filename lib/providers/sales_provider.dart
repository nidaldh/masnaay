import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/product/new_product_model.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:dio/dio.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';

enum PaymentEnum {
  cash,
  checks,
}

class SalesProvider extends PaymentProvider {
  Map<NewProductModel, int> selectedProducts = <NewProductModel, int>{};
  Map<NewProductModel, num> customPrices = <NewProductModel, num>{};
  Map<NewProductModel, String> validationMessages = <NewProductModel, String>{};
  String? errorMessages;
  bool showDiscountField = false;
  CustomerModel? selectedCustomer;
  List<NewProductModel> products = [];
  final TextEditingController searchController = TextEditingController();

  final TextEditingController discountAmountController =
      TextEditingController();

  SalesProvider({super.unpaidAmount});

  void initializeProducts(List<NewProductModel> initialProducts) {
    products = initialProducts;
    notifyListeners();
  }

  void addProduct(NewProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = selectedProducts[product]! + 1;
    } else {
      selectedProducts[product] = 1;
    }
    customPrices[product] = product.salePrice;
    notifyListeners();
  }

  void removeProduct(NewProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts.remove(product);
      customPrices.remove(product);
    }
    notifyListeners();
  }

  void setCustomPrice(NewProductModel product, num price) {
    customPrices[product] = price;
    notifyListeners();
  }

  get discountAmount {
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

  double get netTotalPrice {
    return getTotalPrice - discountAmount;
  }

  void setSelectedCustomer(CustomerModel? customer) {
    selectedCustomer = customer;
    notifyListeners();
  }

  num get getPaidAmount {
    return getCashAmount + checksTotal;
  }

  @override
  get remainingAmount {
    return netTotalPrice - getPaidAmount;
  }

  Future<bool> confirmSale({bool fullyPaid = false}) async {
    if (!validateSale()) {
      return false;
    }
    isLoading = true;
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
        paymentDetails = {'cash': netTotalPrice};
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
        'customerId': selectedCustomer?.id,
        'customerName': selectedCustomer?.name,
        'paymentDetails': paymentDetails,
      };

      final response = await ApiService().postRequest('/api/v1/orders', order);

      if (response.statusCode == 200) {
        selectedProducts.clear();
        customPrices.clear();
        discountAmountController.clear();
        selectedCustomer = null;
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
        ApiService().logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> editOrder(orderId) async {
    if (!validateSale(isEdit: true)) {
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

      final response =
          await ApiService().putRequest('/api/v1/orders/$orderId', order);

      if (response.statusCode == 200) {
        selectedProducts.clear();
        customPrices.clear();
        discountAmountController.clear();
        selectedCustomer = null;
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
        ApiService().logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  void setProductQuantity(NewProductModel product, int intQuantity) {
    selectedProducts[product] = intQuantity;
    notifyListeners();
  }

  bool validateSale({bool validateProductOnly = false, bool isEdit = false}) {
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
      } else if (paymentTotal > netTotalPrice) {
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
}
