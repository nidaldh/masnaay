import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting display
import 'package:mahaly/models/product/product_model.dart'; // For ProductAutocompleteField
import 'package:mahaly/providers/product_transformation_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart'; // Added
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/transformations/ui/create_transformation_mobile_layout.dart'; // Added
import 'package:mahaly/screens/transformations/ui/create_transformation_desktop_layout.dart'; // Added

// Enum for Cost Allocation Method
enum CostAllocationMethod { equal_weight, proportional_quantity }

// Helper class to manage state for each input/output row
class TransformationItem {
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  ProductModel? selectedProduct;
  bool _isDisposed = false;

  TransformationItem({this.selectedProduct}) {
    // Initialize search controller if a product is pre-selected
    if (selectedProduct != null) {
      searchController.text = selectedProduct!.name;
    }
  }

  // Check if controller is disposed
  bool get isDisposed => _isDisposed;

  // Safely get text from controllers
  String get searchText => _isDisposed ? '' : searchController.text;

  String get quantityText => _isDisposed ? '' : quantityController.text;

  // Safely set text in controllers
  void setSearchText(String text) {
    if (!_isDisposed) {
      searchController.text = text;
    }
  }

  void setQuantityText(String text) {
    if (!_isDisposed) {
      quantityController.text = text;
    }
  }

  // Dispose controllers when done
  void dispose() {
    if (!_isDisposed) {
      quantityController.dispose();
      searchController.dispose();
      _isDisposed = true;
    }
  }
}

class CreateTransformationScreen extends StatefulWidget {
  const CreateTransformationScreen({super.key});

  @override
  State<CreateTransformationScreen> createState() =>
      _CreateTransformationScreenState();
}

