import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

// import 'package:mahaly/main.dart'; // Removed mainContext import
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';

import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

class PurchaseProvider extends ChangeNotifier {
  final Map<PurchaseProductModel, num> selectedProducts = {};
  final Map<PurchaseProductModel, num> customPrices = {};
  final Map<PurchaseProductModel, String> validationMessages = {};
  final TextEditingController totalController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  bool isLoading = false;
  bool hasProducts = true;
  String? errorMessages;

  // Add discount field

  // Add getter and setter
  num get discount {
    return num.tryParse(discountController.text) ?? 0;
  }

  // Add method to calculate final total after discount
  num getFinalTotal() {
    return getTotal() - discount;
  }

  void toggleHasProducts(bool value) {
    hasProducts = !value;
    if (!hasProducts) {
      selectedProducts.clear();
      customPrices.clear();
      validationMessages.clear();
    }
    notifyListeners();
  }

  void addProduct(PurchaseProductModel product) {
    if (!selectedProducts.containsKey(product)) {
      selectedProducts[product] = 1;
      customPrices[product] = product.price;
    }
    notifyListeners();
  }

  void removeProduct(PurchaseProductModel product) {
    selectedProducts.remove(product);
    customPrices.remove(product);
    validationMessages.remove(product);
    notifyListeners();
  }

  void setProductQuantity(PurchaseProductModel product, num quantity) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = quantity;
      validateProduct(product);
      notifyListeners();
    }
  }

  void setCustomPrice(PurchaseProductModel product, num price) {
    customPrices[product] = price;
    validateProduct(product);
    notifyListeners();
  }

  void validateProduct(PurchaseProductModel product) {
    final quantity = selectedProducts[product] ?? 0;
    if (quantity <= 0) {
      validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر';
    } else {
      validationMessages.remove(product);
    }
  }

  num getTotal() {
    if (hasProducts == false) {
      return NumExt.fromString(totalController.text);
    }
    return selectedProducts.entries.fold(0, (total, entry) {
      final price = customPrices[entry.key] ?? entry.key.price;
      return total + (price * entry.value);
    });
  }

  Future<bool> submitPurchase(
    BuildContext context, // Added context
    String vendorId,
    String notes,
    String date, {
    dynamic purchaseId, // Changed from purchaseId to dynamic to match usage
    bool? hasProducts,
  }) async {
    // Set hasProducts from parameter or use the class property
    if (hasProducts != null) {
      this.hasProducts = hasProducts;
    }

    if (this.hasProducts && selectedProducts.isEmpty) return false;

    if (validatePurchaseOrder() == false) return false;

    try {
      isLoading = true;
      notifyListeners();

      final purchaseData = {
        'total': getFinalTotal(),
        'sub_total': getTotal(),
        'discount': discount,
        'notes': notes,
        'date': date,
        if (this.hasProducts)
          'products': selectedProducts.entries
              .map((e) => {
                    if (e.key.id != null) 'id': e.key.id,
                    'product_id': e.key.productId,
                    'product_name': e.key.productName,
                    'quantity': e.value,
                    'price': customPrices[e.key] ?? e.key.price,
                  })
              .toList(),
      };

      if (purchaseId != null) {
        await ApiClient.put(
          '/api/v1/contacts/$vendorId/purchase/$purchaseId',
          purchaseData,
        );
      } else {
        await ApiClient.post(
          '/api/v1/contacts/$vendorId/purchase',
          purchaseData,
        );
        // Use context to read providers
        if (context.mounted) {
          context.read<ProductProvider>().fetchProducts();
        }
      }

      selectedProducts.clear();
      customPrices.clear();
      validationMessages.clear();
      totalController.clear();
      discountController.clear();
      // Use context to read providers
      if (context.mounted) {
        context.read<ContactProvider>().fetchPurchases(vendorId);
        context.read<ContactProvider>().fetchVendorById(vendorId);
        context.read<ContactProvider>().fetchContacts();
      }
      return true;
    } catch (e) {
      if (e is DioException) {
        if (context.mounted) {
          errorSnackBar(context, e.message ?? 'حدث خطأ ما'); // Added context
        }
      }
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  bool validatePurchaseOrder() {
    errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    for (var entry in selectedProducts.entries) {
      var product = entry.key;
      var quantity = entry.value;

      if (quantity <= 0) {
        validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر.';
        isValid = false;
      }
    }
    notifyListeners();
    return isValid;
  }

  void clear() {
    selectedProducts.clear();
    customPrices.clear();
    validationMessages.clear();
    notifyListeners();
  }
}
