import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/purchase/desktop_purchase_layout.dart';
import 'package:mahaly/screens/purchase/mobile_purchase_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class PurchaseScreen extends StatefulWidget {
  final PurchaseModel? purchase;

  const PurchaseScreen({super.key, this.purchase});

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
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    contactProvider = Provider.of<ContactProvider>(context, listen: false);
    purchaseProvider = Provider.of<PurchaseProvider>(context, listen: false);
    productProvider = Provider.of<ProductProvider>(context, listen: false);

    Future.microtask(() async {
      if (contactProvider.vendorContacts.isEmpty) {
        await contactProvider.fetchContacts();
      }
      if (productProvider.products.isEmpty) {
        await productProvider.fetchProducts();
      }
      purchaseProvider.clear();

      if (widget.purchase != null) {
        _isEditMode = true;
        // Set vendor from contactId
        final vendor = contactProvider.contacts.firstWhere(
          (v) => v.id.toString() == widget.purchase!.contactId.toString(),
          orElse: () => ContactModel(
              id: widget.purchase!.contactId,
              name: '',
              phone: '',
              type: ContactType.vendor),
        );
        setState(() {
          _selectedVendor = vendor;
          _selectedDate =
              DateTime.tryParse(widget.purchase!.date) ?? DateTime.now();
        });
        purchaseProvider.totalController.text =
            widget.purchase!.total.toString();
        purchaseProvider.discountController.text =
            (widget.purchase!.discount ?? 0).toString();
        _notesController.text = widget.purchase!.notes ?? '';
        if (widget.purchase!.products.isNotEmpty) {
          for (var product in widget.purchase!.products) {
            purchaseProvider.addProduct(product);
            purchaseProvider.customPrices[product] = product.price;
            purchaseProvider.selectedProducts[product] = product.quantity;
          }
          purchaseProvider.toggleHasProducts(false);
        } else {
          purchaseProvider.toggleHasProducts(true);
        }
      }
    });
  }

  @override
  void dispose() {
    _productSearchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitPurchase() async {
    if (!_formKey.currentState!.validate()) {
      errorSnackBar(context, 'purchaseFormFixErrors'.tr());
      return;
    }
    if (_selectedVendor == null) {
      errorSnackBar(context, 'purchaseSelectVendorFirst'.tr());
      return;
    }
    if (purchaseProvider.hasProducts &&
        purchaseProvider.selectedProducts.isEmpty) {
      errorSnackBar(context, 'purchaseAddProductsToInvoice'.tr());
      return;
    }
    if (!purchaseProvider.hasProducts) {
      final manualTotal =
          double.tryParse(purchaseProvider.totalController.text);
      if (manualTotal == null || manualTotal <= 0) {
        errorSnackBar(context, 'purchaseEnterValidFinalTotal'.tr());
        return;
      }
      if (_notesController.text.isEmpty) {
        errorSnackBar(context, 'purchaseNotesRequiredError'.tr());
        return;
      }
    }
    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    setState(() {
      _isSubmitting = true;
    });
    final success = await purchaseProvider.submitPurchase(
      context,
      _selectedVendor!.id.toString(),
      _notesController.text,
      formattedDate,
      purchaseId: widget.purchase?.id,
      hasProducts: purchaseProvider.hasProducts,
    );
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
      if (success) {
        successSnackBar(
            context,
            _isEditMode
                ? 'returnUpdatedSuccessfully'.tr()
                : 'purchaseSavedSuccess'.tr());
        if (_isEditMode) {
          Navigator.pop(context, true);
        }
      }
    }
  }

  Future<void> _showAddProductDialog() async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('addNewProductTitle'.tr(),
            style: Theme.of(context).textTheme.titleMedium),
        content: Form(
          key: formKey,
          child: CustomizedInputField(
            controller: nameController,
            labelText: 'productName'.tr(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'addNewProductNameRequired'.tr();
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr(),
                style: Theme.of(context).textTheme.labelLarge),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newProduct = PurchaseProductModel(
                  productName: nameController.text,
                  price: 0,
                  quantity: 0,
                  productId: '',
                );
                purchaseProvider.addProduct(newProduct);
                Navigator.pop(context);
              }
            },
            child: Text('add'.tr(),
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    contactProvider = Provider.of<ContactProvider>(context);
    purchaseProvider = Provider.of<PurchaseProvider>(context);
    productProvider = Provider.of<ProductProvider>(context);
    return BaseScreen(
      selectable: false,
      title: _isEditMode ? 'updateInvoice'.tr() : 'purchaseNewInvoice'.tr(),
      paddingTop: false,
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
          selectedDate: _selectedDate,
          onDateChanged: (date) => setState(() => _selectedDate = date!),
          onSubmit: _submitPurchase,
          isSubmitting: _isSubmitting,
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
          selectedDate: _selectedDate,
          onDateChanged: (date) => setState(() => _selectedDate = date!),
          onSubmit: _submitPurchase,
          isSubmitting: _isSubmitting,
        ),
      ),
      floatingActionButtons: [
        if (purchaseProvider.hasProducts && !_isEditMode)
          FloatingActionButton(
            onPressed: _isSubmitting ? null : _showAddProductDialog,
            child: const Icon(Icons.add),
          ),
      ],
    );
  }
}
