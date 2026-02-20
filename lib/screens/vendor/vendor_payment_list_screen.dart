import 'package:flutter/material.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/services/contact_api_service.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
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
      final response =
          await ApiClient.get('/api/v1/contacts/${widget.vendorId}/payments');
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

  Future<void> deletePayment(PaymentModel payment) async {
    try {
      await ContactApiService.deleteContactPayment(
        contactId: widget.vendorId,
        paymentId: payment.id,
        paymentType: payment.type,
      );
      fetchPayments();
    } catch (e) {
      if (e is FailedResponseModel) {
        errorSnackBar(context, e.message ?? "فشل الحذف");
      }
    }
  }
}
