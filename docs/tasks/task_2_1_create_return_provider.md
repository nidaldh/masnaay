# Task 2.1: Create Return Provider

## 📋 Objective

Create the main return provider that manages return state, handles business logic, and integrates with the API service.

## 🗂️ Files to Create

### Create Return Provider

**File:** `lib/providers/return_provider.dart`

**Implementation:** This is a comprehensive provider following the existing `PurchaseProvider` pattern.

```dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

enum ReturnType { customerReturn, supplierReturn }

class ReturnProvider extends ChangeNotifier {
  // Return type and contact selection
  ReturnType _returnType = ReturnType.customerReturn;
  int? _selectedContactId;
  String? _selectedContactName;
  
  // Processing method
  bool _hasProducts = true;
  
  // Products and pricing
  final Map<ReturnProductModel, double> _selectedProducts = {};
  final Map<ReturnProductModel, double> _customPrices = {};
  final Map<ReturnProductModel, String> _validationMessages = {};
  
  // Manual entry fields
  final TextEditingController totalController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  
  // Discount functionality
  double _discount = 0;
  
  // Loading and error states
  bool _isLoading = false;
  bool _isLoadingReturns = false;
  String? _errorMessage;
  
  // Returns list
  List<ReturnModel> _returns = [];
  List<ReturnModel> _filteredReturns = [];
  
  // Getters
  ReturnType get returnType => _returnType;
  int? get selectedContactId => _selectedContactId;
  String? get selectedContactName => _selectedContactName;
  bool get hasProducts => _hasProducts;
  Map<ReturnProductModel, double> get selectedProducts => _selectedProducts;
  Map<ReturnProductModel, double> get customPrices => _customPrices;
  Map<ReturnProductModel, String> get validationMessages => _validationMessages;
  double get discount => _discount;
  bool get isLoading => _isLoading;
  bool get isLoadingReturns => _isLoadingReturns;
  String? get errorMessage => _errorMessage;
  List<ReturnModel> get returns => _returns;
  List<ReturnModel> get filteredReturns => _filteredReturns;
  
  String get returnTypeString => _returnType == ReturnType.customerReturn 
      ? 'customer_return' 
      : 'supplier_return';
  
  // Setters
  void setReturnType(ReturnType type) {
    _returnType = type;
    _clearContactSelection();
    notifyListeners();
  }
  
  void setSelectedContact(int contactId, String contactName) {
    _selectedContactId = contactId;
    _selectedContactName = contactName;
    notifyListeners();
  }
  
  void setHasProducts(bool value) {
    _hasProducts = value;
    if (!value) {
      _selectedProducts.clear();
      _customPrices.clear();
      _validationMessages.clear();
    }
    notifyListeners();
  }
  
  void setDiscount(double value) {
    _discount = value;
    notifyListeners();
  }
  
  // Product management methods
  void addProduct(PurchaseProductModel purchaseProduct) {
    final returnProduct = ReturnProductModel(
      productId: purchaseProduct.productId,
      productName: purchaseProduct.productName,
      quantity: 1,
      unitPrice: purchaseProduct.price,
    );
    
    if (!_selectedProducts.containsKey(returnProduct)) {
      _selectedProducts[returnProduct] = 1;
      _customPrices[returnProduct] = purchaseProduct.price;
    }
    notifyListeners();
  }
  
  void removeProduct(ReturnProductModel product) {
    _selectedProducts.remove(product);
    _customPrices.remove(product);
    _validationMessages.remove(product);
    notifyListeners();
  }
  
  void setProductQuantity(ReturnProductModel product, double quantity) {
    if (_selectedProducts.containsKey(product)) {
      _selectedProducts[product] = quantity;
      _validateProduct(product);
      notifyListeners();
    }
  }
  
  void setCustomPrice(ReturnProductModel product, double price) {
    _customPrices[product] = price;
    _validateProduct(product);
    notifyListeners();
  }
  
  void _validateProduct(ReturnProductModel product) {
    final quantity = _selectedProducts[product] ?? 0;
    if (quantity <= 0) {
      _validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر';
    } else {
      _validationMessages.remove(product);
    }
  }
  
  // Calculation methods
  double getSubTotal() {
    if (!_hasProducts) {
      return NumExt.fromString(totalController.text);
    }
    return _selectedProducts.entries.fold(0.0, (total, entry) {
      final price = _customPrices[entry.key] ?? entry.key.unitPrice;
      return total + (price * entry.value);
    });
  }
  
  double getFinalTotal() {
    return getSubTotal() - _discount;
  }
  
  // Validation
  bool _validateReturn() {
    _errorMessage = null;
    _validationMessages.clear();
    bool isValid = true;
    
    // Check contact selection
    if (_selectedContactId == null) {
      _errorMessage = 'يرجى اختيار العميل أو المورد';
      isValid = false;
    }
    
    // Check products if hasProducts is true
    if (_hasProducts) {
      if (_selectedProducts.isEmpty) {
        _errorMessage = 'يرجى إضافة منتج واحد على الأقل';
        isValid = false;
      }
      
      // Validate each product
      for (var entry in _selectedProducts.entries) {
        var product = entry.key;
        var quantity = entry.value;
        
        if (quantity <= 0) {
          _validationMessages[product] = 'الكمية يجب أن تكون أكبر من صفر';
          isValid = false;
        }
      }
    } else {
      // Check manual total
      if (getFinalTotal() <= 0) {
        _errorMessage = 'يرجى إدخال المبلغ الإجمالي';
        isValid = false;
      }
    }
    
    notifyListeners();
    return isValid;
  }
  
  // API Operations
  Future<bool> submitReturn(BuildContext context, {int? returnId}) async {
    if (!_validateReturn()) return false;
    
    try {
      _isLoading = true;
      notifyListeners();
      
      final returnData = {
        'return_type': returnTypeString,
        'contact_id': _selectedContactId,
        'total_amount': getFinalTotal(),
        'sub_total': getSubTotal(),
        'discount': _discount,
        'notes': notesController.text,
        'date': dateController.text.isEmpty 
            ? DateTime.now().toIso8601String().split('T')[0]
            : dateController.text,
        'has_products': _hasProducts,
        if (_hasProducts)
          'products': _selectedProducts.entries
              .map((e) => {
                    if (e.key.id != null) 'id': e.key.id,
                    'product_id': e.key.productId,
                    'product_name': e.key.productName,
                    'quantity': e.value,
                    'unit_price': _customPrices[e.key] ?? e.key.unitPrice,
                  })
              .toList(),
      };
      
      if (returnId != null) {
        await ApiClient.put('/api/v1/returns/$returnId', returnData);
      } else {
        await ApiClient.post('/api/v1/returns', returnData);
      }
      
      // Update related providers
      context.read<ProductProvider>().fetchProducts();
      context.read<ContactProvider>().fetchContacts();
      
      // Refresh returns list
      await fetchReturns();
      
      // Clear form
      clearForm();
      
      successSnackBar(context, 'تم حفظ الإرجاع بنجاح');
      return true;
      
    } catch (e) {
      if (e is DioException) {
        errorSnackBar(context, e.message ?? 'حدث خطأ ما');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> fetchReturns() async {
    try {
      _isLoadingReturns = true;
      notifyListeners();
      
      final response = await ApiClient.get('/api/v1/returns');
      final returnsData = response.data['returns'] as List;
      
      _returns = returnsData.map((json) => ReturnModel.fromJson(json)).toList();
      _filteredReturns = List.from(_returns);
      
    } catch (e) {
      debugPrint('Error fetching returns: $e');
    } finally {
      _isLoadingReturns = false;
      notifyListeners();
    }
  }
  
  Future<ReturnModel?> fetchReturnById(int returnId) async {
    try {
      final response = await ApiClient.get('/api/v1/returns/$returnId');
      return ReturnModel.fromJson(response.data);
    } catch (e) {
      debugPrint('Error fetching return details: $e');
      return null;
    }
  }
  
  Future<bool> deleteReturn(BuildContext context, int returnId) async {
    try {
      await ApiClient.delete('/api/v1/returns/$returnId');
      await fetchReturns();
      successSnackBar(context, 'تم حذف الإرجاع بنجاح');
      return true;
    } catch (e) {
      if (e is DioException) {
        errorSnackBar(context, e.message ?? 'حدث خطأ في حذف الإرجاع');
      }
      return false;
    }
  }
  
  // Filter methods
  void filterReturns(String query, {ReturnType? type}) {
    _filteredReturns = _returns.where((returnModel) {
      final matchesQuery = query.isEmpty ||
          returnModel.contactName.toLowerCase().contains(query.toLowerCase()) ||
          returnModel.notes?.toLowerCase().contains(query.toLowerCase()) == true;
      
      final matchesType = type == null ||
          (type == ReturnType.customerReturn && returnModel.isCustomerReturn) ||
          (type == ReturnType.supplierReturn && returnModel.isSupplierReturn);
          
      return matchesQuery && matchesType;
    }).toList();
    
    notifyListeners();
  }
  
  // Utility methods
  void clearForm() {
    _selectedContactId = null;
    _selectedContactName = null;
    _hasProducts = true;
    _selectedProducts.clear();
    _customPrices.clear();
    _validationMessages.clear();
    _discount = 0;
    totalController.clear();
    notesController.clear();
    dateController.text = DateTime.now().toIso8601String().split('T')[0];
    _errorMessage = null;
    notifyListeners();
  }
  
  void _clearContactSelection() {
    _selectedContactId = null;
    _selectedContactName = null;
  }
  
  void loadReturnForEdit(ReturnModel returnModel) {
    _returnType = returnModel.isCustomerReturn 
        ? ReturnType.customerReturn 
        : ReturnType.supplierReturn;
    _selectedContactId = returnModel.contactId;
    _selectedContactName = returnModel.contactName;
    _hasProducts = returnModel.hasProducts;
    _discount = returnModel.discount;
    notesController.text = returnModel.notes ?? '';
    dateController.text = returnModel.date;
    
    if (returnModel.hasProducts && returnModel.products != null) {
      _selectedProducts.clear();
      _customPrices.clear();
      
      for (var product in returnModel.products!) {
        _selectedProducts[product] = product.quantity;
        _customPrices[product] = product.unitPrice;
      }
    } else {
      totalController.text = returnModel.totalAmount.toString();
    }
    
    notifyListeners();
  }
  
  @override
  void dispose() {
    totalController.dispose();
    notesController.dispose();
    dateController.dispose();
    super.dispose();
  }
}
```

