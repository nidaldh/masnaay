import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/models/return/return_info_response_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/providers/product_provider.dart';

class ReturnProvider extends BasePaymentProvider {
  // Core state
  final Map<ReturnProductModel, num> selectedProducts = {};
  final Map<ReturnProductModel, num> customPrices = {};
  final Map<ReturnProductModel, String> validationMessages = {};
  final TextEditingController totalController = TextEditingController();

  bool _isLoading = false;
  bool _isNoteOnly = false;
  ReturnType _returnType = ReturnType.customer;
  ContactModel? _selectedContact;
  String? _errorMessages;

  // Discount handling
  num _discount = 0;

  // Available returns list
  List<ReturnModel> _returns = [];
  bool _isLoadingReturns = false;
  String? _returnsError;

  // Getters
  @override
  bool get isLoading => _isLoading;
  bool get isNoteOnly => _isNoteOnly;
  ReturnType get returnType => _returnType;
  @override
  ContactModel? get selectedContact => _selectedContact;
  @override
  String? get errorMessages => _errorMessages;
  num get discount => _discount;
  List<ReturnModel> get returns => _returns;
  bool get isLoadingReturns => _isLoadingReturns;
  String? get returnsError => _returnsError;

  @override
  num get unpaidAmount => getFinalTotal();

  @override
  num get paymentTotal => getCashAmount + getChecksTotal + contactCredit;

  @override
  num get contactCredit {
    if (_selectedContact == null) return 0;
    final creditAmount = _selectedContact!.creditAmount;
    if (unpaidAmount < creditAmount) {
      return unpaidAmount;
    }
    return creditAmount;
  }

  // Setters
  void setReturnType(ReturnType type) {
    _returnType = type;
    notifyListeners();
  }

  void setSelectedContact(ContactModel? contact) {
    _selectedContact = contact;
    selectedContact = contact; // For base payment provider
    notifyListeners();
  }

  void setNoteOnly(bool noteOnly) {
    _isNoteOnly = noteOnly;
    if (noteOnly) {
      selectedProducts.clear();
      customPrices.clear();
      validationMessages.clear();
    }
    notifyListeners();
  }

  void setDiscount(num value) {
    _discount = value;
    notifyListeners();
  }

  // Product management
  void addProduct(ReturnProductModel product) {
    if (selectedProducts.containsKey(product)) {
      selectedProducts[product] = selectedProducts[product]! + 1;
    } else {
      selectedProducts[product] = 1;
    }
    validateProduct(product);
    notifyListeners();
  }

  void removeProduct(ReturnProductModel product) {
    selectedProducts.remove(product);
    customPrices.remove(product);
    validationMessages.remove(product);
    notifyListeners();
  }

  void setProductQuantity(ReturnProductModel product, num quantity) {
    if (quantity > 0) {
      selectedProducts[product] = quantity;
      validateProduct(product);
    } else {
      removeProduct(product);
    }
    notifyListeners();
  }

  void setCustomPrice(ReturnProductModel product, num price) {
    customPrices[product] = price;
    notifyListeners();
  }

  void validateProduct(ReturnProductModel product) {
    final quantity = selectedProducts[product] ?? 0;
    if (quantity <= 0) {
      validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر';
    } else {
      validationMessages.remove(product);
    }
  }

  // Calculations
  num getTotal() {
    if (_isNoteOnly) {
      return NumExt.fromString(totalController.text);
    }
    return selectedProducts.entries.fold(0, (total, entry) {
      final price = customPrices[entry.key] ?? entry.key.unitPrice;
      return total + (price * entry.value);
    });
  }

  num getFinalTotal() {
    return getTotal() - _discount;
  }

  // Validation
  bool validateReturn() {
    _errorMessages = null;
    validationMessages.clear();
    bool isValid = true;

    if (_selectedContact == null) {
      _errorMessages = 'يرجى اختيار جهة اتصال';
      isValid = false;
    }

    if (_isNoteOnly) {
      final total = NumExt.fromString(totalController.text);
      if (total <= 0) {
        _errorMessages = 'يرجى إدخال قيمة صحيحة للمجموع';
        isValid = false;
      }
    } else {
      if (selectedProducts.isEmpty) {
        _errorMessages = 'يرجى إضافة منتجات للمرتجع';
        isValid = false;
      } else {
        for (var entry in selectedProducts.entries) {
          var product = entry.key;
          var quantity = entry.value;

          if (quantity <= 0) {
            validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر';
            isValid = false;
          }
        }
      }
    }

    notifyListeners();
    return isValid;
  }

