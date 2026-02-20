import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';

class PaymentsListWidget extends StatefulWidget {
  final List<PaymentModel> payments;
  final Function(PaymentModel) deletePayment;

  const PaymentsListWidget({
    super.key,
    required this.payments,
    required this.deletePayment,
  });

  @override
  _PaymentsListWidgetState createState() => _PaymentsListWidgetState();
}

class _PaymentsListWidgetState extends State<PaymentsListWidget> {
  @override
  void initState() {
    super.initState();
  }

  // Calculate total credits (received payments)
  double _calculateTotalCredits() {
    return widget.payments
        .where(
            (payment) => payment.paymentDirection == PaymentDirection.received)
        .fold(0.0, (sum, payment) => sum + (payment.amount));
  }

  // Calculate total debits (paid payments)
  double _calculateTotalDebits() {
    return widget.payments
        .where((payment) => payment.paymentDirection == PaymentDirection.pay)
        .fold(0.0, (sum, payment) => sum + (payment.amount));
  }

  // Calculate net balance (credits - debits)
  double _calculateNetBalance() {
    return _calculateTotalCredits() - _calculateTotalDebits();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDesktop = ResponsiveUtils.isLargeScreen(context);

    return isDesktop
        ? _buildDesktopLayout(theme, colorScheme)
        : _buildMobileLayout(theme, colorScheme);
  }

