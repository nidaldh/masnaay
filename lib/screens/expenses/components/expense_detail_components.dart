import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// A detail row with label and value
class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;
  final Color? highlightColor;
  final double fontSize;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.isHighlighted = false,
    this.highlightColor = Colors.red,
    this.fontSize = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_8,
        vertical: Sizes.vertical_6,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              color: isHighlighted ? highlightColor : null,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: isHighlighted ? highlightColor : null,
              ),
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}

/// A decorated card with consistent styling
class DecoratedCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double elevation;

  const DecoratedCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(16.0),
    this.elevation = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      padding: padding,
      child: Column(
        spacing: Sizes.paddingAll_5,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

/// A section title with consistent styling
class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.vertical_16,
        horizontal: Sizes.horizontal_8,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: Sizes.textSize_18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

/// A button to add a payment
class AddPaymentButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double width;

  const AddPaymentButton({
    super.key,
    required this.onPressed,
    this.width = 200.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: Sizes.vertical_12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
        ),
        child: const Text('إضافة دفعة'),
      ),
    );
  }
}

/// A message to display when expense is not found
class ExpenseNotFoundMessage extends StatelessWidget {
  const ExpenseNotFoundMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: Sizes.iconSize_80,
            color: colorScheme.onSurface.withOpacity(0.4),
          ),
          SizedBox(height: Sizes.height_20),
          Text(
            'لم يتم العثور على تفاصيل المصروف.',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
