import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

class CustomerPaymentsScreen extends StatefulWidget {
  final dynamic customerId;

  const CustomerPaymentsScreen({super.key, required this.customerId});

  @override
  _CustomerPaymentsScreenState createState() => _CustomerPaymentsScreenState();
}

class _CustomerPaymentsScreenState extends State<CustomerPaymentsScreen> {
  bool isLoading = true;
  List<PaymentModel> payments = [];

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
            rawList.map((json) => PaymentModel.fromJson(json)).toList();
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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.primaryColor.withValues(alpha: 0.05),
              theme.colorScheme.secondary.withValues(alpha: 0.03),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : payments.isEmpty
                ? Center(
                    child: Text(
                      'لا توجد مدفوعات حاليًا',
                      style: TextStyle(fontSize: Sizes.textSize_16),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: fetchPayments,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        child: PaymentsListWidget(
                          payments: payments,
                          deletePayment: _deletePayment,
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }

  _deletePayment(PaymentModel payment) async {
    try {
      final response = await ApiService().deleteRequest(
          '/api/v1/customer/${widget.customerId}/payment/${payment.id}');
      if (response.statusCode == 200) {
        fetchPayments();
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    }
  }
}