  Widget _buildPaymentSummaryCard(ThemeData theme, ColorScheme colorScheme) {
    final totalCredits = _calculateTotalCredits();
    final totalDebits = _calculateTotalDebits();
    final netBalance = _calculateNetBalance();
    final balanceColor = netBalance >= 0 ? Colors.green : Colors.red;

    if (totalCredits == 0 && totalDebits == 0) {
      return SizedBox.shrink(); // Don't show summary if no payments
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'paymentSummary'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  theme,
                  title: 'totalCredits'.tr(),
                  amount: totalCredits,
                  icon: Icons.arrow_downward,
                  color: Colors.green,
                ),
                _buildSummaryItem(
                  theme,
                  title: 'totalDebits'.tr(),
                  amount: totalDebits,
                  icon: Icons.arrow_upward,
                  color: Colors.red,
                ),
                _buildSummaryItem(
                  theme,
                  title: 'netBalance'.tr(),
                  amount: netBalance,
                  icon: Icons.account_balance_wallet,
                  color: balanceColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Build a single summary item
  Widget _buildSummaryItem(
    ThemeData theme, {
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: Sizes.iconSize_16),
              SizedBox(width: Sizes.width_4),
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            numberFormatter.format(amount),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Desktop optimized layout with a data table approach
  Widget _buildDesktopLayout(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        _buildPaymentSummaryCard(theme, colorScheme),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Table header
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(Sizes.radius_12),
                    topRight: Radius.circular(Sizes.radius_12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTableHeader('paymentDate'.tr(), 2, theme),
                    _buildTableHeader(
                      'receive'.tr(),
                      2,
                      theme,
                      color: Colors.green,
                    ),
                    _buildTableHeader('pay'.tr(), 2, theme, color: Colors.red),
                    _buildTableHeader('paymentType'.tr(), 2, theme),
                  ],
                ),
              ),

              // Table content
              Expanded(
                child: widget.payments.isEmpty
                    ? Center(
                        child: Text('noPayments'.tr(),
                            style: theme.textTheme.bodyMedium),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: widget.payments.length,
                        separatorBuilder: (context, index) =>
                            Divider(height: 1),
                        itemBuilder: (context, index) {
                          final payment = widget.payments[index];
                          return _buildDesktopPaymentRow(
                              payment, theme, colorScheme);
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Mobile optimized layout with expansion panels
  Widget _buildMobileLayout(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: widget.payments.length,
            itemBuilder: (context, index) {
              final payment = widget.payments[index];
              return _buildMobilePaymentCard(
                  payment, index, theme, colorScheme);
            },
          ),
        ],
      ),
    );
  }

  // Desktop payment row with inline actions
  Widget _buildDesktopPaymentRow(
      PaymentModel payment, ThemeData theme, ColorScheme colorScheme) {
    final dateString =
        dateFormatter.format(payment.createdAt ?? DateTime.now());
    final amountString = numberFormatter.format(payment.amount);
    final isCheck = payment.type.isCheck;
    final typeString = isCheck ? 'check'.tr() : 'cash'.tr();
    final isReceived = payment.paymentDirection == PaymentDirection.received;

    return InkWell(
      onTap: () {
        _showPaymentDetailsDialog(payment);
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16,
          vertical: Sizes.paddingAll_12,
        ),
        child: Row(
          children: [
            // Date column
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Icon(Icons.calendar_today,
                      color: colorScheme.primary, size: Sizes.iconSize_20),
                  SizedBox(width: Sizes.width_8),
                  Text(
                    dateString,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              flex: 2,
              child: isReceived
                  ? Row(
                      children: [
                        Text(
                          amountString,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    )
                  : SizedBox(), // Empty if not a credit
            ),

            // Debit column - only shows value if payment is made
            Expanded(
              flex: 2,
              child: !isReceived
                  ? Row(
                      children: [
                        Text(
                          amountString,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    )
                  : SizedBox(), // Empty if not a debit
            ),
            Expanded(
              flex: 2,
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_10,
                    vertical: Sizes.paddingAll_4),
                decoration: BoxDecoration(
                  color: isCheck
                      ? Colors.purple.withAlpha(10)
                      : Colors.blue.withAlpha(10),
                  borderRadius: BorderRadius.circular(Sizes.radius_20),
                ),
                child: Text(
                  typeString,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isCheck ? Colors.purple : Colors.blue,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mobile payment card with expansion
  Widget _buildMobilePaymentCard(PaymentModel payment, int index,
      ThemeData theme, ColorScheme colorScheme) {
    final dateString =
        dateFormatter.format(payment.createdAt ?? DateTime.now());
    final amountString = numberFormatter.format(payment.amount);
    final isCheck = payment.type.isCheck;
    final typeString = isCheck ? 'check'.tr() : 'cash'.tr();
    final isReceived = payment.paymentDirection == PaymentDirection.received;
    final directionString = isReceived ? 'receive'.tr() : 'pay'.tr();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(
          color: isReceived
              ? Colors.green.withAlpha(20)
              : Colors.red.withAlpha(20),
          width: Sizes.size_1,
        ),
      ),
      child: ListTile(
        onTap: () {
          _showPaymentDetailsDialog(payment);
        },
        title: Row(
          children: [
            Text(
              typeString,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: Sizes.width_8),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_6, vertical: Sizes.paddingAll_2),
              decoration: BoxDecoration(
                color: (isReceived ? Colors.green : Colors.red).withAlpha(10),
                borderRadius: BorderRadius.circular(Sizes.radius_12),
              ),
              child: Text(
                directionString,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isReceived ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          dateString,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(70),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amountString,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isReceived ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build a table header cell
  Widget _buildTableHeader(String title, int flex, ThemeData theme,
      {Color? color}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  // Show payment details in a dialog
  void _showPaymentDetailsDialog(PaymentModel payment) {
    final theme = Theme.of(context);
    final isCheck = payment.type.isCheck;
    final isReceived = payment.paymentDirection == PaymentDirection.received;
    final typeString = isCheck ? 'check'.tr() : 'cash'.tr();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('paymentDetails'.tr()),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                _buildDetailRow('paymentNumberLabel'.tr(), '${payment.id}'),
                _buildDetailRow('paymentDateLabel'.tr(),
                    dateFormatter.format(payment.createdAt ?? DateTime.now())),
                _buildDetailRow('paymentTypeLabel'.tr(), typeString),
                if (payment.paymentMethodName != null)
                  _buildDetailRow(
                    'paymentMethod'.tr(),
                    payment.transactionReference != null
                        ? '${payment.paymentMethodName} (${'transactionReference'.tr()}: ${payment.transactionReference})'
                        : payment.paymentMethodName!,
                  ),
                _buildDetailRow(
                    'paymentDirectionLabel'.tr(),
                    isReceived
                        ? 'receive'.tr() // General key
                        : 'pay'.tr() // General key
                    ),
                _buildDetailRow(
                    'amountLabel'.tr(), numberFormatter.format(payment.amount)),
                if (payment.status != null)
                  _buildDetailRow(
                      'statusLabel'.tr(), _getStatusText(payment.status)),
                if (payment.notes != null && payment.notes!.isNotEmpty)
                  _buildDetailRow('notesLabelText'.tr(), payment.notes!),
                if (isCheck) ...[
                  SizedBox(height: Sizes.height_16),
                  Text('checkInfo'.tr(), style: theme.textTheme.titleMedium),
                  _buildDetailRow(
                    'checkNumber'.tr(),
                    payment.checkNumber ?? 'N/A',
                    isVertical: true,
                  ),
                  _buildDetailRow(
                    'checkSource'.tr(),
                    payment.issuerName ?? 'N/A',
                    isVertical: true,
                  ),
                  _buildDetailRow(
                    'dueDate'.tr(),
                    payment.dueDate != null
                        ? dateFormatter.format(payment.dueDate!)
                        : 'N/A',
                    isVertical: true,
                  ),
                  _buildDetailRow(
                    'bank'.tr(),
                    payment.bank ?? 'N/A',
                    isVertical: true,
                  ),
                ],
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: () {
                Navigator.of(context).pop(); // Close the details dialog
                _confirmDeletePayment(payment); // Show confirmation dialog
              },
              child: Text('delete'.tr()),
            ),
            TextButton(
              child: Text('close'.tr()), // General key
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Updated confirmation dialog
  void _confirmDeletePayment(PaymentModel payment) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('confirmDelete'.tr()), // General key
          content: Text('confirmDeleteMessage'.tr()), // General key
          actions: <Widget>[
            TextButton(
              child: Text('cancel'.tr()), // General key
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
              onPressed: () {
                widget.deletePayment(payment);
                Navigator.of(context).pop();
              },
              child: Text('delete'.tr()),
            ),
          ],
        );
      },
    );
  }

  // Helper to get localized status text
  String _getStatusText(String? status) {
    if (status == null) return 'unknownStatus'.tr();

    switch (status.toLowerCase()) {
      case 'pending':
        return 'pendingStatus'.tr();
      case 'completed':
      case 'cleared':
        return 'completedStatus'.tr();
      case 'failed':
        return 'failedStatus'.tr();
      default:
        return status;
    }
  }

  // Helper to build detail row
  Widget _buildDetailRow(String label, String value,
      {bool isVertical = false}) {
    return Flex(
      direction: isVertical ? Axis.vertical : Axis.horizontal,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }
}
