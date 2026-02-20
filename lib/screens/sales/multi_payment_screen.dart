import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/bank_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/screens/abstract/base_payment_screen.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class MultiPaymentScreen extends StatefulWidget {
  const MultiPaymentScreen({super.key});

  @override
  _MultiPaymentScreenState createState() => _MultiPaymentScreenState();
}

class _MultiPaymentScreenState extends State<MultiPaymentScreen> {
  @override
  void initState() {
    super.initState();
  }

  Future<List<BankModel>> fetchBanks() async {
    try {
      final response = await ApiClient.get('/api/common/banks');
      final List<dynamic> data = response.data['banks'];
      return data.map((json) => BankModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final salesProvider = Provider.of<SalesProvider>(context);
    final theme = Theme.of(context);
    return BasePaymentScreen(
      paymentProvider: salesProvider,
      title: 'إضافة معلومات الدفع',
      onSubmit: () => _onSubmit(),
      discountWidget: _buildDiscountSection(theme, salesProvider),
      showCustomerAutocomplete: true,
      showPaymentDirectionToggle: false,
    );
  }

  Widget _buildDiscountSection(ThemeData theme, SalesProvider salesProvider) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          children: [
            Text(
              'خصم ',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            SizedBox(width: Sizes.paddingAll_8),
            Expanded(
              child: TextField(
                controller: salesProvider.discountAmountController,
                decoration: InputDecoration(
                  labelText: 'أدخل قيمة الخصم',
                  prefixIcon: const Icon(Icons.money),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (_) {
                  setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSubmit() async {
    final salesProvider = Provider.of<SalesProvider>(context, listen: false);
    if (salesProvider.selectedPaymentMethods.isEmpty) {
      errorSnackBar('الرجاء اختيار طريقة دفع واحدة على الأقل');
      return;
    }

    if (salesProvider.selectedContact == null) {
      errorSnackBar('الرجاء اختيار الزبون');
      return;
    }

    bool success = await salesProvider.addPayment();
    if (success) {
      router.pop();
      return;
    }
  }
}
