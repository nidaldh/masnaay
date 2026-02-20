import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/products/product_barcode_section.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/form_field_builder.dart';
import 'package:provider/provider.dart';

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
  bool _countable = true;
  bool showAttributes = false;
  bool _enableBarcodes = false;
  List<String> _barcodes = [];
  final barcodeController = TextEditingController();

  bool _isLoading = false;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900; // Threshold for desktop layout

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
              child: SingleChildScrollView(
                padding: EdgeInsets.all(
                    isDesktop ? Sizes.paddingAll_25 : Sizes.paddingAll_16),
                child: isDesktop
                    ? _buildDesktopLayout(colorScheme, theme)
                    : _buildMobileLayout(colorScheme, theme),
              ),
            ),
    );
  }

  Widget _buildMobileLayout(ColorScheme colorScheme, ThemeData theme) {
    // Current single column layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('المعلومات الأساسية'),
        CustomizedInputField(
          labelText: 'اسم المنتج',
          controller: nameController,
          errorText: errors['name'],
          validator: (value) => _validateText(value, 'يرجى إدخال اسم المنتج'),
        ),
        _buildSectionHeader('التسعير'),
        _buildPriceFields(colorScheme),
        _buildCountableSwitch(theme),
        if (_countable) _buildInventoryFields(),
        ProductBarcodeSection(
          initialBarcodes: _barcodes,
          initialEnabled: _enableBarcodes,
          onEnabledChanged: (enabled) {
            setState(() => _enableBarcodes = enabled);
          },
          onBarcodesChanged: (barcodes) {
            setState(() => _barcodes = barcodes);
          },
          error: errors['barcodes'],
        ),
        if (showAttributes &&
            UserManager.store?.enableProductAttributes == true)
          _buildAttributesSection(),
        _buildSubmitButton(colorScheme),
      ],
    );
  }

  Widget _buildDesktopLayout(ColorScheme colorScheme, ThemeData theme) {
    // New multi-column desktop layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column - Basic info and pricing
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: Sizes.elevation_1,
                    margin: EdgeInsets.only(bottom: Sizes.paddingAll_20),
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader('المعلومات الأساسية'),
                          CustomizedInputField(
                            labelText: 'اسم المنتج',
                            controller: nameController,
                            errorText: errors['name'],
                            validator: (value) =>
                                _validateText(value, 'يرجى إدخال اسم المنتج'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildPriceFields(colorScheme),
                ],
              ),
            ),

            SizedBox(width: Sizes.paddingAll_20),

            // Right column - Inventory and barcodes
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildCountableSwitch(theme),
                  if (_countable)
                    Padding(
                      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
                      child: _buildInventoryFields(),
                    ),
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingAll_20),
                    child: ProductBarcodeSection(
                      initialBarcodes: _barcodes,
                      initialEnabled: _enableBarcodes,
                      onEnabledChanged: (enabled) {
                        setState(() => _enableBarcodes = enabled);
                      },
                      onBarcodesChanged: (barcodes) {
                        setState(() => _barcodes = barcodes);
                      },
                      error: errors['barcodes'],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Attributes section - full width
        if (showAttributes &&
            UserManager.store?.enableProductAttributes == true)
          Padding(
            padding: EdgeInsets.only(top: Sizes.paddingAll_20),
            child: _buildAttributesSection(),
          ),

        // Submit button - positioned at bottom right on desktop
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(top: Sizes.paddingAll_25),
            child: SizedBox(
              width: 200,
              child: _buildSubmitButton(colorScheme),
            ),
          ),
        ),
      ],
    );
  }

