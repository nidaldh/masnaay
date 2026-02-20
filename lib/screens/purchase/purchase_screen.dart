import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/purchase/desktop_purchase_layout.dart';
import 'package:mahaly/screens/purchase/mobile_purchase_layout.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  ContactModel? _selectedVendor;
  late ContactProvider contactProvider;
  late PurchaseProvider purchaseProvider;
  late ProductProvider productProvider;

  final _productSearchController = TextEditingController();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _manualTotalController = TextEditingController(text: '0');
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;
  bool _withoutProducts = false;

  @override
  void initState() {
    super.initState();
    // Initialize providers without listening in initState
    contactProvider = Provider.of<ContactProvider>(context, listen: false);
    purchaseProvider = Provider.of<PurchaseProvider>(context, listen: false);
    productProvider = Provider.of<ProductProvider>(context, listen: false);

    Future.microtask(() {
      // Ensure vendors are fetched if the list is empty
      if (contactProvider.vendorContacts.isEmpty) {
        contactProvider.fetchVendors();
      }
      // Ensure products are fetched if the list is empty
      if (productProvider.products.isEmpty) {
        productProvider.fetchProducts();
      }
      // Clear any previous purchase state when entering the screen
      purchaseProvider.clear();

      // Add listener for discount
      _discountController.addListener(() {
        final discount = double.tryParse(_discountController.text) ?? 0;
        purchaseProvider.setDiscount(discount);
      });
    });
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _notesController.dispose();
    _discountController.dispose();
    _manualTotalController.dispose();
    super.dispose();
  }

  void _submitPurchase() async {
    // Validate the main form first
    if (!_formKey.currentState!.validate()) {
      errorSnackBar('الرجاء إصلاح الأخطاء في النموذج');
      return;
    }
    // Additional checks
    if (_selectedVendor == null) {
      errorSnackBar('الرجاء اختيار مورد أولاً');
      return;
    }

    // Check products only if not in "without products" mode
    if (!_withoutProducts && purchaseProvider.selectedProducts.isEmpty) {
      errorSnackBar('الرجاء إضافة منتجات للفاتورة');
      return;
    }

    // In "without products" mode, check for manual total
    if (_withoutProducts) {
      final manualTotal = double.tryParse(_manualTotalController.text);
      if (manualTotal == null || manualTotal <= 0) {
        errorSnackBar('الرجاء إدخال قيمة صحيحة للمجموع النهائي');
        return;
      }
      
      // Check that notes are provided (already validated in the form)
      if (_notesController.text.isEmpty) {
        errorSnackBar('الملاحظات مطلوبة عند إنشاء فاتورة بدون منتجات');
        return;
      }
    }

    // Format date as YYYY-MM-DD
    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

    setState(() {
      _isSubmitting = true;
    });

    // Get manual total if in "without products" mode, otherwise pass 0
    final manualTotal = _withoutProducts 
        ? double.tryParse(_manualTotalController.text) ?? 0 
        : 0;

    final success = await purchaseProvider.submitPurchase(
      _selectedVendor!.id.toString(),
      _notesController.text,
      formattedDate,
      manualTotal,
      hasProducts: !_withoutProducts, // Set hasProducts based on mode
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });

      if (success) {
        successSnackBar('تم حفظ فاتورة الشراء بنجاح');
        Navigator.of(context).pop(); // Go back after successful submission
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to providers in the build method
    contactProvider = Provider.of<ContactProvider>(context);
    purchaseProvider = Provider.of<PurchaseProvider>(context);
    productProvider = Provider.of<ProductProvider>(context);

    return BaseScreen(
      title: 'فاتورة شراء جديدة',
      body: ResponsiveBuilder(
        mobileBuilder: (context) => MobilePurchaseLayout(
          formKey: _formKey,
          selectedVendor: _selectedVendor,
          onVendorSelected: (contact) {
            setState(() {
              _selectedVendor = contact;
            });
          },
          productSearchController: _productSearchController,
          notesController: _notesController,
          discountController: _discountController,
          manualTotalController: _manualTotalController,
          selectedDate: _selectedDate,
          onDayChanged: (day) => setState(() => _selectedDate = DateTime(
              _selectedDate.year,
              _selectedDate.month,
              day ?? _selectedDate.day)),
          onMonthChanged: (month) => setState(() => _selectedDate = DateTime(
              _selectedDate.year,
              month ?? _selectedDate.month,
              _selectedDate.day)),
          onYearChanged: (year) => setState(() => _selectedDate = DateTime(
              year ?? _selectedDate.year,
              _selectedDate.month,
              _selectedDate.day)),
          onSubmit: _submitPurchase,
          isSubmitting: _isSubmitting,
          withoutProducts: _withoutProducts,
          onWithoutProductsChanged: (value) {
            setState(() {
              _withoutProducts = value;
              // If switching to "with products" mode, clear any selected products
              if (!value) {
                purchaseProvider.clear();
              }
            });
          },
        ),
        desktopBuilder: (context) => DesktopPurchaseLayout(
          formKey: _formKey,
          selectedVendor: _selectedVendor,
          onVendorSelected: (contact) {
            setState(() {
              _selectedVendor = contact;
            });
          },
          productSearchController: _productSearchController,
          notesController: _notesController,
          discountController: _discountController,
          manualTotalController: _manualTotalController,
          selectedDate: _selectedDate,
          onDayChanged: (day) => setState(() => _selectedDate = DateTime(
              _selectedDate.year,
              _selectedDate.month,
              day ?? _selectedDate.day)),
          onMonthChanged: (month) => setState(() => _selectedDate = DateTime(
              _selectedDate.year,
              month ?? _selectedDate.month,
              _selectedDate.day)),
          onYearChanged: (year) => setState(() => _selectedDate = DateTime(
              year ?? _selectedDate.year,
              _selectedDate.month,
              _selectedDate.day)),
          onSubmit: _submitPurchase,
          isSubmitting: _isSubmitting,
          withoutProducts: _withoutProducts,
          onWithoutProductsChanged: (value) {
            setState(() {
              _withoutProducts = value;
              // If switching to "with products" mode, clear any selected products
              if (!value) {
                purchaseProvider.clear();
              }
            });
          },
        ),
      ),
    );
  }
}
