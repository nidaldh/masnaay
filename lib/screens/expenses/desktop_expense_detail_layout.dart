import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/expenses/components/expense_detail_components.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:easy_localization/easy_localization.dart';

/// Desktop-specific layout for the expense detail screen with two-column approach
class DesktopExpenseDetailLayout extends StatelessWidget {
  final ExpenseModel expenseDetails;
  final Function(PaymentModel) deletePayment;

  const DesktopExpenseDetailLayout({
    super.key,
    required this.expenseDetails,
    required this.deletePayment,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: _buildDetailsPanel(context),
          ),
          Expanded(
            flex: 3,
            child: _buildPaymentsPanel(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsPanel(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Details Card with larger text
        DecoratedCard(
          padding: EdgeInsets.all(Sizes.paddingAll_20),
          children: [
            SectionTitle(title: 'expenseInfoSection'.tr()),
            DetailRow(
              label: 'expenseName'.tr(),
              value: expenseDetails.name,
              fontSize: Sizes.textSize_18,
            ),
            DetailRow(
              label: 'expenseCategoryLabel'.tr(),
              value: expenseDetails.category,
              fontSize: Sizes.textSize_18,
            ),
            DetailRow(
              label: 'date'.tr(),
              value: dateFormatter.format(DateTime.parse(expenseDetails.date)),
              fontSize: Sizes.textSize_18,
            ),
            DetailRow(
              label: 'expenseTotalLabel'.tr(),
              value: numberFormatter.format(expenseDetails.total),
              fontSize: Sizes.textSize_18,
            ),
            if (expenseDetails.total > expenseDetails.paidAmount)
              DetailRow(
                label: 'remainingAmountLabel'.tr(),
                value: numberFormatter.format(
                  expenseDetails.total - expenseDetails.paidAmount,
                ),
                isHighlighted: true,
                fontSize: Sizes.textSize_18,
              ),
          ],
        ),

        // Add Payment Button
        if (expenseDetails.total > expenseDetails.paidAmount)
          Padding(
            padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_20),
            child: Center(
              child: AddPaymentButton(
                width: 300,
                onPressed: () => _navigateToAddPayment(context),
              ),
            ),
          ),

        // Quick summary section
        if (expenseDetails.payments.isNotEmpty) _buildSummaryCard(context),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final theme = Theme.of(context);
    final paymentCount = expenseDetails.payments.length;
    final percentPaid = expenseDetails.total > 0
        ? (expenseDetails.paidAmount / expenseDetails.total * 100)
            .toStringAsFixed(1)
        : '0';

    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
      child: DecoratedCard(
        children: [
          SectionTitle(title: 'paymentsSummarySection'.tr()),
          DetailRow(
            label: 'paymentCountLabel'.tr(),
            value: '$paymentCount',
            fontSize: Sizes.textSize_16,
          ),
          DetailRow(
            label: 'paidAmountLabel'.tr(),
            value: numberFormatter.format(expenseDetails.paidAmount),
            fontSize: Sizes.textSize_16,
          ),
          DetailRow(
            label: 'paymentPercentageLabel'.tr(),
            value: '$percentPaid%',
            fontSize: Sizes.textSize_16,
            isHighlighted: percentPaid != '100.0',
            highlightColor:
                percentPaid == '100.0' ? Colors.green : Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsPanel(BuildContext context) {
    return expenseDetails.payments.isEmpty
        ? _buildEmptyPaymentsMessage(context)
        : _buildPaymentsList();
  }

  Widget _buildEmptyPaymentsMessage(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.payments_outlined,
            size: Sizes.iconSize_80,
            color: theme.colorScheme.onSurface.withAlpha(40),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'noPaymentsYet'.tr(),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(70),
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'addPaymentHint'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(70),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsList() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: PaymentsListWidget(
        payments: expenseDetails.payments,
        deletePayment: deletePayment,
        // showHeader: true,
      ),
    );
  }

  void _navigateToAddPayment(BuildContext context) async {
    await navigateTo(
      '/expense-payment',
      extra: {
        'expense': expenseDetails,
      },
    );

    // Refresh is handled in the parent widget
  }
}
