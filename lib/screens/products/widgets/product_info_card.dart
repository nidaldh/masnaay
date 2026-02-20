import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductInfoCard extends StatefulWidget {
  final ProductModel product;

  const ProductInfoCard({super.key, required this.product});

  @override
  State<ProductInfoCard> createState() => _ProductInfoCardState();
}

class _ProductInfoCardState extends State<ProductInfoCard> {
  List<ProductAttribute> _attributeDefinitions = [];

  @override
  void initState() {
    super.initState();
    _loadAttributeDefinitions();
  }

  Future<void> _loadAttributeDefinitions() async {
    final attrs = await UserManager.getProductAttributes();
    if (mounted) {
      setState(() {
        _attributeDefinitions = attrs ?? [];
      });
    }
  }

  String _getAttributeLabel(String key) {
    final definition = _attributeDefinitions.firstWhere(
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
    final product = widget.product;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Price Section
            Center(
              child: Column(
                children: [
                  Text(
                    'salePrice'.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  Text(
                    numberFormatter.format(product.salePrice),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                          fontFamily: 'Cairo',
                        ),
                  ),
                ],
              ),
            ),
            SizedBox(height: Sizes.p24),
            const Divider(),
            SizedBox(height: Sizes.p16),
            _buildInfoRow(
              context,
              'costPrice'.tr(),
              product.costPrice != null
                  ? numberFormatter.format(product.costPrice!)
                  : '-',
            ),
            _buildInfoRow(
              context,
              'quantity'.tr(),
              product.quantity.toString(),
              valueColor: product.quantity <= 0 ? Colors.red : null,
            ),
            _buildInfoRow(context, 'group'.tr(), product.group ?? '-'),
            if (product.attributes.isNotEmpty) ...[
              SizedBox(height: Sizes.p8),
              const Divider(),
              SizedBox(height: Sizes.p8),
              ...product.attributes.entries
                  .where((e) => ![
                        'minPrice',
                        'quantityPerBox',
                        'editedOn',
                        'addedOn'
                      ].contains(e.key))
                  .map((e) => _buildInfoRow(
                      context, _getAttributeLabel(e.key), e.value.toString())),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value,
      {Widget? trailing, Color? valueColor}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.p8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontFamily: 'Cairo',
                  ),
            ),
          ),
          SizedBox(width: Sizes.p16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
