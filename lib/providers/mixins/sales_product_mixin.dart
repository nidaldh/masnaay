import 'package:mahaly/models/product/product_model.dart';

/// Mixin for handling product selection and management in sales operations.
///
/// This mixin provides a comprehensive set of methods for managing product
/// selections, quantities, and pricing in a sales context. It encapsulates
/// all product-related state and operations to promote code reusability
/// and maintainability.
///
/// Features:
/// - Add/remove products from selection
/// - Manage product quantities and custom pricing
/// - Calculate total prices with validation
/// - Clear selections and handle state cleanup
mixin SalesProductMixin {
  /// Map of selected products with their quantities
  Map<ProductModel, num> get selectedProducts;

  /// Map of custom prices for selected products
  Map<ProductModel, num> get customPrices;

  /// Map of validation messages for each product
  Map<ProductModel, String> get validationMessages;

  /// Notify listeners of state changes (must be implemented by using class)
  void notifyListeners();

  /// Adds a product to the current selection.
  ///
  /// If the product is already selected, increments its quantity by 1.
  /// Otherwise, adds it with quantity 1 and sets its default sale price.
  ///
  /// [product] The product to add to the selection
  void addProduct(ProductModel product) {
    final bool wasEmpty = selectedProducts.isEmpty;
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = selectedProducts[product]! + 1;
    } else {
      selectedProducts[product] = 1;
      customPrices[product] = product.salePrice;
    }
    notifyListeners();
  }

  /// Removes a product completely from the selection.
  ///
  /// This clears the product's quantity, custom price, and any validation
  /// messages associated with it.
  ///
  /// [product] The product to remove from the selection
  void removeProduct(ProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts.remove(product);
      customPrices.remove(product);
      validationMessages.remove(product);
    }
    notifyListeners();
  }

  /// Sets the quantity for a specific product.
  ///
  /// If quantity is greater than 0, updates the product's quantity.
  /// If quantity is 0 or negative, removes the product from selection.
  ///
  /// [product] The product to update
  /// [quantity] The new quantity (must be > 0 to keep the product)
  void setProductQuantity(ProductModel product, num quantity) {
    if (quantity > 0) {
      selectedProducts[product] = quantity;
    } else {
      removeProduct(product);
    }
    notifyListeners();
  }

  /// Sets a custom price for a product.
  ///
  /// This overrides the product's default sale price for this transaction.
  /// The custom price will be used in all calculations.
  ///
  /// [product] The product to set custom price for
  /// [price] The custom price to set
  void setCustomPrice(ProductModel product, num price) {
    if (customPrices[product] != price) {
      customPrices[product] = price;
      notifyListeners();
    }
  }

  /// Calculates the total price of all selected products.
  ///
  /// Uses custom prices where available, otherwise falls back to
  /// the product's default sale price. Multiplies by quantity for each product.
  ///
  /// Returns the total price as a double
  double calculateTotalPrice() {
    double total = 0.0;
    selectedProducts.forEach((product, quantity) {
      num price = customPrices[product] ?? product.salePrice;
      total += price * quantity;
    });
    return total;
  }

  /// Clears all product selections and related data.
  ///
  /// This removes all selected products, custom prices, and validation
  /// messages. Use this when resetting the sale or starting fresh.
  void clearProductSelection() {
    selectedProducts.clear();
    customPrices.clear();
    validationMessages.clear();
    notifyListeners();
  }
}
