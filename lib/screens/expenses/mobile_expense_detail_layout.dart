import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/expenses/components/expense_detail_components.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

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
              children: _buildDetailRows(),
            ),

            SizedBox(height: Sizes.height_16),

            // Payments List
            PaymentsListWidget(
              payments: expenseDetails.payments ?? [],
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

  List<Widget> _buildDetailRows() {
    return [
      DetailRow(
        label: 'الاسم:',
        value: expenseDetails.name,
      ),
      DetailRow(
        label: 'الفئة:',
        value: expenseDetails.category,
      ),
      DetailRow(
        label: 'التاريخ:',
        value: dateFormatter.format(DateTime.parse(expenseDetails.date)),
      ),
      DetailRow(
        label: 'المجموع:',
        value: numberFormatter.format(expenseDetails.total),
      ),
      if (expenseDetails.total > expenseDetails.paidAmount)
        DetailRow(
          label: 'المبلغ المتبقي:',
          value: numberFormatter.format(
            expenseDetails.total - expenseDetails.paidAmount,
          ),
          isHighlighted: true,
        ),
    ];
  }

  void _navigateToAddPayment(BuildContext context) async {
    final added = await router.push(
      '/expense-payment',
      extra: {
        'expense': expenseDetails,
      },
    );

    // Refresh is handled in the parent widget
  }
}
