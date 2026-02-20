import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpansionPanelList(
      animationDuration: const Duration(milliseconds: 300),
      expandedHeaderPadding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      children: widget.payments.asMap().entries.map((entry) {
        final index = entry.key;
        final payment = entry.value;

        final dateString =
            dateFormatter.format(payment.createdAt ?? DateTime.now());
        final amountString = numberFormatter.format(payment.amount);
        final isCheck = payment.type == 'receivable_check' ||
            payment.type == 'check_payable';
        final typeString = isCheck ? 'شيك' : 'نقداً';

        return ExpansionPanel(
          headerBuilder: (context, isOpen) {
            return Container(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      dateString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      amountString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      typeString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isCheck ? Colors.purple : theme.primaryColorDark,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          body:
              isCheck ? _buildCheckInfo(payment) : _buildDeleteButton(payment),
          isExpanded: _expanded[index],
          // canTapOnHeader: isCheck,
        );
      }).toList(),
      dividerColor: Colors.grey[300],
      expandIconColor: theme.primaryColorDark,
      expansionCallback: (panelIndex, isOpen) {
        setState(() {
          _expanded[panelIndex] = isOpen;
        });
      },
    );
  }

  Widget _buildCheckInfo(PaymentModel payment) {
    String? dueDateStr =
        payment.dueDate == null ? null : dateFormatter.format(payment.dueDate!);

    return Container(
      padding: EdgeInsets.fromLTRB(
        Sizes.paddingAll_16,
        0,
        Sizes.paddingAll_16,
        Sizes.paddingAll_16,
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('رقم الشيك', payment.checkNumber),
          _buildDetailRow('المصدر', payment.issuerName),
          _buildDetailRow('تاريخ الاستحقاق', dueDateStr),
          _buildDetailRow('البنك', payment.bank),
          _buildDeleteButton(payment),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(PaymentModel payment) {
    return ElevatedButton.icon(
      onPressed: () => _confirmDeletePayment(payment),
      icon: const Icon(Icons.delete, color: Colors.white),
      label: const Text('حذف الدفعة'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
      ),
    );
  }

  void _confirmDeletePayment(PaymentModel payment) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: const Text(
              'هل أنت متأكد أنك تريد حذف هذه الدفعة؟ سيؤثر هذا على الرصيد المتبقي.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.deletePayment(payment);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
