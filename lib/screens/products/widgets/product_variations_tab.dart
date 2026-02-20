import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/screens/products/product_details_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductVariationsSection extends StatelessWidget {
  final List<ProductModel> variations;
  final List<ProductAttribute> attributeDefinitions;

  const ProductVariationsSection({
    super.key,
    required this.variations,
    required this.attributeDefinitions,
  });

  String _getAttributeLabel(String key) {
    final definition = attributeDefinitions.firstWhere(
      (attr) => attr.key == key,
      orElse: () => ProductAttribute(
        key: key,
        name: key,
        type: FieldType.text,
        isMandatory: false,
      ),
    );
    return definition.name;
  }

  @override
  Widget build(BuildContext context) {
    if (variations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.layers_clear_rounded,
                size: 64.r, color: Colors.grey[200]),
            SizedBox(height: Sizes.p16),
            Text(
              'noVariations'.tr(),
              style: TextStyle(color: Colors.grey[400], fontFamily: 'Cairo'),
            ),
          ],
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: variations.length,
      itemBuilder: (context, index) {
        final variation = variations[index];
        return Container(
          margin: EdgeInsets.only(bottom: 12.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Sizes.radius_12),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: Sizes.p16,
              vertical: Sizes.p8,
            ),
            title: Text(
              variation.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: Sizes.p4),
                Row(
                  children: [
                    Icon(Icons.inventory_2_outlined,
                        size: 14.r, color: Colors.grey),
                    SizedBox(width: Sizes.p4),
                    Text(
                      '${'quantity'.tr()}: ${variation.quantity}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                if (variation.attributes.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 6.r),
                    child: Wrap(
                      spacing: Sizes.p8,
                      children: variation.attributes.entries
                          .where((e) => ![
                                'minPrice',
                                'quantityPerBox',
                                'editedOn',
                                'addedOn'
                              ].contains(e.key))
                          .map((e) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Sizes.p8,
                                  vertical: 2.r,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.05),
                                  borderRadius:
                                      BorderRadius.circular(Sizes.radius_4),
                                ),
                                child: Text(
                                  '${_getAttributeLabel(e.key)}: ${e.value}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: colorScheme.primary,
                                        fontSize: 10,
                                      ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  numberFormatter.format(variation.salePrice),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                    fontFamily: 'Cairo',
                    fontSize: 16,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey[400]),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailsScreen(
                    productId: variation.id,
                    productName: variation.name,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
