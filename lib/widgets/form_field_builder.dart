import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/validators.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/generic_dropdown_field.dart';
import 'package:mahaly/utils/options_service.dart';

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
      return _buildDropdownField(
        attribute,
        label,
        formValues,
        errors,
        optionsService,
        updateState,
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
    keyboardType: TextInputType.numberWithOptions(decimal: isDouble),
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

Widget _buildDropdownField(
  ProductAttribute attribute,
  String label,
  Map<String, dynamic> formValues,
  Map<String, dynamic> errors,
  OptionsService optionsService,
  Function updateState,
) {
  return FutureBuilder<List<String>>(
    future: optionsService.getOptionsForAttribute(attribute.key,
        includeEmpty: true),
    builder: (context, snapshot) {
      final options = snapshot.data ?? [];

      // Show loading state while fetching
      if (snapshot.connectionState == ConnectionState.waiting &&
          !optionsService.hasCachedOptions(attribute.key)) {
        return const SizedBox(
          height: 50,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      return GenericDropdownField<String>(
        label: label,
        selectedValue: formValues[attribute.key],
        onValueChanged: (value) {
          formValues[attribute.key] = value;
          updateState();
        },
        errorText: errors[attribute.key],
        options: options,
        getDisplayText: (option) => option,
        getSearchText: (option) => option,
        placeholderText: 'اختر $label',
        searchHintText: 'بحث',
        addNewHintText: 'أضف خيار جديد',
        addNewButtonText: 'أضف',
        noOptionsText: 'لا توجد خيارات',
        showAddNew: true,
        onAddNew: (newOption) async {
          try {
            await optionsService.addOptionForAttribute(
                attribute.key, newOption);
            formValues[attribute.key] = newOption;
            updateState();
          } catch (e) {
            // Handle error - could show a snackbar
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('فشل في إضافة الخيار: $e')),
            );
          }
        },
      );
    },
  );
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
