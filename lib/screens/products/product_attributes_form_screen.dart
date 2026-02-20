import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class AttributeCreationScreen extends StatefulWidget {
  const AttributeCreationScreen({super.key});

  @override
  _AttributeCreationScreenState createState() =>
      _AttributeCreationScreenState();
}

class _AttributeCreationScreenState extends State<AttributeCreationScreen> {
  final List<ProductAttribute> _attributes = [];
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  FieldType _selectedType = FieldType.text;
  bool _isMandatory = false;
  bool _isFilterable = false;
  bool _showInTable = false;
  bool _showInMobile = false;
  bool _showInInvoice = false;

  @override
  void initState() {
    super.initState();
    initAttributes();
  }

  void initAttributes() async {
    _attributes.addAll(UserManager.store?.productAttributes ?? []);
    setState(() {});
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final attribute = _attributes.removeAt(oldIndex);
      _attributes.insert(newIndex, attribute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BaseScreen(
      title: 'إدارة خصائص المنتج',
      paddingTop: false,
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttributeForm(theme, colors),
            Divider(height: Sizes.height_3, color: colors.outline),
            _buildAttributesList(theme, colors),
            _buildSaveButton(colors),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributeForm(ThemeData theme, ColorScheme colors) {
    return Card(
      elevation: Sizes.elevation_1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        side: BorderSide(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('خصائص جديدة',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  )),
              SizedBox(height: Sizes.height_16),
              CustomizedInputField(
                controller: _nameController,
                labelText: 'اسم الخاصية',
                validator: (value) => value?.isEmpty ?? true ? 'مطلوب' : null,
              ),
              SizedBox(height: Sizes.height_16),
              DropdownButtonFormField<FieldType>(
                value: _selectedType,
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colors.surface,
                  labelText: 'نوع البيانات',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
                dropdownColor: colors.surface,
                items: FieldType.values
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type.arabicLabel,
                              style: theme.textTheme.bodyMedium),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedType = value!),
              ),
              SizedBox(height: Sizes.height_16),
              _buildSwitchesRow(theme, colors),
              SizedBox(height: Sizes.height_16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: Icon(Icons.add_circle_outline, size: Sizes.iconSize_20),
                  label: Text('إضافة الخاصية'),
                  onPressed: _addAttribute,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: Sizes.vertical_15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchesRow(ThemeData theme, ColorScheme colors) {
    return Wrap(
      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      children: [
        FilterChip(
          label: Text('إلزامي'),
          selected: _isMandatory,
          onSelected: (v) => setState(() => _isMandatory = v),
          checkmarkColor: colors.onPrimary,
          selectedColor: colors.primary,
          showCheckmark: true,
          backgroundColor: Colors.grey[300],
        ),
        FilterChip(
          label: Text('قابل للتصفية'),
          selected: _isFilterable,
          onSelected: (v) => setState(() => _isFilterable = v),
          checkmarkColor: colors.onPrimary,
          selectedColor: colors.primary,
          showCheckmark: true,
          backgroundColor: Colors.grey[300],
        ),
        FilterChip(
          label: Text('عرض في الجدول'),
          selected: _showInTable,
          onSelected: (v) => setState(() => _showInTable = v),
          checkmarkColor: colors.onPrimary,
          selectedColor: colors.primary,
          showCheckmark: true,
          backgroundColor: Colors.grey[300],
        ),
        FilterChip(
          label: Text('عرض في الجوال'),
          selected: _showInMobile,
          onSelected: (v) => setState(() => _showInMobile = v),
          checkmarkColor: colors.onPrimary,
          selectedColor: colors.primary,
          showCheckmark: true,
          backgroundColor: Colors.grey[300],
        ),
        FilterChip(
          label: Text('عرض في الفاتورة'),
          // Add this line
          selected: _showInInvoice,
          // Add this line
          onSelected: (v) => setState(() => _showInInvoice = v),
          // Add this line
          checkmarkColor: colors.onPrimary,
          selectedColor: colors.primary,
          showCheckmark: true,
          backgroundColor: Colors.grey[300],
        ),
      ],
    );
  }

  Widget _buildAttributesList(ThemeData theme, ColorScheme colors) {
    if (_attributes.isEmpty) {
      return _buildEmptyState(theme, colors);
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
          child: Row(
            children: [
              Text('الخصائص المضافة', style: theme.textTheme.titleLarge),
              SizedBox(width: Sizes.width_8),
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                radius: Sizes.radius_8,
                child: Text('${_attributes.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    )),
              ),
            ],
          ),
        ),
        SizedBox(height: Sizes.paddingAll_8),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorder: _onReorder,
          children: List.generate(_attributes.length, (index) {
            final attr = _attributes[index];
            return _buildAttributeItem(theme, colors, index,
                key: ValueKey(attr.key));
          }),
        ),
      ],
    );
  }

  Widget _buildAttributeItem(ThemeData theme, ColorScheme colors, int index,
      {Key? key}) {
    final attr = _attributes[index];
    return Material(
      key: key,
      color: colors.surfaceContainerHighest.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: index,
          child: Icon(Icons.drag_handle),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
        title: Text(attr.name, style: theme.textTheme.bodyLarge),
        subtitle:
            Text(attr.type.arabicLabel, style: theme.textTheme.bodyMedium),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (attr.isMandatory)
              Icon(Icons.verified_user,
                  size: Sizes.iconSize_20, color: colors.primary),
            if (attr.isFilterable)
              Icon(Icons.filter_alt,
                  size: Sizes.iconSize_20, color: colors.secondary),
            if (attr.showInTable)
              Icon(Icons.table_chart,
                  size: Sizes.iconSize_20, color: colors.primary),
            if(attr.showInMobile)
              Icon(Icons.mobile_friendly,
                  size: Sizes.iconSize_20, color: colors.primary),
            if (attr.showInInvoice) // Add this line
              Icon(Icons.receipt, // Add this line
                  size: Sizes.iconSize_20,
                  color: colors.primary),
            // Add this line
            SizedBox(width: Sizes.width_8),
            if (attr.isOld)
              IconButton(
                icon: Icon(Icons.edit, color: Colors.yellow[800]),
                onPressed: () => _editOldAttribute(attr),
              ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: colors.errorContainer),
              onPressed: () => _removeAttribute(index, attr),
            ),
          ],
        ),
      ),
    );
  }

  void _addAttribute() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _attributes.add(ProductAttribute(
        key: 'attr_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        type: _selectedType,
        isMandatory: _isMandatory,
        isFilterable: _isFilterable,
        showInTable: _showInTable,
        showInMobile: _showInMobile,
        showInInvoice: _showInInvoice,
      ));
      _nameController.clear();
      _isMandatory = false;
      _isFilterable = false;
      _showInTable = false;
      _showInMobile = false;
      _showInInvoice = false; // Add this line
      _selectedType = FieldType.text;
    });
  }

  void _editOldAttribute(ProductAttribute attr) async {
    final editNameController = TextEditingController(text: attr.name);
    bool editIsMandatory = attr.isMandatory;
    bool editIsFilterable = attr.isFilterable;
    bool showInTable = attr.showInTable;
    bool showInMobile = attr.showInMobile; // Add this line
    bool showInInvoice = attr.showInInvoice; // Add this line

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('تعديل الخاصية'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomizedInputField(
                    controller: editNameController,
                    decoration: InputDecoration(
                      labelText: 'اسم الخاصية',
                    ),
                  ),
                  SizedBox(height: Sizes.paddingAll_8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilterChip(
                        label: Text('إلزامي'),
                        selected: editIsMandatory,
                        onSelected: (v) => setState(() => editIsMandatory = v),
                        showCheckmark: true,
                        backgroundColor: Colors.grey[300],
                      ),
                      FilterChip(
                        label: Text('قابل للتصفية'),
                        selected: editIsFilterable,
                        onSelected: (v) => setState(() => editIsFilterable = v),
                        showCheckmark: true,
                        backgroundColor: Colors.grey[300],
                      ),
                      FilterChip(
                        label: Text('عرض في الجدول'),
                        selected: showInTable,
                        onSelected: (v) => setState(() => showInTable = v),
                        showCheckmark: true,
                        backgroundColor: Colors.grey[300],
                      ),
                      FilterChip(
                        label: Text('عرض في الجوال'),
                        selected: showInMobile,
                        onSelected: (v) => setState(() => showInMobile = v),
                        showCheckmark: true,
                        backgroundColor: Colors.grey[300],
                      ),
                      FilterChip(
                        label: Text('عرض في الفاتورة'),
                        // Add this line
                        selected: showInInvoice,
                        // Add this line
                        onSelected: (v) => setState(() => showInInvoice = v),
                        // Add this line
                        showCheckmark: true,
                        backgroundColor: Colors.grey[300],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(false);
              },
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop(true);
              },
              child: Text('حفظ'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      setState(() {
        attr.name = editNameController.text.trim();
        attr.isMandatory = editIsMandatory;
        attr.isFilterable = editIsFilterable;
        attr.showInTable = showInTable;
        attr.showInMobile = showInMobile;
        attr.showInInvoice = showInInvoice; // Add this line
      });
    }
  }

  void _saveAttributes() async {
    try {
      List attributes = _attributes.map((attr) => attr.toJson()).toList();

      final response = await ApiService().postRequest(
          '/api/stores/${UserManager.store!.id}/product-attributes', {
        'product_attributes': jsonEncode(attributes),
      });
      if (response.statusCode == 200) {
        successSnackBar('تم حفظ الخصائص بنجاح!');
      } else {
        throw FailedResponseModel.fromJson(response.data);
      }
    } catch (e) {
      if (e is DioException) {
        throw FailedResponseModel.fromJson(e.response?.data);
      }
      errorSnackBar(e.toString());
      return null;
    }
  }

  void _removeAttribute(int index, ProductAttribute attr) async {
    if (attr.isOld) {
      var isDeleted = await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد من حذف الخاصية "${attr.name}"؟'),
          actions: [
            TextButton(
              child: Text('إلغاء'),
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            TextButton(
              child: Text('حذف'),
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
      if (isDeleted == true) {
        setState(() {
          _attributes.removeAt(index);
        });
      }
    } else {
      setState(() {
        _attributes.removeAt(index);
      });
    }
  }

  Widget _buildEmptyState(ThemeData theme, ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome_mosaic,
              size: Sizes.iconSize_60, color: colors.outline),
          SizedBox(height: Sizes.height_16),
          Text('لا توجد خصائص مضافة', style: theme.textTheme.titleMedium),
          Text('إبدأ بإضافة الخصائص الجديدة باستخدام النموذج بالأعلى',
              style:
                  theme.textTheme.bodyMedium?.copyWith(color: colors.outline)),
        ],
      ),
    );
  }

  Widget _buildSaveButton(ColorScheme colors) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: FilledButton.icon(
        icon: Icon(Icons.save_as_rounded),
        label: Text('حفظ جميع التغييرات'),
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          padding: EdgeInsets.symmetric(
              horizontal: Sizes.horizontal_25, vertical: Sizes.vertical_15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_10),
          ),
        ),
        onPressed: _saveAttributes,
      ),
    );
  }
}
