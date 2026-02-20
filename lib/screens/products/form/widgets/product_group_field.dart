import 'package:flutter/material.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/widgets/generic_dropdown_field.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductGroupField extends StatelessWidget {
  final String? selectedGroup;
  final Function(String?) onGroupChanged;
  final String? errorText;
  final bool isDesktop;

  const ProductGroupField({
    super.key,
    this.selectedGroup,
    required this.onGroupChanged,
    this.errorText,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final groups = productProvider.groups.toList()..sort();

    return GenericDropdownField<String>(
      label: 'productGroup'.tr(),
      selectedValue: selectedGroup,
      onValueChanged: onGroupChanged,
      errorText: errorText,
      isDesktop: isDesktop,
      options: groups,
      getDisplayText: (group) => group,
      getSearchText: (group) => group,
      noValueText: 'noGroup'.tr(),
      placeholderText: 'groupPlaceholder'.tr(),
      searchHintText: 'searchGroups'.tr(),
      addNewHintText: 'addNewGroup'.tr(),
      addNewButtonText: 'addNewGroup'.tr(),
      noOptionsText: 'noGroups'.tr(),
      showAddNew: true,
      showNoValueOption: true,
      onAddNew: (newGroup) {
        productProvider.addGroup(newGroup);
        onGroupChanged(newGroup);
      },
    );
  }
}
