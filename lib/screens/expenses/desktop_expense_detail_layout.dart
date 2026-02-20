import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/expenses/components/expense_detail_components.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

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
          // Left column - Expense Details Card
          SizedBox(
            width: 380,
            child: _buildDetailsPanel(context),
          ),

          SizedBox(width: Sizes.width_20),

          // Right column - Payments List
          Expanded(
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
            SectionTitle(title: 'معلومات المصروف'),
            ...buildDetailRows(),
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
        if (expenseDetails.payments != null &&
            expenseDetails.payments!.isNotEmpty)
          _buildSummaryCard(context),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final paymentCount = expenseDetails.payments?.length ?? 0;
    final percentPaid = expenseDetails.total > 0
        ? (expenseDetails.paidAmount / expenseDetails.total * 100)
            .toStringAsFixed(1)
        : '0';

    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_20),
      child: DecoratedCard(
        children: [
          SectionTitle(title: 'ملخص الدفعات'),
          DetailRow(
            label: 'عدد الدفعات:',
            value: '$paymentCount',
            fontSize: Sizes.textSize_16,
          ),
          DetailRow(
            label: 'المبلغ المدفوع:',
            value: numberFormatter.format(expenseDetails.paidAmount),
            fontSize: Sizes.textSize_16,
          ),
          DetailRow(
            label: 'نسبة الدفع:',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: Sizes.paddingAll_16,
            right: Sizes.paddingAll_16,
            bottom: Sizes.paddingAll_16,
          ),
          child: Text(
            'سجل الدفعات',
            style: TextStyle(
              fontSize: Sizes.textSize_20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        Expanded(
          child: expenseDetails.payments == null ||
                  expenseDetails.payments!.isEmpty
              ? _buildEmptyPaymentsMessage()
              : _buildPaymentsList(),
        ),
      ],
    );
  }

  Widget _buildEmptyPaymentsMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.payments_outlined,
            size: Sizes.iconSize_80,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'لا توجد دفعات حتى الآن',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'أضف دفعة جديدة باستخدام زر "إضافة دفعة"',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              color: Colors.grey.shade600,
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
        payments: expenseDetails.payments ?? [],
        deletePayment: deletePayment,
        // showHeader: true,
      ),
    );
  }

  List<Widget> buildDetailRows() {
    // Using larger font sizes for desktop
    return [
      DetailRow(
        label: 'الاسم:',
        value: expenseDetails.name,
        fontSize: Sizes.textSize_18,
      ),
      DetailRow(
        label: 'الفئة:',
        value: expenseDetails.category,
        fontSize: Sizes.textSize_18,
      ),
      DetailRow(
        label: 'التاريخ:',
        value: dateFormatter.format(DateTime.parse(expenseDetails.date)),
        fontSize: Sizes.textSize_18,
      ),
      DetailRow(
        label: 'المجموع:',
        value: numberFormatter.format(expenseDetails.total),
        fontSize: Sizes.textSize_18,
      ),
      if (expenseDetails.total > expenseDetails.paidAmount)
        DetailRow(
          label: 'المبلغ المتبقي:',
          value: numberFormatter.format(
            expenseDetails.total - expenseDetails.paidAmount,
          ),
          isHighlighted: true,
          fontSize: Sizes.textSize_18,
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
