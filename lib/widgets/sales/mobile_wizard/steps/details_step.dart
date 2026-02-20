import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/manual_step.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/products_step.dart';
import 'package:mahaly/widgets/sales/sales_type_toggle.dart';

class DetailsStep extends StatelessWidget {
  final SalesProvider provider;
  final TextEditingController searchController;
  final List invoiceAttributes;

  const DetailsStep({
    super.key,
    required this.provider,
    required this.searchController,
    required this.invoiceAttributes,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sales Type Toggle at the top
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
            child: SalesTypeToggle(
              provider: provider,
              isCompact: true,
            ),
          ),

          AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: provider.hasProducts
                ? ProductsStep(
                    key: ValueKey('products'),
                    provider: provider,
                    searchController: searchController,
                    invoiceAttributes: invoiceAttributes,
                  )
                : ManualStep(
                    key: ValueKey('manual'),
                    provider: provider,
                  ),
          ),
        ],
      ),
    );
  }
}
