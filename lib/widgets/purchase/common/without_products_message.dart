import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class WithoutProductsMessage extends StatelessWidget {
  final double? iconSize;

  const WithoutProductsMessage({super.key, this.iconSize});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'purchaseWithoutProductsEnabled'.tr(),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'purchaseEnterTotalAndNotes'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
