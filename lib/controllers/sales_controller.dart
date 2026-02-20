import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';

class SalesController extends GetxController {
  Map<ProductModel, int> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  bool isLoading = false;
  final authController = Get.find<AuthController>();
  num totalDiscount = 0;
  bool showDiscountField = false;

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

  Future<void> confirmSale() async {
    if (!validateSale()) {
      return;
    }
    isLoading = true;
    update(['totalPrice', 'invoiceTable']);
    try {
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
        'totalPrice': getTotalPrice(),
        'totalDiscount': totalDiscount,
        'date': Timestamp.now(),
      };

      // Save the order to Firestore
      await authController.storeRef.collection('orders').add(order);

      // Subtract the quantity from the product stock
      for (var entry in selectedProducts.entries) {
        ProductModel product = entry.key;
        int quantitySold = entry.value;
        await authController.storeRef
            .collection('products')
            .doc(product.id)
            .update({
          'quantity': FieldValue.increment(-quantitySold),
        });
      }
      selectedProducts.clear();
      customPrices.clear();
      totalDiscount = 0;

      Get.snackbar('تأكيد البيع', 'تم بيع المنتجات بنجاح.');
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تأكيد البيع.');
    } finally {
      isLoading = false;
      update(['totalPrice', 'invoiceTable']);
    }
  }

  void setProductQuantity(ProductModel product, int intQuantity) {
    if (intQuantity <= 0) {
      removeProduct(product);
    } else {
      selectedProducts[product] = intQuantity;
    }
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
            'يجب أن يكون سعر البيع أعلى من سعر التكلفة (${product.costPrice} شيكل).';
        isValid = false;
      }
      if (quantity > product.quantity) {
        validationMessages[product] =
            'الكمية المطلوبة ($quantity) تتجاوز الكمية المتاحة في المخزون (${product.quantity}).';
        isValid = false;
      }
    }

    update(['totalPrice', 'invoiceTable']);
    return isValid;
  }
}
