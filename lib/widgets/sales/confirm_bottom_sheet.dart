import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/common/customer_autocomplete.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';

class ConfirmBottomSheet extends StatefulWidget {
  const ConfirmBottomSheet({super.key});

  @override
  _ConfirmBottomSheetState createState() => _ConfirmBottomSheetState();
}

class _ConfirmBottomSheetState extends State<ConfirmBottomSheet> {
  bool isFullyPaid = true;
  final TextEditingController paidAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final salesProvider = Provider.of<SalesProvider>(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery
            .of(context)
            .viewInsets
            .bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Sizes.textSize_14,
                        ),)
                      ),
                    ),
                    Text(
                      'تأكيد البيع',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: Sizes.textSize_18,
                      ),
                    ),
                    SizedBox(height: Sizes.height_16),
                    CustomerAutocomplete(),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'الطلب مدفوع بالكامل',
                        style: TextStyle(fontSize: Sizes.textSize_14),
                      ),
                      value: isFullyPaid,
                      onChanged: (bool? value) {
                        setState(() {
                          isFullyPaid = value ?? false;
                          if (isFullyPaid) {
                            salesProvider.cashAmountController.clear();
                            setState(() {

                            });
                          }
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    if (!isFullyPaid) ...[
                CustomizedInputField(
                  controller: salesProvider.cashAmountController,
                  labelText: 'المبلغ المدفوع',
                  keyboardType: TextInputType.number,
                  errorText: salesProvider.errorMessages,
                  onChanged: (_) {
                    setState(() {});
                  },
                ),
                SizedBox(height: Sizes.height_10),
                Text(
                  'المبلغ المتبقي: ${numberFormatter.format(salesProvider.remainingAmount)}',
                  style: TextStyle(
                    color: salesProvider.remainingAmount < 0
                        ? Colors.red
                        : Colors.black,
                    fontSize: Sizes.textSize_14,
                  ),
                ),
                SizedBox(height: Sizes.height_10),
                if (salesProvider.selectedCustomer == null)
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingAll_8),
                    child: Text(
                      'يرجى اختيار زبون للطلب غير المدفوع بالكامل.',
                      style: TextStyle(
                          color: Colors.red, fontSize: Sizes.textSize_12),
                    ),
                  ),
              ],
              SizedBox(height: Sizes.height_16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => router.pop(false),
                    child: const Text(
                      'إلغاء',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                    (!isFullyPaid && salesProvider.selectedCustomer == null)
                        ? null
                        : () async {
                      final success = await salesProvider.confirmSale(
                        fullyPaid: isFullyPaid,
                      );
                      if (success) {
                        router.pop(true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_8),
                      ),
                    ),
                    child: const Text('تأكيد'),
                  ),
                ],
              ),
              SizedBox(
                  height: Sizes.height_16),
              ElevatedButton(
                onPressed: () {
                  router.push('/multi-payment');
                },
                child: const Text('الدفع يحتوي شيكات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
