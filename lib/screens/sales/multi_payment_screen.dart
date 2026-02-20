import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/bank_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/customer_autocomplete.dart';
import 'package:mahaly/widgets/sales/check_form.dart';
import 'package:mahaly/widgets/sales/payment_summary.dart';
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
      final response = await ApiService().getRequest('/api/common/banks');
      final List<dynamic> data = response.data['banks'];
      return data.map((json) => BankModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final salesProvider = Provider.of<SalesProvider>(context);

    return BaseScreen(
      title: 'إضافة معلومات الدفع',
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
        child: SingleChildScrollView(
          child: Column(
            spacing: Sizes.paddingAll_16,
            children: [
              if (salesProvider.errorMessages != null)
                Card(
                  color: Colors.red.withValues(alpha: 0.8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10)),
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: EdgeInsets.all(Sizes.paddingAll_16),
                    child: Text(
                      salesProvider.errorMessages!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              CustomerAutocomplete(),
              _buildPaymentMethodSelector(theme, salesProvider),
              if (salesProvider.selectedPaymentMethods
                  .contains(PaymentEnum.cash))
                _buildCashSection(theme, salesProvider),
              if (salesProvider.selectedPaymentMethods
                  .contains(PaymentEnum.checks))
                CheckForm(
                  paymentProvider: salesProvider,
                ),
              _buildDiscountSection(theme, salesProvider),
              PaymentSummary(),
              ElevatedButton.icon(
                onPressed: _onSubmit,
                icon: const Icon(Icons.check),
                label: const Text('انهاء'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, Sizes.height_50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  elevation: Sizes.elevation_3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector(
      ThemeData theme, SalesProvider salesProvider) {
    return Card(
      color: theme.cardColor.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'وسائل الدفع',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            SizedBox(height: Sizes.paddingAll_8),
            Wrap(
              spacing: Sizes.paddingAll_12,
              runSpacing: Sizes.paddingAll_8,
              children: [
                ChoiceChip(
                  avatar: Icon(Icons.money),
                  label: const Text('نقداً'),
                  labelStyle: TextStyle(
                    color: salesProvider.selectedPaymentMethods
                            .contains(PaymentEnum.cash)
                        ? Colors.white
                        : theme.primaryColorDark,
                  ),
                  selectedColor: theme.primaryColor,
                  backgroundColor: Colors.white,
                  selected: salesProvider.selectedPaymentMethods
                      .contains(PaymentEnum.cash),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        salesProvider.addPaymentMethod(PaymentEnum.cash);
                      } else {
                        salesProvider.removePaymentMethod(PaymentEnum.cash);
                      }
                    });
                  },
                ),
                ChoiceChip(
                  avatar: Icon(Icons.check),
                  label: const Text('شيكات'),
                  labelStyle: TextStyle(
                    color: salesProvider.selectedPaymentMethods
                            .contains(PaymentEnum.checks)
                        ? Colors.white
                        : theme.primaryColorDark,
                  ),
                  selectedColor: theme.primaryColor,
                  backgroundColor: Colors.white,
                  selected: salesProvider.selectedPaymentMethods
                      .contains(PaymentEnum.checks),
                  onSelected: (bool selected) {
                    setState(() {
                      if (selected) {
                        salesProvider.addPaymentMethod(PaymentEnum.checks);
                      } else {
                        salesProvider.removePaymentMethod(PaymentEnum.checks);
                      }
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashSection(ThemeData theme, SalesProvider salesProvider) {
    return Card(
      color: theme.cardColor.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          children: [
            Text(
              'المبلغ النقدي',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            SizedBox(width: Sizes.paddingAll_8),
            Expanded(
              child: TextField(
                controller: salesProvider.cashAmountController,
                decoration: InputDecoration(
                  labelText: 'أدخل المبلغ النقدي',
                  prefixIcon: const Icon(Icons.money),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountSection(ThemeData theme, SalesProvider salesProvider) {
    return Card(
      color: theme.cardColor.withValues(alpha: 0.8),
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

    if (salesProvider.selectedCustomer == null) {
      errorSnackBar('الرجاء اختيار الزبون');
      return;
    }

    bool success = await salesProvider.confirmSale();
    if (success) {
      router.pop();
      return;
    }
  }
}
