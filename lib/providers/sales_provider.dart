import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:dio/dio.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';

enum PaymentEnum {
  cash,
  checks,
}

class SalesProvider extends PaymentProvider {
  Map<ProductModel, int> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  String? errorMessages;
  num totalPrice = 0;
  bool showDiscountField = false;
  CustomerModel? selectedCustomer;
  List<RetailShopProductModel> products = [];
  final TextEditingController searchController = TextEditingController();

  final TextEditingController discountAmountController =
      TextEditingController();

  SalesProvider({super.unpaidAmount});

  void initializeProducts(List<RetailShopProductModel> initialProducts) {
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

      var order = {
        'products': selectedProducts.entries.map((entry) {
          String name = entry.key.name;
          if (entry.key is TiresAndRepairsProductModel) {
            final tiresAndRepairsProduct =
                entry.key as TiresAndRepairsProductModel;
            name =
                '${tiresAndRepairsProduct.name} / ${tiresAndRepairsProduct.brandName} / ${tiresAndRepairsProduct.status.name}';
          }
          Map<String, dynamic> product = {
            'productId': entry.key.id,
            'name': name,
            'quantity': entry.value,
            'price': customPrices[entry.key] ?? entry.key.salePrice,
            'costPrice': entry.key.costPrice,
          };
          if (entry.key.location != null && entry.key.location!.isNotEmpty) {
            product['location'] = entry.key.location;
          }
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

  void setProductQuantity(ProductModel product, int intQuantity) {
    selectedProducts[product] = intQuantity;
    notifyListeners();
  }

  bool validateSale({bool validateProductOnly = false}) {
    errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    for (var entry in selectedProducts.entries) {
      var product = entry.key;
      var quantity = entry.value;
      var salePrice = customPrices[product] ?? product.salePrice;

      if (salePrice < product.costPrice) {
        validationMessages[product] =
            'يجب أن يكون سعر البيع أعلى من سعر التكلفة (${product.costPrice} ₪).';
        isValid = false;
      }
      if (!((product is CarWashProductModel) && !product.countable) &&
          !((product is RestaurantProductModel) && !product.countable)) {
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
