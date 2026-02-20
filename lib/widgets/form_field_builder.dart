import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/options_service.dart';

var _dropdownBorderRadius = Radius.circular(Sizes.radius_10);
var _bottomSheetBorderRadius =
    BorderRadius.vertical(top: Radius.circular(Sizes.radius_20));

Widget buildFormField(
  BuildContext context,
  ProductAttribute attribute,
  Map<String, dynamic> formValues,
  Map<String, dynamic> errors,
  Function updateState,
  OptionsService optionsService,
) {
  final label = attribute.name.isNotEmpty ? attribute.name : attribute.key;

  return _buildFieldByType(
    context,
    attribute,
    label,
    formValues,
    errors,
    updateState,
    optionsService,
  );
}

Widget _buildFieldByType(
  BuildContext context,
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Map<String, dynamic> errors,
  Function updateState,
  OptionsService optionsService,
) {
  switch (attribute.type) {
    case FieldType.text:
      return _buildTextField(attribute, label, formValues, errors);
    case FieldType.double:
      return _buildNumberField(
        attribute,
        label,
        formValues,
        errors,
        isDouble: true,
      );
    case FieldType.integer:
      return _buildNumberField(
        attribute,
        label,
        formValues,
        errors,
        isDouble: false,
      );
    case FieldType.dropdown:
      return _DropdownField(
        attribute: attribute,
        label: label,
        formValues: formValues,
        optionsService: optionsService,
        updateState: updateState,
      );
    case FieldType.boolean:
      return _buildBooleanField(attribute, label, formValues, updateState);
    case FieldType.date:
      return _buildDateField(
          context, attribute, label, formValues, updateState);
  }
}

Widget _buildTextField(
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Map<String, dynamic> errors,
) {
  return CustomizedInputField(
    labelText: label,
    initialValue: formValues[attribute.key],
    errorText: errors[attribute.key],
    maxLines: 5,
    validator: (value) => Validators.validateField(attribute, value),
    onSaved: (value) => formValues[attribute.key] = value,
    onChanged: (value) => formValues[attribute.key] = value,
  );
}

Widget _buildNumberField(
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Map<String, dynamic> errors, {
  required bool isDouble,
}) {
  return CustomizedInputField(
    labelText: label,
    initialValue: formValues[attribute.key]?.toString(),
    errorText: errors[attribute.key],
    keyboardType: TextInputType.numberWithOptions(
      decimal: isDouble,
      signed: true,
    ),
    validator: (value) => Validators.validateNumber(
      attribute,
      value,
      isDouble: isDouble,
    ),
    onChanged: (value) {
      final parsed = isDouble ? double.tryParse(value) : int.tryParse(value);
      formValues[attribute.key] = parsed ?? (isDouble ? 0.0 : 0);
    },
  );
}

Widget _buildBooleanField(
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Function updateState,
) {
  return SwitchListTile(
      title: Text(label),
      contentPadding: EdgeInsets.zero,
      value: formValues[attribute.key] ?? false,
      onChanged: (value) {
        formValues[attribute.key] = value;
        updateState();
      });
}

Widget _buildDateField(
  BuildContext context,
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Function updateState,
) {
  return ListTile(
    title: Text(label),
    subtitle: Text(
      formValues[attribute.key] is DateTime
          ? dateFormatter.format(formValues[attribute.key] as DateTime)
          : formValues[attribute.key]?.toString() ?? 'اختر التاريخ',
      style: TextStyle(color: Colors.grey[600]),
    ),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Colors.grey),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
    ),
    onTap: () async => await _selectDate(
      context,
      attribute,
      formValues,
      updateState,
    ),
  );
}

class _DropdownField extends StatefulWidget {
  final ProductAttribute attribute;
  final String label;
  final Map<String, dynamic> formValues;
  final OptionsService optionsService;
  final Function updateState;

  const _DropdownField({
    required this.attribute,
    required this.label,
    required this.formValues,
    required this.optionsService,
    required this.updateState,
  });

  @override
  State<_DropdownField> createState() => _DropdownFieldState();
}

class _DropdownFieldState extends State<_DropdownField> {
  late final TextEditingController _controller;

