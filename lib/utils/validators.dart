import 'package:mahaly/models/product/product_attributes.dart';

class Validators {
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }

    if (!RegExp(r'^5\d{8}$').hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف صحيح';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'يجب أن تكون كلمة المرور مكونة من 6 أحرف على الأقل';
    }
    return null;
  }

  static String? confirmPassword(String? value, newPassword) {
    if (value == null || value.isEmpty) {
      return 'الرجاء تأكيد كلمة المرور';
    }
    if (value != newPassword) {
      return 'كلمات المرور غير متطابقة';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'الرجاء إدخال الاسم';
    }
    if (value.length <= 3) {
      return 'الاسم يجب ان يكون اكثر من 3 احرف';
    }
    return null;
  }

  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) return 'يرجى إدخال القيمة';
    if (double.tryParse(value) == null) return 'قيمة غير صالحة';
    return null;
  }

  static String? validateInventory(String? value) {
    if (value == null || value.isEmpty) return 'يرجى إدخال الكمية';
    if (int.tryParse(value) == null) return 'يجب أن تكون قيمة رقمية';
    return null;
  }

  static String? validateField(ProductAttribute attribute, String? value) {
    if (attribute.isMandatory && (value == null || value.isEmpty)) {
      return 'هذه الخانة مطلوبة';
    }
    return null;
  }

  static String? validateNumber(ProductAttribute attribute, String? value,
      {required bool isDouble}) {
    if (attribute.isMandatory && (value == null || value.isEmpty)) {
      return 'هذه الخانة مطلوبة';
    }
    if (value != null && value.isNotEmpty) {
      if (isDouble) {
        if (double.tryParse(value) == null) return 'الرجاء إدخال رقم عشري صحيح';
      } else {
        if (int.tryParse(value) == null) return 'الرجاء إدخال رقم صحيح';
      }
    }
    return null;
  }

  static String? validateDropdown(ProductAttribute attribute, String? value) {
    if (attribute.isMandatory && value == null) {
      return 'هذه الخانة مطلوبة';
    }
    return null;
  }

}
