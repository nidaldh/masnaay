import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/products/layouts/product_form_desktop.dart';
import 'package:mahaly/screens/products/layouts/product_form_mobile.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductForm extends StatefulWidget {
  final dynamic productId;

  const ProductForm({required this.productId, super.key});

  @override
  _ProductFormState createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  late final ProductProvider productProvider;
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formValues = {};
  late OptionsService _optionsService;
  List<ProductAttribute> attributes = [];
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final salePriceController = TextEditingController();
  final costPriceController = TextEditingController();
  final reservationPriceController = TextEditingController();
  bool _countable = true;
  bool showAttributes = false;
  bool _enableBarcodes = false;
  List<String> _barcodes = [];
  final barcodeController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;
  Map<String, dynamic> errors = {};

  @override
  void initState() {
    productProvider = context.read<ProductProvider>();
    _optionsService = OptionsService();
    super.initState();
    initAttributes();
  }

  void _loadProductData() async {
    if (widget.productId != null) {
      setState(() => _isLoading = true);
      try {
        final product = await productProvider.getProductById(widget.productId);
        nameController.text = product.name;
        salePriceController.text = product.salePrice.toString();
        costPriceController.text = product.costPrice.toString();
        if (product.reservationPrice != null) {
          reservationPriceController.text = product.reservationPrice.toString();
        }
        quantityController.text = product.quantity.toString();
        _countable = product.isCountable;
        _formValues.addAll(product.attributes);

        // Load barcodes
        if (product.barcodes != null && product.barcodes!.isNotEmpty) {
          _enableBarcodes = true;
          _barcodes.addAll(product.barcodes!);
        }
      } finally {
        setState(() {
          showAttributes = true;
          _isLoading = false;
        });
      }
    } else {
      setState(() => showAttributes = true);
    }
  }

  void initAttributes() async {
    attributes = UserManager.store?.productAttributes ?? [];
    setState(() {});
    _loadProductData();
  }

  // This is the adapter function that converts setState(VoidCallback) to the expected Function(Function)
  void updateStateAdapter(Function fn) {
    if (fn is VoidCallback) {
      setState(fn);
    } else {
      setState(() {
        // Call the function without parameters if it's not a VoidCallback
        fn();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BaseScreen(
      paddingTop: false,
      title: widget.productId == null ? 'إضافة منتج' : 'تعديل منتج',
      actions: [
        if (widget.productId != null) _buildActionsDropDown(colorScheme),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ResponsiveUtils.isLargeScreen(context)
                  ? _buildDesktopLayout()
                  : _buildMobileLayout(),
            ),
    );
  }

  Widget _buildDesktopLayout() {
    return ProductFormDesktopLayout(
      nameController: nameController,
      salePriceController: salePriceController,
      costPriceController: costPriceController,
      quantityController: quantityController,
      reservationPriceController: reservationPriceController,
      countable: _countable,
      onCountableChanged: (value) => setState(() => _countable = value),
      enableBarcodes: _enableBarcodes,
      barcodes: _barcodes,
      onBarcodesEnabledChanged: (enabled) {
        setState(() => _enableBarcodes = enabled);
      },
      onBarcodesChanged: (barcodes) {
        setState(() => _barcodes = barcodes);
      },
      formValues: _formValues,
      errors: errors,
      attributes: attributes,
      optionsService: _optionsService,
      showAttributes:
          showAttributes && UserManager.store?.enableProductAttributes == true,
      onSubmit: _submitForm,
      onSubmitAndAddNew: widget.productId == null ? _submitFormAndAddNew : null,
      setState: updateStateAdapter,
      isSubmitting: _isSubmitting,
      actionsDropDown: widget.productId != null
          ? _buildActionsDropDown(Theme.of(context).colorScheme)
          : null,
    );
  }

  Widget _buildMobileLayout() {
    return ProductFormMobileLayout(
      nameController: nameController,
      salePriceController: salePriceController,
      costPriceController: costPriceController,
      quantityController: quantityController,
      reservationPriceController: reservationPriceController,
      countable: _countable,
      onCountableChanged: (value) => setState(() => _countable = value),
      enableBarcodes: _enableBarcodes,
      barcodes: _barcodes,
      onBarcodesEnabledChanged: (enabled) {
        setState(() => _enableBarcodes = enabled);
      },
      onBarcodesChanged: (barcodes) {
        setState(() => _barcodes = barcodes);
      },
      formValues: _formValues,
      errors: errors,
      attributes: attributes,
      optionsService: _optionsService,
      showAttributes:
          showAttributes && UserManager.store?.enableProductAttributes == true,
      onSubmit: _submitForm,
      onSubmitAndAddNew: widget.productId == null ? _submitFormAndAddNew : null,
      setState: updateStateAdapter,
      isSubmitting: _isSubmitting,
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && validateForm() == null) {
      _formKey.currentState!.save();

      setState(() {
        _isSubmitting = true;
        errors.clear();
      });

      try {
        final reservationPrice = reservationPriceController.text.isNotEmpty
            ? num.tryParse(reservationPriceController.text)
            : null;

        final newProduct = ProductModel(
          attributes: _formValues,
          name: nameController.text,
          isCountable: _countable,
          salePrice: num.tryParse(salePriceController.text) ?? 0.0,
          costPrice: num.tryParse(costPriceController.text) ?? 0.0,
          reservationPrice: reservationPrice,
          quantity: num.tryParse(quantityController.text) ?? 0,
          barcodes:
              _enableBarcodes ? _barcodes : null, // Include barcodes if enabled
        );
        await productProvider.saveProduct(widget.productId, newProduct);
        successSnackBar(
          context,
          widget.productId == null
              ? 'productSavedSuccessfully'.tr()
              : 'productUpdatedSuccessfully'.tr(),
        );
        GoRouter.of(context).pop();
      } catch (e) {
        if (e is FailedResponseModel) {
          errors = e.errors;
          setState(() {});
        } else {
          errorSnackBar(context, 'errorSavingProduct'.tr());
        }
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _submitFormAndAddNew() async {
    if (_formKey.currentState!.validate() && validateForm() == null) {
      _formKey.currentState!.save();

      setState(() {
        _isSubmitting = true;
        errors.clear();
      });

      try {
        final reservationPrice = reservationPriceController.text.isNotEmpty
            ? num.tryParse(reservationPriceController.text)
            : null;

        final newProduct = ProductModel(
          attributes: _formValues,
          name: nameController.text,
          isCountable: _countable,
          salePrice: num.tryParse(salePriceController.text) ?? 0.0,
          costPrice: num.tryParse(costPriceController.text) ?? 0.0,
          reservationPrice: reservationPrice,
          quantity: num.tryParse(quantityController.text) ?? 0,
          barcodes:
              _enableBarcodes ? _barcodes : null, // Include barcodes if enabled
        );
        await productProvider.saveProduct(widget.productId, newProduct);
        successSnackBar(
          context,
          'productSavedSuccessfully'.tr(),
        );

        // Clear the form for adding a new product
        _clearForm();
      } catch (e) {
        if (e is FailedResponseModel) {
          errors = e.errors;
          setState(() {});
        } else {
          errorSnackBar(context, 'errorSavingProduct'.tr());
        }
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _clearForm() {
    nameController.clear();
    salePriceController.clear();
    costPriceController.clear();
    quantityController.clear();
    reservationPriceController.clear();
    setState(() {
      _countable = true;
      _enableBarcodes = false;
      _barcodes.clear();
      _formValues.clear();
      errors.clear();
    });
  }

  String? validateForm() {
    for (var attribute in attributes) {
      if (attribute.type == FieldType.dropdown) {
        final error =
            Validators.validateDropdown(attribute, _formValues[attribute.key]);
        if (error != null) {
          errors[attribute.key] = error;
          return error;
        }
      }
    }
    return null;
  }

  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'delete':
            showDialog(
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: const Text('حذف المنتج'),
                  content: const Text('هل تريد حقًا حذف هذا المنتج؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                    TextButton(
                      onPressed: () {
                        productProvider.deleteProduct(
                            context, widget.productId!);
                        Navigator.of(context).pop();
                        GoRouter.of(context).pop();
                      },
                      child: const Text('حذف'),
                    ),
                  ],
                );
              },
            );
            break;
          case 'sales':
            navigateTo(
              '/product/${widget.productId}/sales-report',
              extra: nameController.text,
            );
            break;
          case 'history':
            navigateTo('/product/${widget.productId}/history');
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text('حذف'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'sales',
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('تقرير المبيعات'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'history',
          child: Row(
            children: [
              Icon(Icons.history, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('السجل'),
            ],
          ),
        ),
      ],
    );
  }
}
