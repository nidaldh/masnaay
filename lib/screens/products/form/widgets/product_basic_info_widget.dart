import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_validation.dart';
import 'package:mahaly/screens/products/form/widgets/product_group_field.dart';
import 'package:mahaly/widgets/generic_dropdown_field.dart'; // Added
import 'package:mahaly/models/product/product_model.dart'; // Added
import 'package:collection/collection.dart'; // Added
import 'package:easy_localization/easy_localization.dart';

class ProductBasicInfoWidget extends StatelessWidget {
  final TextEditingController nameController;
  final Map<String, dynamic> errors;
  final Function(Function) setState;
  final bool isDesktop;
  final String? selectedGroup;
  final Function(String?) onGroupChanged;

  // Variation fields
  final bool isParent;
  final Function(bool) onIsParentChanged;
  final List<ProductModel> parentProducts;
  final String? selectedParentId;
  final Function(String?) onParentChanged;
  final bool enableVariations;

  const ProductBasicInfoWidget({
    super.key,
    required this.nameController,
    required this.errors,
    required this.setState,
    this.isDesktop = false,
    this.selectedGroup,
    required this.onGroupChanged,
    this.isParent = false,
    required this.onIsParentChanged,
    this.parentProducts = const [],
    this.selectedParentId,
    required this.onParentChanged,
    this.enableVariations = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: isDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductFormCommon.buildSectionHeader(
            context: context,
            title: 'basicInformation'.tr(),
            colorScheme: colorScheme,
            icon: Icons.info_outline,
            isDesktop: isDesktop,
          ),
          SizedBox(height: Sizes.height_8),
          CustomizedInputField(
            labelText: 'productName'.tr(),
            controller: nameController,
            errorText: errors['name'],
            validator: (value) => ProductFormValidation.validateText(
                value, 'productNameIsRequired'.tr()),
            hintText: 'productName'.tr(),
          ),
          SizedBox(height: Sizes.height_16),
          ProductGroupField(
            selectedGroup: selectedGroup,
            onGroupChanged: onGroupChanged,
            errorText: errors['group'],
            isDesktop: isDesktop,
          ),
          if (enableVariations) ...[
            SizedBox(height: Sizes.height_16),
            // Is Parent Switch
            SwitchListTile(
              title: Text('isParent'.tr()),
              subtitle: Text('isParentDescription'.tr()),
              value: isParent,
              onChanged: (val) {
                // Prevent changing if has variations? handled by controller logic/snackbar ideally,
                // but here we just pass the value
                onIsParentChanged(val);
              },
              contentPadding: EdgeInsets.zero,
            ),
            if (!isParent) ...[
              SizedBox(height: Sizes.height_16),
              GenericDropdownField<ProductModel>(
                label: 'parentProduct'.tr(),
                selectedValue: parentProducts
                    .firstWhereOrNull((p) => p.id == selectedParentId),
                onValueChanged: (product) => onParentChanged(product?.id),
                // errorText: errors['parent_id'],
                isDesktop: isDesktop,
                options: parentProducts.where((p) => p.isParent).toList(),
                getDisplayText: (p) => p.name,
                getSearchText: (p) => p.name,
                placeholderText: 'selectParent'.tr(),
                searchHintText: 'search'.tr(),
                noOptionsText: 'noParentProducts'.tr(),
                showAddNew: false,
                showNoValueOption: true,
                noValueText: 'none'.tr(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
