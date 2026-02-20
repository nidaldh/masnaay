import 'package:flutter/material.dart';
import '../../models/product/product_model.dart';
import '../../utils/sizes.dart';

class ProductInfoCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onChangeProduct;
  final bool isEditing;

  const ProductInfoCard({
    super.key,
    required this.product,
    this.onChangeProduct,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withOpacity(0.2),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.inventory_2,
                      color: colorScheme.primary, size: Sizes.iconSize_24),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      product.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_8),
              Row(
                children: [
                  Text(
                    'رمز المنتج:',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(width: Sizes.width_4),
                  Text(
                    product.id,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_4),
              Row(
                children: [
                  Text(
                    'المخزون المتاح:',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(width: Sizes.width_4),
                  Text(
                    '${product.quantity}',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: product.quantity > 0
                          ? Colors.green[700]
                          : Colors.red[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!isEditing && onChangeProduct != null)
          Padding(
            padding: EdgeInsets.only(top: Sizes.paddingAll_12),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete, color: Colors.red),
              label: Text('تغيير المنتج', style: TextStyle(color: Colors.red)),
              onPressed: onChangeProduct,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red),
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.horizontal_16,
                  vertical: Sizes.vertical_12,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
