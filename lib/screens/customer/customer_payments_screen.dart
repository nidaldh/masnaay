import 'package:flutter/material.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:intl/intl.dart';

class CustomerPaymentsScreen extends StatefulWidget {
  final int customerId;

  const CustomerPaymentsScreen({super.key, required this.customerId});

  @override
  _CustomerPaymentsScreenState createState() => _CustomerPaymentsScreenState();
}

class _CustomerPaymentsScreenState extends State<CustomerPaymentsScreen> {
  bool isLoading = true;
  List<CustomerPayment> payments = [];

  // We will track expansion states here
  // For each payment, we store if it's currently expanded
  late List<bool> _expanded;

  @override
  void initState() {
    super.initState();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    setState(() => isLoading = true);
    try {
      final response = await ApiService()
          .getRequest('/api/v1/customer/${widget.customerId}/payments');
      if (response.statusCode == 200) {
        final rawList = response.data['payments'] as List;
        final loadedPayments =
            rawList.map((json) => CustomerPayment.fromJson(json)).toList();
        setState(() {
          payments = loadedPayments;
          // Initialize all expansions to false
          _expanded = List<bool>.filled(payments.length, false);
        });
      } else {
        // Handle error (e.g., show a Snackbar)
      }
    } catch (e, s) {
      // Log or handle error
      debugPrint('$e\n$s');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'دفعات الزبون',
      body: Container(
        // Subtle background gradient
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.primaryColor.withOpacity(0.04),
              theme.colorScheme.secondary.withOpacity(0.03),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: fetchPayments,
                child: payments.isEmpty
                    ? _buildEmptyState(theme)
                    : SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.all(Sizes.paddingAll_16),
                          child: _buildPaymentsList(theme),
                        ),
                      ),
              ),
      ),
    );
  }

  /// If no payments exist, show a friendly empty state message.
  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          'لا توجد دفعات لهذا الزبون حالياً',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.primaryColorDark,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildPaymentsList(ThemeData theme) {

    return ExpansionPanelList(
      animationDuration: const Duration(milliseconds: 300),
      expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 4),
      children: payments.asMap().entries.map((entry) {
        final index = entry.key;
        final payment = entry.value;

        final dateString = dateFormatter.format(payment.createdAt);
        final amountString = '₪${payment.amount.toStringAsFixed(1)}';
        final isCheck = payment.type == PaymentType.receivableCheck;
        final typeString = isCheck ? 'شيك' : 'نقداً';

        return ExpansionPanel(
          // The row that is always visible (header)
          headerBuilder: (context, isOpen) {
            return Container(
              padding: const EdgeInsets.all(12),
              // Mimicking a 3-column table row using Row + Expanded widgets
              child: Row(
                children: [
                  // Date Column
                  Expanded(
                    flex: 2,
                    child: Text(
                      dateString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Amount Column
                  Expanded(
                    flex: 2,
                    child: Text(
                      amountString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Type Column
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
          // The content that shows when expanded
          // body: isCheck ? _buildCheckInfo(payment) : const SizedBox.shrink(),
          body:
              isCheck ? _buildCheckInfo(payment) : _buildDeleteButton(payment),
          isExpanded: _expanded[index],
          canTapOnHeader: isCheck, // Only allow expansion if it's a check
        );
      }).toList(),
      dividerColor: Colors.grey[300],
      expandIconColor: theme.primaryColorDark,
      expansionCallback: (panelIndex, isOpen) {
        // if (payments[panelIndex].type == PaymentType.receivableCheck) {
          setState(() {
            _expanded[panelIndex] = isOpen;
          });
        // }
      },
    );
  }

  Widget _buildCheckInfo(CustomerPayment payment) {
    String dueDateStr = payment.dueDate == null
        ? 'N/A'
        : dateFormatter.format(payment.dueDate!);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('رقم الشيك', payment.checkNumber ?? 'N/A'),
          _buildDetailRow('المصدر', payment.issuerName ?? 'N/A'),
          _buildDetailRow('تاريخ الاستحقاق', dueDateStr),
          _buildDetailRow('البنك', payment.bank ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(CustomerPayment payment) {
    return ElevatedButton.icon(
      onPressed: () => _deletePayment(payment),
      icon: const Icon(Icons.delete),
      label: const Text('حذف الدفعة'),
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.red,
      ),
    );
  }

  _deletePayment(CustomerPayment payment) async {
    try {
      final response = await ApiService().deleteRequest(
          '/api/v1/customer/${payment.id}/payment/${payment.id}');
      if (response.statusCode == 200) {
        fetchPayments();
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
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
