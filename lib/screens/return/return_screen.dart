import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/return/layouts/desktop_return_layout.dart';
import 'package:mahaly/screens/return/layouts/mobile_return_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key});

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  final _formKey = GlobalKey<FormState>();
  late ContactProvider contactProvider;
  late ReturnProvider returnProvider;
  late ProductProvider productProvider;

  final _productSearchController = TextEditingController();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Initialize providers without listening in initState
    contactProvider = Provider.of<ContactProvider>(context, listen: false);
    returnProvider = Provider.of<ReturnProvider>(context, listen: false);
    productProvider = Provider.of<ProductProvider>(context, listen: false);

    Future.microtask(() {
      // Ensure contacts are fetched if the list is empty
      if (contactProvider.contacts.isEmpty) {
        contactProvider.fetchContacts();
      }
      // Ensure products are fetched if the list is empty
      if (productProvider.products.isEmpty) {
        productProvider.fetchProducts();
      }
      // Clear any previous return state when entering the screen
      returnProvider.clear();

      // Add listener for discount
      _discountController.addListener(() {
        final discount = double.tryParse(_discountController.text) ?? 0;
        returnProvider.setDiscount(discount);
      });
    });
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _notesController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  void _submitReturn() async {
    // Validate the main form first
    if (!_formKey.currentState!.validate()) {
      errorSnackBar(context, 'الرجاء إصلاح الأخطاء في النموذج');
      return;
    }

    // Additional checks
    if (returnProvider.selectedContact == null) {
      errorSnackBar(context, 'الرجاء اختيار جهة اتصال أولاً');
      return;
    }

    // Check products only if not in "note only" mode
    if (!returnProvider.isNoteOnly && returnProvider.selectedProducts.isEmpty) {
      errorSnackBar(context, 'الرجاء إضافة منتجات للمرتجع');
      return;
    }

    // In "note only" mode, check for manual total
    if (returnProvider.isNoteOnly) {
      final manualTotal = double.tryParse(returnProvider.totalController.text);
      if (manualTotal == null || manualTotal <= 0) {
        errorSnackBar(context, 'الرجاء إدخال قيمة صحيحة للمجموع النهائي');
        return;
      }

      // Check that notes are provided (already validated in the form)
      if (_notesController.text.isEmpty) {
        errorSnackBar(context, 'الملاحظات مطلوبة عند إنشاء مرتجع بملاحظة فقط');
        return;
      }
    }

    // Format date as YYYY-MM-DD
    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

    setState(() {
      _isSubmitting = true;
    });

    final success = await returnProvider.submitReturn(
      context,
      _notesController.text,
      formattedDate,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });

      if (success) {
        successSnackBar(context, 'تم حفظ المرتجع بنجاح');
        Navigator.of(context).pop(); // Go back after successful submission
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to providers in the build method
    contactProvider = Provider.of<ContactProvider>(context);
    returnProvider = Provider.of<ReturnProvider>(context);
    productProvider = Provider.of<ProductProvider>(context);

    return BaseScreen(
      selectable: false,
      title: 'مرتجع جديد',
      body: ResponsiveBuilder(
        mobileBuilder: (context) => MobileReturnLayout(
          formKey: _formKey,
          productSearchController: _productSearchController,
          notesController: _notesController,
          discountController: _discountController,
          selectedDate: _selectedDate,
          onDateChanged: (date) => setState(() => _selectedDate = date!),
          onSubmit: _submitReturn,
          isSubmitting: _isSubmitting,
        ),
        desktopBuilder: (context) => DesktopReturnLayout(
          formKey: _formKey,
          productSearchController: _productSearchController,
          notesController: _notesController,
          discountController: _discountController,
          selectedDate: _selectedDate,
          onDateChanged: (date) => setState(() => _selectedDate = date!),
          onSubmit: _submitReturn,
          isSubmitting: _isSubmitting,
        ),
      ),
    );
  }
}
