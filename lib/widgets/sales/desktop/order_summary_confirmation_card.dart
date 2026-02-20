import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/desktop/customer_info_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_action_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_section.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_utils.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart';
import 'package:mahaly/widgets/sales/sales_manual_entry_fields.dart';
import 'package:mahaly/widgets/sales/sales_type_toggle.dart';
import 'package:provider/provider.dart';

/// A refactored OrderSummaryConfirmationCard that uses smaller component widgets
/// for better maintainability and code organization
class OrderSummaryConfirmationCard extends StatelessWidget {
  final VoidCallback onCustomerSelected;
  final PaymentState paymentState;
  final ValueChanged<PaymentState> onPaymentStateChanged;
  final dynamic orderId;

  const OrderSummaryConfirmationCard({
    super.key,
    required this.onCustomerSelected,
    required this.paymentState,
    required this.onPaymentStateChanged,
    this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compactLayout = MediaQuery.of(context).size.height < 700;

    return Card(
      elevation: 3,
      shadowColor: theme.colorScheme.shadow.withAlpha(30),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary Section with discount functionality
                    CustomerInfoSection(
                      provider: provider,
                      onCustomerSelected: onCustomerSelected,
                      orderId: orderId,
                    ),

                    WithoutProductSection(),
                    OrderSummarySection(provider: provider),

                    PaymentSection(
                      provider: provider,
                      compactLayout: compactLayout,
                      paymentState: paymentState,
                      onPaymentStateChanged: onPaymentStateChanged,
                      orderId: orderId,
                    ),

                    OrderSummaryUtils.buildErrorMessage(
                        context, provider.errorMessages),

                    // Order Action Section (confirm button)
                    OrderActionSection(
                      provider: provider,
                      compactLayout: compactLayout,
                      paymentState: paymentState,
                      orderId: orderId,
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

class WithoutProductSection extends StatelessWidget {
  const WithoutProductSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Consumer<SalesProvider>(
          builder: (context, salesProvider, _) {
            return Column(
              spacing: Sizes.height_16,
              children: [
                SalesTypeToggle(provider: salesProvider),
                SalesManualEntryFields(
                  provider: salesProvider,
                  // isEdit: orderId != null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
