import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/decorated_card.dart';

/// A reusable order notes card widget.
///
/// This widget displays order notes with consistent styling
/// across mobile and desktop layouts.
class OrderNotesCard extends StatelessWidget {
  /// The order details containing the notes
  final OrderModel orderDetails;

  /// Whether this is for mobile layout (affects styling)
  final bool isMobile;

  /// Custom padding for the card
  final EdgeInsetsGeometry? padding;

  const OrderNotesCard({
    super.key,
    required this.orderDetails,
    this.isMobile = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool hasNotes =
        orderDetails.notes != null && orderDetails.notes!.isNotEmpty;
    final effectivePadding = padding ??
        EdgeInsets.all(
          isMobile ? Sizes.paddingAll_16 : Sizes.paddingAll_24,
        );

    return DecoratedCard(
      padding: effectivePadding,
      children: [
        Row(
          children: [
            Icon(
              Icons.note_outlined,
              color: colorScheme.primary,
              size: isMobile ? Sizes.iconSize_20 : Sizes.iconSize_24,
            ),
            SizedBox(width: isMobile ? Sizes.width_8 : Sizes.width_12),
            Text(
              'notes'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
            ),
          ],
        ),
        Divider(height: isMobile ? Sizes.height_20 : Sizes.height_30),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(
            isMobile ? Sizes.paddingAll_12 : Sizes.paddingAll_16,
          ),
          decoration: BoxDecoration(
            color: hasNotes
                ? colorScheme.primaryContainer.withAlpha(30)
                : colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(
              isMobile ? Sizes.radius_8 : Sizes.radius_10,
            ),
            border: Border.all(
              color: hasNotes
                  ? colorScheme.primaryContainer
                  : colorScheme.outline.withAlpha(50),
              width: 1,
            ),
          ),
          child: Text(
            hasNotes ? orderDetails.notes! : 'orderNoNotes'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: hasNotes
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withAlpha(70),
                  fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
                ),
          ),
        ),
      ],
    );
  }
}
