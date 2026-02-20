import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/desktop/customer_info_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_action_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart';
import 'package:mahaly/widgets/sales/desktop/product_search_section.dart';
import 'package:provider/provider.dart';

/// A refactored OrderSummaryConfirmationCard that uses smaller component widgets
/// for better maintainability and code organization
class OrderSummaryConfirmationCard extends StatelessWidget {
  final bool isFullyPaid;
  final bool isLoading;
  final VoidCallback onConfirm;
  final ValueChanged<bool> onFullyPaidChanged;
  final VoidCallback onCustomerSelected;
  final TextEditingController searchController;
  final List invoiceAttributes;

  const OrderSummaryConfirmationCard({
    super.key,
    required this.isFullyPaid,
    required this.isLoading,
    required this.onConfirm,
    required this.onFullyPaidChanged,
    required this.onCustomerSelected,
    required this.searchController,
    required this.invoiceAttributes,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compactLayout = MediaQuery.of(context).size.height < 700;

    return Card(
      elevation: 3,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Consumer<SalesProvider>(
          builder: (context, provider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Sizes.height_16,
              children: [
                ProductSearchSection(
                  searchController: searchController,
                  invoiceAttributes: invoiceAttributes,
                  provider: provider,
                ),
                if (provider.selectedProducts.isEmpty)
                  SizedBox.shrink()
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Summary Section with discount functionality
                      CustomerInfoSection(
                        provider: provider,
                        onCustomerSelected: onCustomerSelected,
                      ),

                      OrderSummarySection(provider: provider),

                      // Payment Section with payment options
                      PaymentSection(
                        provider: provider,
                        compactLayout: compactLayout,
                        isFullyPaid: isFullyPaid,
                        onFullyPaidChanged: onFullyPaidChanged,
                      ),

                      OrderSummaryUtils.buildErrorMessage(
                          context, provider.errorMessages),

                      // Order Action Section (confirm button)
                      OrderActionSection(
                        provider: provider,
                        compactLayout: compactLayout,
                        isLoading: isLoading,
                        isFullyPaid: isFullyPaid,
                        onConfirm: onConfirm,
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
