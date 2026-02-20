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
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/widgets/common/error_state_widget.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/error_box.dart';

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

  // Variation state
  bool _isParent = false;
  List<ProductModel> _parentProducts = [];
  String? _selectedParentId;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _submissionError;
  Map<String, dynamic> errors = {};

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
    // Fetch parent products first so we have them for the dropdown
    if (UserManager.store?.enableVariations == true) {
      try {
        final parents = await productProvider.getParentProducts();
        if (mounted) {
          setState(() {
            _parentProducts = parents;
          });
        }
      } catch (e) {
        debugPrint('Error fetching parent products: $e');
      }
    }

    if (widget.productId != null) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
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

        // Load group
        _selectedGroup = product.group;

        // Load variation data
        _isParent = product.isParent;
        _selectedParentId = product.parentId;
      } catch (e) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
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
    attributes = await UserManager.getProductAttributes() ?? [];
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
      selectable: false,
      paddingTop: false,
      title:
          widget.productId == null ? 'إضافة منتج جديد' : 'تعديل بيانات المنتج',
      actions: [],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? ErrorStateWidget(
                  message: _errorMessage!,
                  onRetry: _loadProductData,
                )
              : !hasAccess
                  ? _buildAccessDeniedWidget()
                  : Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (_submissionError != null)
                            ErrorBox(
                              message: _submissionError!,
                              onClose: () =>
                                  setState(() => _submissionError = null),
                            ),
                          Expanded(
                            child: ResponsiveUtils.isLargeScreen(context)
                                ? _buildDesktopLayout()
                                : _buildMobileLayout(),
                          ),
                        ],
                      ),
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

  void _onParentChanged(String? parentId) {
    setState(() {
      _selectedParentId = parentId;

      if (parentId != null) {
        try {
          final parent = _parentProducts.firstWhere((p) => p.id == parentId);
          nameController.text = parent.name;
          salePriceController.text = parent.salePrice.toString();
          costPriceController.text = parent.costPrice.toString();
          quantityController.text = parent.quantity.toString();
          if (parent.reservationPrice != null) {
            reservationPriceController.text =
                parent.reservationPrice.toString();
          }
          _countable = parent.isCountable;
          _selectedGroup = parent.group;

          // Copy parent attributes to child
          if (parent.attributes.isNotEmpty) {
            _formValues.addAll(parent.attributes);
          }
        } catch (e) {
          debugPrint('Parent product not found: $e');
        }
      }
    });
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
      canViewPrice: canViewPrice,
      canViewCost: canViewCost,
      canViewQuantity: canViewQuantity,
      selectedGroup: _selectedGroup,
      onGroupChanged: (group) => setState(() => _selectedGroup = group),
      currentProductId: widget.productId,
      isParent: _isParent,
      onIsParentChanged: (val) => setState(() {
        _isParent = val;
        if (val) _selectedParentId = null; // Cannot be parent and child
      }),
      parentProducts: _parentProducts,
      selectedParentId: _selectedParentId,
      onParentChanged: _onParentChanged,
      enableVariations: UserManager.store?.enableVariations ?? false,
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
      isParent: _isParent,
      onIsParentChanged: (val) => setState(() {
        _isParent = val;
        if (val) _selectedParentId = null;
      }),
      parentProducts: _parentProducts,
      selectedParentId: _selectedParentId,
      onParentChanged: _onParentChanged,
      enableVariations: UserManager.store?.enableVariations ?? false,
    );
  }

  void _submitForm() async {
    // Validate standard form fields
    final isFormValid = _formKey.currentState!.validate();

    // Validate custom attributes (updates errors map side-effect)
    // We clear errors first to ensure fresh validation
    setState(() {
      errors.clear();
      _submissionError = null;
    });
    final attributeError = validateForm();

    if (!isFormValid || attributeError != null) {
      // If validation fails, trigger rebuild to show errors (especially for custom attributes)
      setState(() {});
      return;
    }

    _formKey.currentState!.save();

    setState(() {
      _isSubmitting = true;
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
        isParent: _isParent,
        parentId: _isParent ? null : _selectedParentId,
      );
      await productProvider.saveProduct(widget.productId, newProduct);
      successSnackBar(
        context,
        widget.productId == null
            ? 'productSavedSuccessfully'.tr()
            : 'productUpdatedSuccessfully'.tr(),
      );
      if (mounted) {
        GoRouter.of(context).pop();
      }
    } catch (e) {
      if (e is FailedResponseModel) {
        errors = e.errors;
        _submissionError = e.message;
        setState(() {});
      } else {
        errorSnackBar(context, 'errorSavingProduct'.tr());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _submitFormAndAddNew() async {
    // Validate standard form fields
    final isFormValid = _formKey.currentState!.validate();

    // Validate custom attributes (updates errors map side-effect)
    // We clear errors first to ensure fresh validation
    setState(() {
      errors.clear();
      _submissionError = null;
    });
    final attributeError = validateForm();

    if (!isFormValid || attributeError != null) {
      // If validation fails, trigger rebuild to show errors
      setState(() {});
      return;
    }

    _formKey.currentState!.save();

    setState(() {
      _isSubmitting = true;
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
        isParent: _isParent,
        parentId: _isParent ? null : _selectedParentId,
      );
      await productProvider.saveProduct(widget.productId, newProduct);
      successSnackBar(context, 'productSavedSuccessfully'.tr());

      // Clear the form for adding a new product
      _clearForm();
    } catch (e) {
      if (e is FailedResponseModel) {
        errors = e.errors;
        _submissionError = e.message;
        setState(() {});
      } else {
        errorSnackBar(context, 'errorSavingProduct'.tr());
      }
    } finally {
      if (mounted) {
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
      _isParent = false;
      _selectedParentId = null;
      _formValues.clear();
      errors.clear();
      _submissionError = null;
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
