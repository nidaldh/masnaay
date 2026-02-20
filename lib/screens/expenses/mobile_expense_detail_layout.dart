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

/// Mobile-specific layout for the expense detail screen
class MobileExpenseDetailLayout extends StatelessWidget {
  final ExpenseModel expenseDetails;
  final Function(PaymentModel) deletePayment;

  const MobileExpenseDetailLayout({
    super.key,
    required this.expenseDetails,
    required this.deletePayment,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Details Card
            DecoratedCard(
              children: [
                DetailRow(
                  label: 'expense_name_label'.tr(),
                  value: expenseDetails.name,
                ),
                DetailRow(
                  label: 'expense_category_label'.tr(),
                  value: expenseDetails.category,
                ),
                DetailRow(
                  label: 'expense_date_label'.tr(),
                  value:
                      dateFormatter.format(DateTime.parse(expenseDetails.date)),
                ),
                DetailRow(
                  label: 'expense_total_label'.tr(),
                  value: numberFormatter.format(expenseDetails.total),
                ),
                if (expenseDetails.total > expenseDetails.paidAmount)
                  DetailRow(
                    label: 'remaining_amount_label'.tr(),
                    value: numberFormatter.format(
                      expenseDetails.total - expenseDetails.paidAmount,
                    ),
                    isHighlighted: true,
                  ),
              ],
            ),

            SizedBox(height: Sizes.height_16),

            // Payments List
            PaymentsListWidget(
              payments: expenseDetails.payments,
              deletePayment: deletePayment,
            ),

            // Add Payment Button (if expense not fully paid)
            if (expenseDetails.total > expenseDetails.paidAmount)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                child: Center(
                  child: AddPaymentButton(
                    onPressed: () => _navigateToAddPayment(context),
                  ),
                ),
              ),
          ],
        ),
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
