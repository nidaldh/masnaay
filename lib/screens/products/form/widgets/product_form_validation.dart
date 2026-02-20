import 'package:easy_localization/easy_localization.dart';

class ProductFormValidation {
  /// Validates text input for required fields
  static String? validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }

  /// Validates numeric input for price fields
  static String? validatePrice(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }

    final price = double.tryParse(value);
    if (price == null || price < 0) {
      return 'pleaseEnterValidAmount'.tr();
    }

    return null;
  }

  /// Validates quantity input
  static String? validateQuantity(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }

    final quantity = int.tryParse(value);
    if (quantity == null || quantity < 0) {
      return 'quantityMustBeGreaterThanOrEqualToZero'.tr();
    }

    return null;
  }
}
