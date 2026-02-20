import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/products/form/layouts/product_form_desktop.dart';
import 'package:mahaly/screens/products/form/layouts/product_form_mobile.dart';
import 'package:mahaly/screens/products/form/widgets/product_actions_dropdown.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductFormScreen extends StatefulWidget {
  final dynamic productId;

  const ProductFormScreen({required this.productId, super.key});

  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final ProductProvider productProvider;
  late final PermissionProvider permissionProvider;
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
  String? _selectedGroup;

  bool _isLoading = false;
  bool _isSubmitting = false;
  Map<String, dynamic> errors = {};
  ProductModel? _currentProduct;

  // Permission flags
  bool get canCreate =>
      permissionProvider.hasPermission(AppPermissions.actionProductCreate);
  bool get canEdit =>
      permissionProvider.hasPermission(AppPermissions.actionProductEdit);
  bool get canDelete =>
      permissionProvider.hasPermission(AppPermissions.actionProductDelete);
  bool get canViewPrice =>
      permissionProvider.hasPermission(AppPermissions.fieldProductPriceView);
  bool get canViewCost =>
      permissionProvider.hasPermission(AppPermissions.fieldProductCostView);
  bool get canViewQuantity =>
      permissionProvider.hasPermission(AppPermissions.fieldProductQuantityView);

  @override
  void initState() {
    productProvider = context.read<ProductProvider>();
    permissionProvider = context.read<PermissionProvider>();
    _optionsService = OptionsService();
    super.initState();
    initAttributes();
  }

  void _loadProductData() async {
    if (widget.productId != null) {
      setState(() => _isLoading = true);
      try {
        final product = await productProvider.getProductById(widget.productId);
        _currentProduct = product;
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

        // Load group
        _selectedGroup = product.group;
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

  // This is the adapter function that converts setState(VoidCallback)
  // to a flexible signature compatible with callers that either
  // pass a callback or call it with no arguments.
  void updateStateAdapter([Function? fn]) {
    if (fn == null) {
      setState(() {});
      return;
    }

    if (fn is VoidCallback) {
      setState(fn);
    } else {
      setState(() {
        fn();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check permissions
    final hasAccess = widget.productId == null ? canCreate : canEdit;

    return BaseScreen(
      paddingTop: false,
      title: widget.productId == null ? 'addProduct'.tr() : 'editProduct'.tr(),
      actions: [
        if (widget.productId != null && canDelete)
          ProductActionsDropdown(
            productId: widget.productId,
            productName: nameController.text,
            product: _currentProduct,
          ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !hasAccess
              ? _buildAccessDeniedWidget()
              : Form(
                  key: _formKey,
                  child: ResponsiveUtils.isLargeScreen(context)
                      ? _buildDesktopLayout()
                      : _buildMobileLayout(),
                ),
    );
  }

  Widget _buildAccessDeniedWidget() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'accessDeniedTitle'.tr(),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              'accessDeniedMessage'.tr(),
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
          ? ProductActionsDropdown(
              productId: widget.productId,
              productName: nameController.text,
            )
          : null,
      canViewPrice: canViewPrice,
      canViewCost: canViewCost,
      canViewQuantity: canViewQuantity,
      selectedGroup: _selectedGroup,
      onGroupChanged: (group) => setState(() => _selectedGroup = group),
      currentProductId: widget.productId,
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
      canViewPrice: canViewPrice,
      canViewCost: canViewCost,
      canViewQuantity: canViewQuantity,
      selectedGroup: _selectedGroup,
      onGroupChanged: (group) => setState(() => _selectedGroup = group),
      currentProductId: widget.productId,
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
          group: _selectedGroup,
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
          group: _selectedGroup,
        );
        await productProvider.saveProduct(widget.productId, newProduct);
        successSnackBar(context, 'productSavedSuccessfully'.tr());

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
      _selectedGroup = null;
      _formValues.clear();
      errors.clear();
    });
  }

  String? validateForm() {
    for (var attribute in attributes) {
      if (attribute.type == FieldType.dropdown) {
        final error = Validators.validateDropdown(
          attribute,
          _formValues[attribute.key],
        );
        if (error != null) {
          errors[attribute.key] = error;
          return error;
        }
      }
    }
    return null;
  }
}
