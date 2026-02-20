import 'package:flutter/material.dart';
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class ReturnProductCard extends StatefulWidget {
  final ReturnProductModel product;
  final num quantity;
  final num price;
  final String? validationMessage;
  final Function(num) onQuantityChanged;
  final Function(num) onPriceChanged;
  final VoidCallback onRemove;
  final bool enabled;

  const ReturnProductCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.price,
    this.validationMessage,
    required this.onQuantityChanged,
    required this.onPriceChanged,
    required this.onRemove,
    this.enabled = true,
  });

  @override
  State<ReturnProductCard> createState() => _ReturnProductCardState();
}

class _ReturnProductCardState extends State<ReturnProductCard> {
  late TextEditingController quantityController;
  late TextEditingController priceController;

  @override
  void initState() {
    super.initState();
    quantityController =
        TextEditingController(text: widget.quantity.toString());
    priceController = TextEditingController(text: widget.price.toString());
  }

  @override
  void didUpdateWidget(ReturnProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quantity != widget.quantity) {
      quantityController.text = widget.quantity.toString();
    }
    if (oldWidget.price != widget.price) {
      priceController.text = widget.price.toString();
    }
  }

  @override
  void dispose() {
    quantityController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalPrice = widget.quantity * widget.price;

    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.productName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'رقم المنتج: ${widget.product.productId}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color
                              ?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.enabled)
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: widget.onRemove,
                    tooltip: 'حذف المنتج',
                  ),
              ],
            ),

            SizedBox(height: Sizes.height_12),

            // Quantity and Price inputs
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomizedInputField(
                    controller: quantityController,
                    labelText: 'الكمية',
                    keyboardType: TextInputType.number,
                    enabled: widget.enabled,
                    onChanged: (value) {
                      final newQuantity = num.tryParse(value) ?? 0;
                      widget.onQuantityChanged(newQuantity);
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? 0) <= 0) {
                        return 'غير صالح';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Expanded(
                  flex: 3,
                  child: CustomizedInputField(
                    controller: priceController,
                    labelText: 'السعر',
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    enabled: widget.enabled,
                    onChanged: (value) {
                      final newPrice = num.tryParse(value) ?? 0;
                      widget.onPriceChanged(newPrice);
                    },
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty ||
                          (num.tryParse(value) ?? -1) < 0) {
                        return 'غير صالح';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_16,
                    ),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(
                          color: theme.primaryColor.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المجموع',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Sizes.height_2),
                        Text(
                          numberFormatter.format(totalPrice),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Validation message
            if (widget.validationMessage != null) ...[
              SizedBox(height: Sizes.height_8),
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_4),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 16),
                    SizedBox(width: Sizes.width_8),
                    Expanded(
                      child: Text(
                        widget.validationMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
