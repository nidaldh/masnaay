import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/models/transformation/transformation_input.dart';
import 'package:mahaly/models/transformation/transformation_output.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class TransformationDetailMobile extends StatelessWidget {
  final ProductTransformation transformation;

  const TransformationDetailMobile({
    super.key,
    required this.transformation,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailCard(context, 'التاريخ',
              dateFormatter.format(transformation.transformationDate)),
          _buildDetailCard(
              context,
              'تخصيص التكلفة',
              transformation.costAllocationMethod
                  .replaceAll('_', ' ')
                  .toUpperCase()),
          if (transformation.notes != null && transformation.notes!.isNotEmpty)
            _buildDetailCard(context, 'ملاحظات', transformation.notes!),
          if (transformation.status != null)
            _buildDetailCard(context, 'الحالة', transformation.status!),
          _buildDetailCard(context, 'تاريخ الإنشاء',
              dateFormatter.format(transformation.createdAt)),
          _buildDetailCard(context, 'آخر تحديث',
              dateFormatter.format(transformation.updatedAt)),
          SizedBox(height: Sizes.height_20),
          _buildProductListSection(context, 'المدخلات', transformation.inputs),
          SizedBox(height: Sizes.height_20),
          _buildProductListSection(context, 'المخرجات', transformation.outputs),
        ],
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, String label, String value) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductListSection(
      BuildContext context, String title, List<dynamic> items) {
    // Determine item type for formatting
    bool isInput = items is List<TransformationInput>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        SizedBox(height: Sizes.height_8),
        if (items.isEmpty)
          Text(
            'لا توجد عناصر.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withOpacity(0.6),
                ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              String productName = '';
              double quantity = 0;
              double costPrice = 0;

              if (isInput && item is TransformationInput) {
                productName = item.productName;
                quantity = item.quantity;
                costPrice = item.costPrice;
              } else if (!isInput && item is TransformationOutput) {
                productName = item.productName;
                quantity = item.quantity;
                costPrice = item.costPrice;
              }

              return Card(
                margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(height: Sizes.height_4),
                      Row(
                        children: [
                          Icon(
                            Icons.inventory_2,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          SizedBox(width: Sizes.width_4),
                          Text(
                            'الكمية: ${numberFormatter.format(quantity)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.attach_money,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          SizedBox(width: Sizes.width_4),
                          Text(
                            'سعر التكلفة: ${numberFormatter.format(costPrice)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
