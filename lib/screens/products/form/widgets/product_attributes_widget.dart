import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/options_service.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/form_field_builder.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductAttributesWidget extends StatelessWidget {
  final List<ProductAttribute> attributes;
  final Map<String, dynamic> formValues;
  final Map<String, dynamic> errors;
  final OptionsService optionsService;
  final Function(Function) setState;
  final bool isDesktop;

  const ProductAttributesWidget({
    super.key,
    required this.attributes,
    required this.formValues,
    required this.errors,
    required this.optionsService,
    required this.setState,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    if (attributes.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    if (isDesktop) {
      return _buildDesktopAttributes(context, colorScheme);
    } else {
      return _buildMobileAttributes(context, colorScheme);
    }
  }

  Widget _buildDesktopAttributes(
      BuildContext context, ColorScheme colorScheme) {
    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductFormCommon.buildSectionHeader(
            context: context,
            title: 'additionalAttributes'.tr(),
            colorScheme: colorScheme,
            icon: Icons.category,
            isDesktop: true,
          ),
          SizedBox(height: Sizes.height_16),
          _buildAttributesList(colorScheme),
        ],
      ),
    );
  }

  Widget _buildMobileAttributes(BuildContext context, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductFormCommon.buildSectionHeader(
          context: context,
          title: 'additionalAttributes'.tr(),
          colorScheme: colorScheme,
          isDesktop: false,
        ),
        ProductFormCommon.buildCard(
          colorScheme: colorScheme,
          isDesktop: false,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: attributes.length,
            separatorBuilder: (_, __) => Divider(height: Sizes.paddingAll_20),
            itemBuilder: (context, index) {
              return _buildFormField(context, attributes[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAttributesList(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: colorScheme.outlineVariant.withAlpha(30)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: attributes.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 1,
          indent: Sizes.paddingAll_16,
          endIndent: Sizes.paddingAll_16,
          color: colorScheme.outlineVariant.withAlpha(20),
        ),
        itemBuilder: (context, index) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical: Sizes.paddingAll_10,
            ),
            child: _buildFormField(context, attributes[index]),
          );
        },
      ),
    );
  }

  Widget _buildFormField(BuildContext context, ProductAttribute attribute) {
    return buildFormField(
      context,
      attribute,
      formValues,
      errors,
      setState,
      optionsService,
    );
  }
}
