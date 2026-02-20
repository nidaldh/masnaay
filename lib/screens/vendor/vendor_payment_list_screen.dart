import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';

class VendorPaymentListScreen extends StatefulWidget {
  final dynamic vendorId;

  const VendorPaymentListScreen({
    super.key,
    required this.vendorId,
  });

  @override
  _VendorPaymentListScreenState createState() =>
      _VendorPaymentListScreenState();
}

class _VendorPaymentListScreenState extends State<VendorPaymentListScreen> {
  List<PaymentModel> payments = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    setState(() => isLoading = true);

    try {
      final response = await ApiService()
          .getRequest('/api/v1/vendor/${widget.vendorId}/payment');
      final List<dynamic> data = response.data['payments'];
      setState(() {
        payments = data.map((json) => PaymentModel.fromJson(json)).toList();
      });
    } catch (e, s) {
      debugPrint('$e\n$s');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'المدفوعات',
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
                          deletePayment: deletePayment,
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }

  deletePayment(PaymentModel payment) async {
    try {
      final response = await ApiService().deleteRequest(
        '/api/v1/vendor/${widget.vendorId}/payment/${payment.id}',
        data: {'type': payment.type},
      );
      if (response.statusCode == 200) {
        fetchPayments();
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    }
  }
}
