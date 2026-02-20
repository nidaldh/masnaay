import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/resto_product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/product/tires_and_repairs_product_model.dart';

import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/utils/api_serice.dart';

class SalesController extends GetxController {
  Map<ProductModel, int> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  bool isLoading = false;
  num totalDiscount = 0;
  bool showDiscountField = false;
  CustomerModel? selectedCustomer;
  num paidAmount = 0;

  //todo edit order date and customer name

  void addProduct(ProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = selectedProducts[product]! + 1;
    } else {
      selectedProducts[product] = 1;
    }
    customPrices[product] = product.salePrice;
    update(['totalPrice', 'invoiceTable']);
  }

  void removeProduct(ProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts.remove(product);
      customPrices.remove(product);
    }
    update(['totalPrice', 'invoiceTable']);
  }

  void setCustomPrice(ProductModel product, num price) {
    customPrices[product] = price;
    update(['totalPrice']);
  }

  void setTotalDiscount(num discount) {
    totalDiscount = discount;
    update(['totalPrice']);
  }

  void toggleDiscountField() {
    showDiscountField = !showDiscountField;
    update(['totalPrice', 'invoiceTable']);
  }

  double getTotalPrice() {
    double total = 0.0;
    selectedProducts.forEach((product, quantity) {
      num price = customPrices[product] ?? product.salePrice;
      total += price * quantity;
    });
    total -= totalDiscount;
    return total;
  }

  void setSelectedCustomer(CustomerModel? customer) {
    selectedCustomer = customer;
    update(['selectedCustomer']);
  }

  void setPaidAmount(num amount) {
    paidAmount = amount;
    update(['totalPrice']);
  }

  Future<void> confirmSale() async {
    if (!validateSale()) {
      return;
    }
    isLoading = true;
    update(['totalPrice', 'invoiceTable']);
    try {
      final total = getTotalPrice();
      if (selectedCustomer == null) {
        paidAmount = total;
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
        'totalPrice': total,
        'totalDiscount': totalDiscount,
        'customerId': selectedCustomer?.id,
        'customerName': selectedCustomer?.name,
        'paidAmount': paidAmount,
      };

      final response = await ApiService().postRequest('/api/orders', order);

      if (response.statusCode == 200) {
        selectedProducts.clear();
        customPrices.clear();
        totalDiscount = 0;
        selectedCustomer = null;
        paidAmount = 0;
        Get.find<ProductController>().refreshProducts();
        // Get.snackbar('تأكيد البيع', 'تم بيع المنتجات بنجاح.');
      } else {
        final errorResponse = FailedResponseModel.fromJson(response.data);
        if (errorResponse.errors.containsKey('products')) {
          errorResponse.errors['products'].forEach((productId, errorMessage) {
            final product = selectedProducts.keys
                .firstWhere((product) => product.id == productId);
            validationMessages[product] = errorMessage;
          });
        }
        Get.snackbar('خطأ', 'حدث خطأ أثناء تأكيد البيع.');
      }
    } catch (e, s) {
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        if (errorResponse.errors.containsKey('products')) {
          errorResponse.errors['products'].forEach((productId, errorMessage) {
            final product = selectedProducts.keys
                .firstWhere((product) => product.id == productId);
            validationMessages[product] = errorMessage;
          });
        }
      } else {
        ApiService().logError(e, s);
        Get.snackbar('خطأ', 'حدث خطأ أثناء تأكيد البيع.');
      }
    } finally {
      isLoading = false;
      update(['totalPrice', 'invoiceTable']);
    }
  }

  void setProductQuantity(ProductModel product, int intQuantity) {
    selectedProducts[product] = intQuantity;
    update(['totalPrice']);
  }

  bool validateSale() {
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

    update(['totalPrice', 'invoiceTable']);
    return isValid;
  }
}
