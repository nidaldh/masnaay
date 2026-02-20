import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:easy_localization/easy_localization.dart';

class VendorPaymentsSection extends StatelessWidget {
  final List<PaymentModel> payments;
  final bool isLoadingPayments;
  final VoidCallback onAddPayment;
  final Function(PaymentModel) onDeletePayment;

  const VendorPaymentsSection({
    super.key,
    required this.payments,
    required this.isLoadingPayments,
    required this.onAddPayment,
    required this.onDeletePayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme
                  .surface, // Use a slightly different background for the header
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments, color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'payments'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: Sizes.width_12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Sizes.radius_20),
                      ),
                      child: Text(
                        '${payments.length}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // Add payment button
                ElevatedButton.icon(
                  onPressed: onAddPayment,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('add_payment'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.green, // Keep consistent with original
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingPayments
                ? const Center(child: CircularProgressIndicator())
                : payments.isEmpty
                    ? _buildEmptyPaymentsState(context)
                    : _buildPaymentsContent(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPaymentsState(BuildContext context) {
    final theme = Theme.of(context);
    // final colorScheme = theme.colorScheme; // Not used here

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1), // Keep consistent
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: Colors.green, // Keep consistent
              size: 40,
            ),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'no_payments'.tr(),
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'add_new_payments'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600, // Keep consistent
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsContent(BuildContext context) {
    // final theme = Theme.of(context); // Not used here

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_8), // Consistent padding
      child: PaymentsListWidget(
        payments: payments,
        deletePayment: onDeletePayment,
      ),
    );
  }
}