class _CreateTransformationScreenState
    extends State<CreateTransformationScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  final CostAllocationMethod _selectedMethod =
      CostAllocationMethod.proportional_quantity;
  final _notesController = TextEditingController();

  // Add error state variables
  String? _inputError;
  String? _outputError;
  String? _generalError;

  final List<TransformationItem> _inputs = [
    TransformationItem()
  ]; // Start with one input row
  final List<TransformationItem> _outputs = [
    TransformationItem()
  ]; // Start with one output row

  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    for (var item in _inputs) {
      item.dispose();
    }
    for (var item in _outputs) {
      item.dispose();
    }
    super.dispose();
  }

  // --- Product Selection Handlers ---
  void _handleInputProductSelected(
      ProductModel product, TransformationItem item) {
    setState(() {
      item.selectedProduct = product;
      item.setSearchText(product.name);
    });
  }

  void _handleOutputProductSelected(
      ProductModel product, TransformationItem item) {
    setState(() {
      item.selectedProduct = product;
      item.setSearchText(product.name);
    });
  }

  // --- Helper Methods ---
  Future<void> _selectDate(BuildContext context) async {
    // Use initDate instead of initialDate
    final DateTime? picked =
        await showAppDatePicker(context, initDate: _selectedDate);
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _addInputRow() {
    setState(() {
      _inputs.add(TransformationItem());
    });
  }

  void _removeInputRow(int index) {
    if (_inputs.length > 1) {
      setState(() {
        _inputs.removeAt(index);
      });
    } else {
      errorSnackBar('لا يمكن إزالة آخر عنصر إدخال.'); // Arabic Error
    }
  }

  void _addOutputRow() {
    setState(() {
      _outputs.add(TransformationItem());
    });
  }

  void _removeOutputRow(int index) {
    if (_outputs.length > 1) {
      // Keep at least one row
      setState(() {
        // _outputs[index].dispose(); // Dispose controllers before removing
        _outputs.removeAt(index);
      });
    } else {
      errorSnackBar('لا يمكن إزالة آخر عنصر إخراج.'); // Arabic Error
    }
  }

  // Simple double validator (with Arabic messages)
  String? validateDouble(String? value,
      {bool isRequired = false, bool allowZero = true}) {
    if (value == null || value.isEmpty) {
      return isRequired ? 'هذا الحقل مطلوب' : null; // Arabic Required
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'الرجاء إدخال رقم صالح'; // Arabic Invalid Number
    }
    if (!allowZero && number == 0) {
      return 'يجب أن تكون الكمية أكبر من صفر'; // Arabic Must be > 0
    }
    return null;
  }

  Future<void> _submitForm() async {
    // Reset error states
    setState(() {
      _generalError = null;
      _inputError = null;
      _outputError = null;
    });

    if (!_formKey.currentState!.validate()) {
      setState(() {
        _generalError = 'الرجاء إصلاح الأخطاء في النموذج.';
      });
      return;
    }

    // Validate inputs
    bool inputsValid = true;
    List<Map<String, dynamic>> inputData = [];

    for (var item in _inputs) {
      if (item.selectedProduct == null ||
          item.quantityText.isEmpty ||
          (double.tryParse(item.quantityText) ?? 0) <= 0) {
        inputsValid = false;
        break;
      }
      inputData.add({
        'product_id': item.selectedProduct!.id,
        'quantity': double.parse(item.quantityText),
      });
    }

    if (!inputsValid) {
      setState(() {
        _inputError =
            'الرجاء تحديد منتج وإدخال كمية صالحة لجميع عناصر الإدخال.';
      });
      return;
    }

    // Validate outputs
    bool outputsValid = true;
    List<Map<String, dynamic>> outputData = [];

    for (var item in _outputs) {
      if (item.selectedProduct == null ||
          item.quantityText.isEmpty ||
          (double.tryParse(item.quantityText) ?? 0) <= 0) {
        outputsValid = false;
        break;
      }
      outputData.add({
        'product_id': item.selectedProduct!.id,
        'quantity': double.parse(item.quantityText),
      });
    }

    if (!outputsValid) {
      setState(() {
        _outputError =
            'الرجاء تحديد منتج وإدخال كمية صالحة لجميع عناصر الإخراج.';
      });
      return;
    }

    setState(() => _isLoading = true);

    final provider =
        Provider.of<ProductTransformationProvider>(context, listen: false);
    final success = await provider.createTransformation(
      transformationDate: _selectedDate,
      costAllocationMethod: _selectedMethod.name,
      notes: _notesController.text,
      inputs: inputData,
      outputs: outputData,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      successSnackBar('تم إنشاء التحويل بنجاح!');
      Navigator.pop(context, true);
    } else if (mounted) {
      setState(() {
        _generalError = provider.error ?? 'فشل إنشاء التحويل.';
      });
    }
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'إنشاء تحويل منتج', // Arabic Title
      body: ResponsiveBuilder(
        mobileBuilder: (context) => CreateTransformationMobileLayout(
          formKey: _formKey,
          selectedDate: _selectedDate,
          selectDate: _selectDate,
          notesController: _notesController,
          inputs: _inputs,
          outputs: _outputs,
          addInputRow: _addInputRow,
          removeInputRow: _removeInputRow,
          addOutputRow: _addOutputRow,
          removeOutputRow: _removeOutputRow,
          isLoading: _isLoading,
          submitForm: _submitForm,
          generalError: _generalError,
          inputError: _inputError,
          outputError: _outputError,
          validateDouble: validateDouble,
          // Pass the single handler for mobile, it will be ignored in the layout but needed wiring
          onProductSelected:
              _handleInputProductSelected, // Or _handleOutputProductSelected, doesn't matter much here
        ),
        desktopBuilder: (context) => CreateTransformationDesktopLayout(
          formKey: _formKey,
          selectedDate: _selectedDate,
          selectDate: _selectDate,
          notesController: _notesController,
          inputs: _inputs,
          outputs: _outputs,
          addInputRow: _addInputRow,
          removeInputRow: _removeInputRow,
          addOutputRow: _addOutputRow,
          removeOutputRow: _removeOutputRow,
          isLoading: _isLoading,
          submitForm: _submitForm,
          generalError: _generalError,
          inputError: _inputError,
          outputError: _outputError,
          validateDouble: validateDouble,
          onInputProductSelected: _handleInputProductSelected,
          // Pass specific handler
          onOutputProductSelected:
              _handleOutputProductSelected, // Pass specific handler
        ),
      ),
    );
  }
}