  bool get hasError =>
      widget.attribute.isMandatory &&
      widget.formValues[widget.attribute.key] == null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showOptionsBottomSheet(context),
      child: Column(
        spacing: Sizes.size_8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: TextStyle(fontSize: Sizes.textSize_16)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_10,
              vertical: Sizes.paddingAll_10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: hasError ? Colors.red : Colors.black,
              ),
              borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.formValues[widget.attribute.key] ??
                            'اختر ${widget.label}',
                        style: _dropdownTextStyle,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasError)
            Padding(
              padding: EdgeInsets.only(top: Sizes.size_8),
              child: Text(
                'هذه الخانة مطلوبة',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: Sizes.textSize_12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  TextStyle get _dropdownTextStyle => TextStyle(
        fontSize: Sizes.textSize_16,
        color: widget.formValues[widget.attribute.key] == null
            ? Colors.grey.shade600
            : Colors.black87,
      );

  void _showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: _bottomSheetBorderRadius,
      ),
      builder: (context) => _OptionsBottomSheet(
        attribute: widget.attribute,
        label: widget.label,
        formValues: widget.formValues,
        optionsService: widget.optionsService,
        updateState: widget.updateState,
        controller: _controller,
      ),
    );
  }
}

class _OptionsBottomSheet extends StatefulWidget {
  final ProductAttribute attribute;
  final String label;
  final Map<String, dynamic> formValues;
  final OptionsService optionsService;
  final Function updateState;
  final TextEditingController controller;

  const _OptionsBottomSheet({
    required this.attribute,
    required this.label,
    required this.formValues,
    required this.optionsService,
    required this.updateState,
    required this.controller,
  });

  @override
  State<_OptionsBottomSheet> createState() => _OptionsBottomSheetState();
}

class _OptionsBottomSheetState extends State<_OptionsBottomSheet> {
  late final TextEditingController _searchController;
  late List<String> _filteredOptions;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredOptions =
        widget.optionsService.getOptionsForAttribute(widget.attribute.key);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _filterOptions(String query) {
    setState(() {
      _filteredOptions = widget.optionsService
          .getOptionsForAttribute(widget.attribute.key)
          .where((option) => option.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHandleIndicator(),
            _buildHeader(context),
            _buildSearchField(),
            _buildOptionsList(),
            _buildNewOptionSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHandleIndicator() => Container(
        width: Sizes.size_40,
        height: Sizes.size_5,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
      );

  Widget _buildHeader(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );

  Widget _buildSearchField() => TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        decoration: InputDecoration(
          labelText: 'بحث',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
          ),
        ),
        onChanged: _filterOptions,
      );

  Widget _buildOptionsList() => Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
          child: _filteredOptions.isNotEmpty
              ? ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _filteredOptions.length,
                  separatorBuilder: (_, __) => Divider(height: Sizes.size_1),
                  itemBuilder: (context, index) => ListTile(
                    title: Text(_filteredOptions[index]),
                    onTap: () => _selectOption(_filteredOptions[index]),
                  ),
                )
              : const Center(
                  child: Text(
                    'لا توجد خيارات',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
        ),
      );

  Widget _buildNewOptionSection() => Column(
        children: [
          const Divider(),
          Padding(
            padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
            child: CustomizedInputField(
              controller: widget.controller,
              labelText: 'أضف خيار جديد',
            ),
          ),
          ElevatedButton.icon(
            onPressed: _addNewOption,
            icon: const Icon(Icons.add),
            label: const Text('أضف'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, Sizes.size_40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
              ),
            ),
          ),
        ],
      );

  void _selectOption(String option) {
    widget.formValues[widget.attribute.key] = option;
    widget.updateState(() {});
    Navigator.pop(context);
  }

  void _addNewOption() {
    final newOption = widget.controller.text.trim();
    if (newOption.isEmpty) return;

    widget.optionsService.addOptionForAttribute(
      widget.attribute.key,
      newOption,
    );
    widget.formValues[widget.attribute.key] = newOption;
    widget.updateState(() {});
    Navigator.pop(context);
  }
}

Future<void> _selectDate(BuildContext context, ProductAttribute attribute,
    Map<String, dynamic> formValues, Function setState) async {
  final date = await showAppDatePicker(
    context,
    initDate: formValues[attribute.key],
    canBeFuture: true,
  );
  if (date != null) {
    setState(() => formValues[attribute.key] = date);
  }
}
