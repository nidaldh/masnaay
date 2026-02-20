import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/models/product_model.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';

import 'package:stocktaking/models/customer_model.dart';

class SalesController extends GetxController {
  Map<ProductModel, int> selectedProducts = <ProductModel, int>{};
  Map<ProductModel, num> customPrices = <ProductModel, num>{};
  Map<ProductModel, String> validationMessages = <ProductModel, String>{};
  bool isLoading = false;
  final authController = Get.find<AuthController>();
  num totalDiscount = 0;
  bool showDiscountField = false;
  CustomerModel? selectedCustomer;
  num paidAmount = 0;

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
      List<OrderTransactionModel> transaction = [];
      if (paidAmount == total) {
        transaction.add(OrderTransactionModel(
          paidAmount: total,
          date: Timestamp.now(),
        ));
      } else {
        transaction.add(OrderTransactionModel(
          paidAmount: paidAmount,
          date: Timestamp.now(),
        ));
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
        'date': Timestamp.now(),
        'customerId': selectedCustomer?.id,
        'customerName': selectedCustomer?.name,
        'paidAmount': paidAmount,
        'transactions': transaction.map((t) => t.toMap()).toList(),
      };

      // Save the order to Firestore
      final id = await authController.storeRef.collection('orders').add(order);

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

      if (selectedCustomer != null) {
        await authController.storeRef
            .collection('customers')
            .doc(selectedCustomer!.id)
            .collection('orders')
            .doc(id.id)
            .set({
          'total': total,
          'paidAmount': paidAmount,
          'createdOn': DateTime.now(),
        });
      }
      selectedProducts.clear();
      customPrices.clear();
      totalDiscount = 0;
      selectedCustomer = null;
      paidAmount = 0;

      Get.snackbar('تأكيد البيع', 'تم بيع المنتجات بنجاح.');
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء تأكيد البيع.');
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
            'يجب أن يكون سعر البيع أعلى من سعر التكلفة (${product.costPrice} شيكل).';
        isValid = false;
      }
      if (quantity > product.quantity) {
        validationMessages[product] =
            'الكمية المطلوبة ($quantity) تتجاوز الكمية المتاحة في المخزون (${product.quantity}).';
        isValid = false;
      } else if (quantity <= 0) {
        validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر.';
        isValid = false;
      }
    }

    update(['totalPrice', 'invoiceTable']);
    return isValid;
  }
}
