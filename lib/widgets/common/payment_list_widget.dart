import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'dart:math';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDesktop = ResponsiveUtils.isLargeScreen(context);

    return isDesktop
        ? _buildDesktopLayout(theme, colorScheme)
        : _buildMobileLayout(theme, colorScheme);
  }

  // Desktop optimized layout with a data table approach
  Widget _buildDesktopLayout(ThemeData theme, ColorScheme colorScheme) {
    return SizedBox(
      // Give it a defined height constraint
      height: widget.payments.isEmpty
          ? 100
          : widget.payments.length < 3
              ? 150
              : min(400, widget.payments.length * 70.0),
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          // Use min size to avoid expansion issues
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
                  _buildTableHeader('التاريخ', 2, theme),
                  _buildTableHeader('المبلغ', 2, theme),
                  _buildTableHeader('النوع', 2, theme),
                ],
              ),
            ),

            // Table content
            Expanded(
              child: widget.payments.isEmpty
                  ? Center(
                      child: Text('لا توجد مدفوعات',
                          style: theme.textTheme.bodyMedium))
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: widget.payments.length,
                      separatorBuilder: (context, index) => Divider(height: 1),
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
    );
  }

  // Mobile optimized layout with expansion panels
  Widget _buildMobileLayout(ThemeData theme, ColorScheme colorScheme) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: widget.payments.length,
      itemBuilder: (context, index) {
        final payment = widget.payments[index];
        return _buildMobilePaymentCard(payment, index, theme, colorScheme);
      },
    );
  }

  // Desktop payment row with inline actions
  Widget _buildDesktopPaymentRow(
      PaymentModel payment, ThemeData theme, ColorScheme colorScheme) {
    final dateString =
        dateFormatter.format(payment.createdAt ?? DateTime.now());
    final amountString = numberFormatter.format(payment.amount);
    final isCheck = payment.type.isCheck;
    final typeString = isCheck ? 'شيك' : 'نقداً';
    final directionString =
        payment.paymentDirection == PaymentDirection.received
            ? 'استلام'
            : 'دفع';
    final directionColor = payment.paymentDirection == PaymentDirection.received
        ? Colors.green
        : Colors.blue;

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
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Icon(isCheck ? Icons.receipt_long : Icons.payments,
                      color: isCheck ? Colors.purple : Colors.green,
                      size: Sizes.iconSize_20),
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
              child: Row(
                children: [
                  Text(
                    amountString,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: Sizes.width_8),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_6,
                        vertical: Sizes.paddingAll_2),
                    decoration: BoxDecoration(
                      color: directionColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                    ),
                    child: Text(
                      directionString,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: directionColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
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
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_20),
                ),
                child: Text(
                  typeString,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isCheck ? Colors.purple : Colors.green,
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
    final typeString = isCheck ? 'شيك' : 'نقداً';
    final statusColor = _getStatusColor(payment.status, colorScheme);
    final directionString =
        payment.paymentDirection == PaymentDirection.received
            ? 'استلام'
            : 'دفع';
    final directionColor = payment.paymentDirection == PaymentDirection.received
        ? Colors.green
        : Colors.blue;
    final isReceived = payment.paymentDirection == PaymentDirection.received;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        side: BorderSide(
          color: isCheck
              ? Colors.purple.withOpacity(0.2)
              : Colors.green.withOpacity(0.2),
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
          child: Text(
            isReceived ? '+' : '-',
            style: TextStyle(
              fontSize: Sizes.textSize_22,
              fontWeight: FontWeight.bold,
              color: isReceived ? Colors.green : Colors.red,
            ),
          ),
        ),
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typeString,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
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
                color: theme.colorScheme.primary,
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
          label: Text('عرض التفاصيل'),
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.primary,
            side: BorderSide(color: colorScheme.primary.withOpacity(0.5)),
          ),
        ),
        SizedBox(width: Sizes.width_5),
        ElevatedButton.icon(
          onPressed: () => _confirmDeletePayment(payment),
          icon: Icon(Icons.delete, size: Sizes.iconSize_18),
          label: Text('حذف الدفعة'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  // Build a table header cell
  Widget _buildTableHeader(String title, int flex, ThemeData theme) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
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
    final directionString =
        payment.paymentDirection == PaymentDirection.received
            ? 'استلام'
            : 'دفع';
    final directionColor = payment.paymentDirection == PaymentDirection.received
        ? Colors.green
        : Colors.blue;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isCheck ? Icons.receipt_long : Icons.payments,
                color: isCheck ? Colors.purple : Colors.green,
              ),
              SizedBox(width: Sizes.width_8),
              Text('تفاصيل الدفعة'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  title: Text('المبلغ'),
                  subtitle: Text(
                    amountString,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                      fontSize: Sizes.textSize_18,
                    ),
                  ),
                  leading: Icon(Icons.attach_money, color: Colors.green),
                ),
                Divider(),
                ListTile(
                  title: Text('نوع الدفعة'),
                  subtitle: Text(
                    isCheck ? 'شيك' : 'نقداً',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  leading: Icon(
                    isCheck ? Icons.receipt_long : Icons.payments,
                    color: isCheck ? Colors.purple : Colors.green,
                  ),
                ),
                ListTile(
                  title: Text('اتجاه الدفعة'),
                  subtitle: Text(
                    directionString,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: directionColor,
                    ),
                  ),
                  leading: Icon(
                    payment.paymentDirection == PaymentDirection.received
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: directionColor,
                  ),
                ),
                ListTile(
                  title: Text('تاريخ الدفعة'),
                  subtitle: Text(
                    dateString,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  leading:
                      Icon(Icons.calendar_today, color: colorScheme.primary),
                ),
                ListTile(
                  title: Text('حالة الدفعة'),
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
                      'معلومات الشيك',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (payment.checkNumber != null)
                    ListTile(
                      title: Text('رقم الشيك'),
                      subtitle: Text(payment.checkNumber!),
                      leading: Icon(Icons.numbers, color: colorScheme.primary),
                    ),
                  if (payment.issuerName != null)
                    ListTile(
                      title: Text('المصدر'),
                      subtitle: Text(payment.issuerName!),
                      leading: Icon(Icons.business, color: colorScheme.primary),
                    ),
                  if (payment.dueDate != null)
                    ListTile(
                      title: Text('تاريخ الاستحقاق'),
                      subtitle: Text(dateFormatter.format(payment.dueDate!)),
                      leading: Icon(Icons.event, color: colorScheme.primary),
                    ),
                  if (payment.bank != null)
                    ListTile(
                      title: Text('البنك'),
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
              onPressed: () => _confirmDeletePayment(payment),
              icon: Icon(Icons.delete, color: Colors.red),
              label: Text('حذف الدفعة', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إغلاق'),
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
              Text('تأكيد الحذف'),
            ],
          ),
          content: Text(
            'هل أنت متأكد أنك تريد حذف هذه الدفعة؟ سيؤثر هذا على الرصيد المتبقي.',
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                widget.deletePayment(payment);
              },
              icon: Icon(Icons.delete, size: Sizes.iconSize_18),
              label: Text('حذف'),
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
      case 'معلق':
        return Colors.orange;
      case 'completed':
      case 'cleared':
      case 'مكتمل':
        return Colors.green;
      case 'failed':
      case 'فشل':
        return Colors.red;
      default:
        return colorScheme.primary;
    }
  }

  // Helper to get localized status text
  String _getStatusText(String? status) {
    if (status == null) return 'غير معروف';

    switch (status.toLowerCase()) {
      case 'pending':
        return 'معلق';
      case 'completed':
      case 'cleared':
        return 'مكتمل';
      case 'failed':
        return 'فشل';
      default:
        return status;
    }
  }
}
