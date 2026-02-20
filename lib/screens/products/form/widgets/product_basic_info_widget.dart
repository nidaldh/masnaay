import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_validation.dart';
import 'package:mahaly/screens/products/form/widgets/product_group_field.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductBasicInfoWidget extends StatelessWidget {
  final TextEditingController nameController;
  final Map<String, dynamic> errors;
  final Function(Function) setState;
  final bool isDesktop;
  final String? selectedGroup;
  final Function(String?) onGroupChanged;

  const ProductBasicInfoWidget({
    super.key,
    required this.nameController,
    required this.errors,
    required this.setState,
    this.isDesktop = false,
    this.selectedGroup,
    required this.onGroupChanged,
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
        ],
      ),
    );
  }
}