## 📋 Key Features

### State Management
- Return type selection (customer/supplier)
- Contact selection and validation
- Processing method selection (with products/note only)
- Product selection and quantity management
- Discount handling
- Loading states for async operations

### Business Logic
- Form validation for returns
- Total calculations (subtotal, discount, final total)
- Product validation (quantity > 0)
- Contact requirement validation

### API Integration
- Submit return (create/update)
- Fetch returns list
- Fetch individual return details
- Delete return operations
- Error handling with user feedback

### Data Management
- Returns list with filtering capabilities
- Product price customization
- Edit mode support
- Form clearing utilities

## ✅ Completion Criteria

- [ ] ReturnProvider class created with all required functionality
- [ ] Return type enum defined (customerReturn, supplierReturn)
- [ ] All state management methods implemented
- [ ] Product management methods implemented
- [ ] Validation logic implemented
- [ ] API integration methods implemented
- [ ] Error handling implemented
- [ ] Form management utilities implemented
- [ ] Filtering functionality implemented
- [ ] Edit mode support implemented
- [ ] Proper disposal of controllers

## 📝 Notes

- Provider follows the same architecture pattern as existing PurchaseProvider
- Includes comprehensive validation for both product and manual entry modes
- Supports both customer and supplier return types
- Integrates with existing ProductProvider and ContactProvider
- Includes proper error handling and user feedback
- Supports filtering and search capabilities for returns list

## 🔗 Dependencies

- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)
- Uses existing `ApiClient`, `NumberFormatter`, and `SnackBar` utilities
- Integrates with existing `ProductProvider` and `ContactProvider`

## ⏭️ Next Tasks

After completion, proceed to [Task 3.1: Create Return Type Selector Widget](./task_3_1_return_type_selector.md)
