import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';

class PaymentsListWidget extends StatefulWidget {
  final List<PaymentModel> payments;
  final Function deletePayment;

  const PaymentsListWidget({
    super.key,
    required this.payments,
    required this.deletePayment,
  });

  @override
  _PaymentsListWidgetState createState() => _PaymentsListWidgetState();
}

class _PaymentsListWidgetState extends State<PaymentsListWidget> {
  late List<bool> _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = List<bool>.filled(widget.payments.length, false);
  }

  // Calculate total credits (received payments)
  double _calculateTotalCredits() {
    return widget.payments
        .where(
            (payment) => payment.paymentDirection == PaymentDirection.received)
        .fold(0.0, (sum, payment) => sum + (payment.amount ?? 0));
  }

  // Calculate total debits (paid payments)
  double _calculateTotalDebits() {
    return widget.payments
        .where((payment) => payment.paymentDirection == PaymentDirection.pay)
        .fold(0.0, (sum, payment) => sum + (payment.amount ?? 0));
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

  // Build payment summary card showing totals
  Widget _buildPaymentSummaryCard(ThemeData theme, ColorScheme colorScheme) {
    final totalCredits = _calculateTotalCredits();
    final totalDebits = _calculateTotalDebits();
    final netBalance = _calculateNetBalance();
    final balanceColor = netBalance >= 0 ? Colors.green : Colors.red;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_12),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.summarize, color: colorScheme.primary),
                SizedBox(width: Sizes.width_8),
                Text(
                  'payment_summary'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  theme,
                  title: 'total_credits'.tr(),
                  amount: totalCredits,
                  icon: Icons.arrow_downward,
                  color: Colors.green,
                ),
                Container(
                  height: Sizes.height_40,
                  width: 1,
                  color: Colors.grey.withOpacity(0.3),
                ),
                _buildSummaryItem(
                  theme,
                  title: 'total_debits'.tr(),
                  amount: totalDebits,
                  icon: Icons.arrow_upward,
                  color: Colors.red,
                ),
                Container(
                  height: Sizes.height_40,
                  width: 1,
                  color: Colors.grey.withOpacity(0.3),
                ),
                _buildSummaryItem(
                  theme,
                  title: 'net_balance'.tr(),
                  amount: netBalance,
                  icon: Icons.account_balance,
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
        // Summary card at the top
        _buildPaymentSummaryCard(theme, colorScheme),

        // Payment table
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
                    _buildTableHeader('payment_date'.tr(), 2, theme),
                    _buildTableHeader('receive'.tr(), 2, theme,
                        color: Colors.green),
                    _buildTableHeader('pay'.tr(), 2, theme, color: Colors.red),
                    _buildTableHeader('payment_type'.tr(), 2, theme),
                  ],
                ),
              ),

              // Table content
              Expanded(
                child: widget.payments.isEmpty
                    ? Center(
                        child: Text('no_payments'.tr(),
                            style: theme.textTheme.bodyMedium))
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
    return Column(
      children: [
        // Summary card at the top
        _buildPaymentSummaryCard(theme, colorScheme),

        // Payment list
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: widget.payments.length,
          itemBuilder: (context, index) {
            final payment = widget.payments[index];
            return _buildMobilePaymentCard(payment, index, theme, colorScheme);
          },
        ),
      ],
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
                      ? Colors.purple.withOpacity(0.1)
                      : Colors.blue.withOpacity(0.1),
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
              ? Colors.green.withOpacity(0.2)
              : Colors.red.withOpacity(0.2),
          width: Sizes.size_1,
        ),
      ),
      child: ExpansionTile(
        onExpansionChanged: (isExpanded) {
          setState(() {
            _expanded[index] = isExpanded;
          });
        },
        initiallyExpanded: _expanded[index],
        tilePadding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_16, vertical: Sizes.paddingAll_8),
        childrenPadding: EdgeInsets.fromLTRB(
            Sizes.horizontal_16, 0, Sizes.horizontal_16, Sizes.paddingAll_16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Container(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: (isReceived ? Colors.green : Colors.red).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isReceived ? Icons.arrow_downward : Icons.arrow_upward,
            size: Sizes.iconSize_20,
            color: isReceived ? Colors.green : Colors.red,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                      horizontal: Sizes.paddingAll_6,
                      vertical: Sizes.paddingAll_2),
                  decoration: BoxDecoration(
                    color: (isReceived ? Colors.green : Colors.red)
                        .withOpacity(0.1),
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
            SizedBox(height: Sizes.height_4),
            Text(
              dateString,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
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
        children: [
          _buildEnhancedActionButtons(payment, theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildEnhancedActionButtons(
      PaymentModel payment, ThemeData theme, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: () => _showPaymentDetailsDialog(payment),
          icon: Icon(Icons.visibility, size: Sizes.iconSize_18),
          label: Text('view_details'.tr()),
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.primary,
            side: BorderSide(color: colorScheme.primary.withOpacity(0.5)),
          ),
        ),
        SizedBox(width: Sizes.width_5),
        ElevatedButton.icon(
          onPressed: () {
            _confirmDeletePayment(payment);
          },
          icon: Icon(Icons.delete, size: Sizes.iconSize_18),
          label: Text('delete_payment'.tr()),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      ],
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
    final colorScheme = theme.colorScheme;
    final isCheck = payment.type.isCheck;
    final dateString =
        dateFormatter.format(payment.createdAt ?? DateTime.now());
    final amountString = numberFormatter.format(payment.amount);
    final isReceived = payment.paymentDirection == PaymentDirection.received;
    final directionColor = isReceived ? Colors.green : Colors.red;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isCheck ? Icons.receipt_long : Icons.payments,
                color: isCheck ? Colors.purple : Colors.blue,
              ),
              SizedBox(width: Sizes.width_8),
              Text('payment_details'.tr()),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  title: Text(isReceived ? 'receive'.tr() : 'pay'.tr()),
                  subtitle: Text(
                    amountString,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: directionColor,
                      fontSize: Sizes.textSize_18,
                    ),
                  ),
                  leading: Icon(
                      isReceived ? Icons.arrow_downward : Icons.arrow_upward,
                      color: directionColor),
                ),
                Divider(),
                ListTile(
                  title: Text('payment_type'.tr()),
                  subtitle: Text(
                    isCheck ? 'check'.tr() : 'cash'.tr(),
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  leading: Icon(
                    isCheck ? Icons.receipt_long : Icons.payments,
                    color: isCheck ? Colors.purple : Colors.blue,
                  ),
                ),
                ListTile(
                  title: Text('payment_date'.tr()),
                  subtitle: Text(
                    dateString,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  leading:
                      Icon(Icons.calendar_today, color: colorScheme.primary),
                ),
                ListTile(
                  title: Text('payment_status'.tr()),
                  subtitle: Text(
                    _getStatusText(payment.status),
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _getStatusColor(payment.status, colorScheme),
                    ),
                  ),
                  leading: Icon(Icons.info_outline,
                      color: _getStatusColor(payment.status, colorScheme)),
                ),
                if (isCheck) ...[
                  Divider(),
                  Padding(
                    padding: EdgeInsets.only(
                        top: Sizes.paddingTop_8,
                        bottom: Sizes.paddingBottom_8,
                        left: Sizes.paddingLeft_16),
                    child: Text(
                      'check_info'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (payment.checkNumber != null)
                    ListTile(
                      title: Text('check_number'.tr()),
                      subtitle: Text(payment.checkNumber!),
                      leading: Icon(Icons.numbers, color: colorScheme.primary),
                    ),
                  if (payment.issuerName != null)
                    ListTile(
                      title: Text('check_source'.tr()),
                      subtitle: Text(payment.issuerName!),
                      leading: Icon(Icons.business, color: colorScheme.primary),
                    ),
                  if (payment.dueDate != null)
                    ListTile(
                      title: Text('due_date'.tr()),
                      subtitle: Text(dateFormatter.format(payment.dueDate!)),
                      leading: Icon(Icons.event, color: colorScheme.primary),
                    ),
                  if (payment.bank != null)
                    ListTile(
                      title: Text('bank'.tr()),
                      subtitle: Text(payment.bank!),
                      leading: Icon(Icons.account_balance,
                          color: colorScheme.primary),
                    ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                context.pop();
                _confirmDeletePayment(payment);
              },
              icon: Icon(Icons.delete, color: Colors.red),
              label: Text('delete_payment'.tr(),
                  style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('close'.tr()),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_16),
          ),
        );
      },
    );
  }

  // Updated confirmation dialog
  void _confirmDeletePayment(PaymentModel payment) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange),
              SizedBox(width: Sizes.width_8),
              Text('confirm_delete'.tr()),
            ],
          ),
          content: Text(
            'confirm_delete_message'.tr(),
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton.icon(
              onPressed: () {
                context.pop();
                widget.deletePayment(payment);
              },
              icon: Icon(Icons.delete, size: Sizes.iconSize_18),
              label: Text('delete_payment'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_16),
          ),
        );
      },
    );
  }

  // Helper to get status color based on payment status
  Color _getStatusColor(String? status, ColorScheme colorScheme) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'completed':
      case 'cleared':
        return Colors.green;
      case 'failed':
        return Colors.red;
      default:
        return colorScheme.primary;
    }
  }

  // Helper to get localized status text
  String _getStatusText(String? status) {
    if (status == null) return 'unknown_status'.tr();

    switch (status.toLowerCase()) {
      case 'pending':
        return 'pending_status'.tr();
      case 'completed':
      case 'cleared':
        return 'completed_status'.tr();
      case 'failed':
        return 'failed_status'.tr();
      default:
        return status;
    }
  }
}
