import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/payment_list_widget.dart';
import 'package:provider/provider.dart';

class CustomerPaymentsSection extends StatelessWidget {
  final ContactModel contact;
  final Function deletePayment;


  const CustomerPaymentsSection({
    super.key,
    required this.contact,
    required this.deletePayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final contactProvider = Provider.of<ContactProvider>(context);
    final payments = contactProvider.payments;
    final isLoading = contactProvider.isLoadingPayments;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments, color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'المدفوعات',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${payments.length}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // Add payment button
                ElevatedButton.icon(
                  onPressed: () => router.push('/add-contact-payment', extra: {
                    'contact': contact,
                  }),
                  icon: Icon(Icons.add, size: 18),
                  label: Text('إضافة دفعة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : payments.isEmpty
                    ? _buildEmptyPaymentsState(context)
                    : _buildPaymentsContent(
                        context, payments, contactProvider), // Pass provider
          ),
        ],
      ),
    );
  }

  /// Builds an empty state for payments
  Widget _buildEmptyPaymentsState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.payments_outlined,
              color: Colors.green,
              size: 40,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'لا توجد مدفوعات مسجلة',
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: 8),
          Text(
            'أضف دفعة جديدة لتسجيل المدفوعات',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the payments list content
  Widget _buildPaymentsContent(BuildContext context,
      List<PaymentModel> payments, ContactProvider contactProvider) {
    // Accept provider

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: PaymentsListWidget(
        payments: payments,
        deletePayment: (payment) async {
          print('asdasdasdsadasd');
          deletePayment(payment);
        },
      ),
    );
  }
}