// Enhanced section header with responsive styling
  Widget _buildSectionHeader(String title) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: isDesktop ? Sizes.paddingAll_20 : Sizes.paddingAll_16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isDesktop ? Sizes.textSize_20 : Sizes.textSize_18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  // Enhanced submit button with responsive sizing
  Widget _buildSubmitButton(ColorScheme colorScheme) {
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
      child: ElevatedButton.icon(
        icon: Icon(Icons.save_outlined, size: Sizes.iconSize_20),
        label: const Text('حفظ المنتج'),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_16,
            horizontal: Sizes.paddingAll_20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
        ),
        onPressed: _submitForm,
      ),
    );
  }

  Widget _buildPriceFields(ColorScheme colorScheme) {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            CustomizedInputField(
              labelText: 'سعر البيع',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: salePriceController,
              errorText: errors['salePrice'],
              onChanged: (value) => Validators.validatePrice(value),
              validator: (value) => Validators.validatePrice(value),
            ),
            SizedBox(height: Sizes.paddingAll_12),
            CustomizedInputField(
              labelText: 'سعر التكلفة',
              errorText: errors['costPrice'],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: costPriceController,
              onChanged: (value) => Validators.validatePrice(value),
              validator: (value) => Validators.validatePrice(value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountableSwitch(ThemeData theme) {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: SwitchListTile(
        title: const Text(
          'قابل للعد',
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: const Text('تفعيل لإدارة المخزون'),
        value: _countable,
        activeColor: theme.primaryColor,
        inactiveTrackColor: Colors.grey[300],
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
        onChanged: (value) => setState(() => _countable = value),
      ),
    );
  }

  Widget _buildInventoryFields() {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          children: [
            CustomizedInputField(
              labelText: 'الكمية المتاحة',
              keyboardType: TextInputType.number,
              controller: quantityController,
              errorText: errors['quantity'],
              onChanged: (value) => Validators.validateInventory(value),
              validator: (value) => Validators.validateInventory(value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesSection() {
    if (attributes.isEmpty) {
      return const SizedBox();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader('الخصائص الإضافية'),
        Card(
          elevation: Sizes.elevation_1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attributes.length,
              separatorBuilder: (_, __) => Divider(height: Sizes.paddingAll_20),
              itemBuilder: (context, index) {
                return _buildFormField(attributes[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }

  Widget _buildFormField(ProductAttribute attribute) {
    return buildFormField(
      context,
      attribute,
      _formValues,
      errors,
      setState,
      _optionsService,
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && validateForm() == null) {
      _formKey.currentState!.save();
      try {
        final newProduct = ProductModel(
          attributes: _formValues,
          name: nameController.text,
          isCountable: _countable,
          salePrice: num.tryParse(salePriceController.text) ?? 0.0,
          costPrice: num.tryParse(costPriceController.text) ?? 0.0,
          quantity: num.tryParse(quantityController.text) ?? 0,
          barcodes:
              _enableBarcodes ? _barcodes : null, // Include barcodes if enabled
        );
        await productProvider.saveProduct(widget.productId, newProduct);
        successSnackBar(
          widget.productId == null
              ? 'تم إضافة المنتج بنجاح'
              : 'تم تعديل المنتج بنجاح',
        );
        setState(() {
          errors.clear();
        });
        router.pop();
      } catch (e) {
        if (e is FailedResponseModel) {
          errors = e.errors;
          setState(() {});
          // errorSnackBar(e.message ?? 'حدث خطأ أثناء حفظ المنتج');
        } else {
          errorSnackBar('حدث خطأ أثناء حفظ المنتج');
        }
      }
    }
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
                        productProvider.deleteProduct(widget.productId!);
                        Navigator.of(context).pop();
                        router.pop();
                      },
                      child: const Text('حذف'),
                    ),
                  ],
                );
              },
            );
            break;
          case 'sales':
            router.push(
              '/product/${widget.productId}/sales-report',
              extra: nameController.text,
            );
            break;
          case 'history':
            router.push('/product/${widget.productId}/history');
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: Sizes.width_8),
              Text('حذف'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'sales',
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text('تقرير المبيعات'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'history',
          child: Row(
            children: [
              Icon(Icons.history, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              Text('السجل'),
            ],
          ),
        ),
      ],
    );
  }
}