  // API calls
  Future<bool> submitReturn(
      BuildContext context, String notes, String date) async {
    if (!validateReturn()) return false;

    try {
      _isLoading = true;
      notifyListeners();

      final returnData = {
        'contact_id': _selectedContact!.id,
        'return_type': _returnType.name,
        'total_amount': getFinalTotal(),
        'sub_total': getTotal(),
        'discount': _discount,
        'notes': notes,
        'date': date,
        'is_note_only': _isNoteOnly,
        if (!_isNoteOnly)
          'products': selectedProducts.entries
              .map((e) => {
                    'product_id': e.key.productId,
                    'product_name': e.key.productName,
                    'quantity': e.value,
                    'unit_price': customPrices[e.key] ?? e.key.unitPrice,
                  })
              .toList(),
      };

      await ApiClient.post('/api/v1/returns', returnData);

      // Refresh related data
      if (context.mounted) {
        context.read<ProductProvider>().fetchProducts();
        context.read<ContactProvider>().fetchContacts();
      }

      clear();
      return true;
    } catch (e) {
      String errorMessage = 'حدث خطأ ما';

      if (e is DioException) {
        errorMessage = _extractErrorMessage(e, 'حدث خطأ في الاتصال');
      }

      errorSnackBar(context, errorMessage);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch returns list
  Future<void> fetchReturns() async {
    try {
      _isLoadingReturns = true;
      _returnsError = null;
      notifyListeners();

      final response = await ApiClient.get('/api/v1/returns');
      if (response.statusCode == 200) {
        _returns = (response.data['returns'] as List)
            .map((json) => ReturnModel.fromJson(json))
            .toList();
      }
    } catch (e) {
      if (e is DioException) {
        _returnsError = _extractErrorMessage(e, 'فشل في تحميل المرتجعات');
      } else {
        _returnsError = 'فشل في تحميل المرتجعات: ${e.toString()}';
      }
    } finally {
      _isLoadingReturns = false;
      notifyListeners();
    }
  }

  // Get return by ID
  Future<ReturnInfoResponseModel?> getReturnById(String returnId) async {
    try {
      final response = await ApiClient.get('/api/v1/returns/$returnId');
      if (response.statusCode == 200) {
        return ReturnInfoResponseModel.fromJson(response.data['return']);
      }
    } catch (e) {
      if (e is DioException) {
        debugPrint(
            'Error fetching return: ${_extractErrorMessage(e, "Unknown error")}');
      } else {
        debugPrint('Error fetching return: $e');
      }
    }
    return null;
  }

  // Delete return by ID
  Future<bool> deleteReturn(String returnId, BuildContext context) async {
    try {
      final response = await ApiClient.delete('/api/v1/returns/$returnId');
      if (response.statusCode == 200) {
        // Refresh the returns list after successful deletion
        await fetchReturns();

        // Refresh related data
        if (context.mounted) {
          context.read<ProductProvider>().fetchProducts();
          context.read<ContactProvider>().fetchContacts();
        }

        return true;
      }
    } catch (e) {
      String errorMessage = 'حدث خطأ في حذف المرتجع';

      if (e is DioException) {
        errorMessage = _extractErrorMessage(e, 'حدث خطأ في الاتصال');
      }

      if (context.mounted) {
        errorSnackBar(context, errorMessage);
      }
    }
    return false;
  }

  // Clear state
  void clear() {
    selectedProducts.clear();
    customPrices.clear();
    validationMessages.clear();
    totalController.clear();
    _selectedContact = null;
    selectedContact = null; // For base payment provider
    _returnType = ReturnType.customer;
    _isNoteOnly = false;
    _discount = 0;
    _errorMessages = null;

    // Clear payment provider state
    cashAmountController.clear();
    noteController.clear();
    checks.clear();
    selectedChecks.clear();
    availableChecks.clear();
    errorMessages = null;

    notifyListeners();
  }

  // Implement abstract methods from BasePaymentProvider
  @override
  Future<bool> addPayment({required BuildContext context}) async {
    // Return functionality doesn't typically involve payment processing
    // This is a placeholder implementation
    return true;
  }

  @override
  bool validatePayment() {
    // Return functionality doesn't typically require payment validation
    // This is a placeholder implementation
    return true;
  }

  @override
  void dispose() {
    totalController.dispose();
    super.dispose();
  }

  // Helper method to extract error message from FailedResponseModel
  String _extractErrorMessage(DioException e, String defaultMessage) {
    if (e.response?.data != null) {
      try {
        final failedResponse = FailedResponseModel.fromJson(e.response!.data);

        // If there are field-specific errors, format them
        if (failedResponse.errors.isNotEmpty) {
          final errorMessages = <String>[];
          failedResponse.errors.forEach((field, messages) {
            if (messages is List) {
              errorMessages.addAll(messages.cast<String>());
            } else if (messages is String) {
              errorMessages.add(messages);
            }
          });
          if (errorMessages.isNotEmpty) {
            return errorMessages.join('\n');
          }
        }

        // If there's a general message, use it
        if (failedResponse.message != null &&
            failedResponse.message!.isNotEmpty) {
          return failedResponse.message!;
        }

        // Fallback to response data message if available
        if (e.response!.data['message'] != null) {
          return e.response!.data['message'];
        }
      } catch (_) {
        // JSON parsing failed, try to get message directly
        if (e.response!.data is Map && e.response!.data['message'] != null) {
          return e.response!.data['message'];
        }
      }
    }

    // Return the DioException message or default message
    return e.message ?? defaultMessage;
  }
}
