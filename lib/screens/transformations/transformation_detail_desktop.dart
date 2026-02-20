import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/models/transformation/transformation_input.dart';
import 'package:mahaly/models/transformation/transformation_output.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/transformation_detail_card.dart';

class TransformationDetailDesktop extends StatelessWidget {
  final ProductTransformation transformation;

  const TransformationDetailDesktop({
    super.key,
    required this.transformation,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context),
          SizedBox(height: Sizes.height_32),
          _buildDetailsGrid(context),
          SizedBox(height: Sizes.height_50),
          _buildProductComparisonSection(context),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'تفاصيل التحويلة',
          style: textTheme.headlineMedium,
        ),
        if (transformation.status != null)
          Chip(
            label: Text(transformation.status!),
            backgroundColor: colorScheme.secondaryContainer,
            labelStyle: textTheme.labelMedium
                ?.copyWith(color: colorScheme.onSecondaryContainer),
            padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16, vertical: Sizes.vertical_8),
          ),
      ],
    );
  }

  Widget _buildDetailsGrid(BuildContext context) {
    final details = [
      {
        'label': 'التاريخ',
        'value': dateFormatter.format(transformation.transformationDate),
        'icon': Icons.calendar_today
      }, // Date
      {
        'label': 'تخصيص التكلفة',
        'value': transformation.costAllocationMethod
            .replaceAll('_', ' ')
            .toUpperCase(),
        'icon': Icons.settings
      }, // Cost Allocation
      {
        'label': 'تاريخ الإنشاء',
        'value': dateFormatter.format(transformation.createdAt),
        'icon': Icons.add_circle_outline
      }, // Creation Date
    ];

    if (transformation.notes != null && transformation.notes!.isNotEmpty) {
      details.add({
        'label': 'ملاحظات',
        'value': transformation.notes!,
        'icon': Icons.notes
      }); // Notes
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        if (constraints.maxWidth > 1440) {
          crossAxisCount = 3;
        } else if (constraints.maxWidth > 1080) {
          crossAxisCount = 2;
        } else {
          crossAxisCount = 1;
        }
        double childAspectRatio =
            crossAxisCount == 1 ? 4 : (crossAxisCount == 2 ? 2.5 : 3);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: Sizes.width_20,
            mainAxisSpacing: Sizes.height_20,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: details.length,
          itemBuilder: (context, index) {
            final detail = details[index];
            return TransformationDetailCard(
              label: detail['label'] as String,
              value: detail['value'] as String,
              icon: detail['icon'] as IconData?,
            );
          },
        );
      },
    );
  }

  // Removed _buildDetailItem as it's replaced by TransformationDetailCard

  Widget _buildProductComparisonSection(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildProductListSection(
              context, 'المدخلات', transformation.inputs, true), // Inputs
        ),
        SizedBox(width: Sizes.width_32),
        Expanded(
          child: _buildProductListSection(
              context, 'المخرجات', transformation.outputs, false), // Outputs
        ),
      ],
    );
  }

  Widget _buildProductListSection(
      BuildContext context, String title, List<dynamic> items, bool isInput) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      elevation: Sizes.elevation_2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_15),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: Sizes.height_24),
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Sizes.vertical_35),
                  child: Text(
                    'لا توجد عناصر.', // No items.
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant.withOpacity(0.6),
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => Divider(
                  height: Sizes.height_32,
                  thickness: 1,
                  color: colorScheme.outlineVariant.withOpacity(0.5),
                ),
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

                  return MouseRegion(
                    cursor: SystemMouseCursors.click, // Indicate interactivity
                    child: InkWell(
                      onTap: () {
                        // Optional: Add navigation or detail view on tap
                      },
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      child: Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: Sizes.vertical_12),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                productName,
                                style: textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: Sizes.width_24),
                            Expanded(
                              flex: 2,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.inventory_2_outlined,
                                    size: Sizes.iconSize_18,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  SizedBox(width: Sizes.width_8),
                                  Expanded(
                                    child: Text(
                                      'الكمية: ${numberFormatter.format(quantity)}', // Quantity
                                      style: textTheme.bodyMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: Sizes.width_24),
                            Expanded(
                              flex: 2,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.attach_money,
                                    size: Sizes.iconSize_18,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  SizedBox(width: Sizes.width_8),
                                  Expanded(
                                    child: Text(
                                      'التكلفة: ${numberFormatter.format(costPrice)}', // Cost
                                      style: textTheme.bodyMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
