import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/user_manager.dart';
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
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final salesProvider = Provider.of<SalesProvider>(context);
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(Sizes.radius_20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: Sizes.blurRadius_10,
              spreadRadius: Sizes.size_1,
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sheet handle indicator
                Center(
                  child: Container(
                    width: Sizes.width_40,
                    height: Sizes.size_5,
                    margin: EdgeInsets.only(bottom: Sizes.height_16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(30),
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تأكيد البيع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Sizes.textSize_20,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    // Order summary icon button
                    IconButton(
                      icon: Icon(Icons.receipt_outlined,
                          color: theme.primaryColor),
                      onPressed: () {
                        // Show order summary dialog
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('ملخص الطلب'),
                            content: Text(
                                'مجموع المبلغ: ${numberFormatter.format(salesProvider.netTotalPrice)}'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('إغلاق'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Divider(height: Sizes.height_25),

                if (salesProvider.errorMessages != null)
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.only(bottom: Sizes.height_16),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(10),
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                      border: Border.all(color: Colors.red.withAlpha(50)),
                    ),
                    padding: EdgeInsets.all(Sizes.paddingAll_12),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            salesProvider.errorMessages!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: Sizes.textSize_14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Total amount card
                Container(
                  margin: EdgeInsets.only(bottom: Sizes.height_16),
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withAlpha(10),
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shopping_cart, color: theme.primaryColor),
                      SizedBox(width: Sizes.width_10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المبلغ المجموع',
                            style: TextStyle(
                              fontSize: Sizes.textSize_14,
                            ),
                          ),
                          Text(
                            '${numberFormatter.format(salesProvider.netTotalPrice)}',
                            style: TextStyle(
                              fontSize: Sizes.textSize_18,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (UserManager.store?.enableCustomers ?? false) ...[
                  Text(
                    'بيانات الزبون',
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  CustomerAutocomplete(),
                  SizedBox(height: Sizes.height_16),
                ],
                Text(
                  'خيارات الدفع',
                  style: TextStyle(
                    fontSize: Sizes.textSize_16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withAlpha(30)),
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: Column(
                    children: [
                      // Payment toggle
                      InkWell(
                        onTap: () {
                          setState(() {
                            isFullyPaid = true;
                            salesProvider.cashAmountController.clear();
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(Sizes.paddingAll_12),
                          decoration: BoxDecoration(
                            color: isFullyPaid
                                ? theme.primaryColor.withAlpha(10)
                                : null,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(Sizes.radius_10),
                              topRight: Radius.circular(Sizes.radius_10),
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio(
                                value: true,
                                groupValue: isFullyPaid,
                                onChanged: (value) {
                                  setState(() {
                                    isFullyPaid = true;
                                    salesProvider.cashAmountController.clear();
                                  });
                                },
                                activeColor: theme.primaryColor,
                              ),
                              Text(
                                'الطلب مدفوع بالكامل',
                                style: TextStyle(fontSize: Sizes.textSize_14),
                              ),
                              Spacer(),
                              Icon(
                                Icons.check_circle,
                                color: isFullyPaid
                                    ? theme.primaryColor
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Divider(
                          height: Sizes.size_1,
                          thickness: Sizes.size_1,
                          indent: 0,
                          endIndent: 0),

                      // Partial payment option
                      InkWell(
                        onTap: () {
                          setState(() {
                            isFullyPaid = false;
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(Sizes.paddingAll_12),
                          decoration: BoxDecoration(
                            color: !isFullyPaid
                                ? theme.primaryColor.withAlpha(10)
                                : null,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(Sizes.radius_10),
                              bottomRight: Radius.circular(Sizes.radius_10),
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio(
                                value: false,
                                groupValue: isFullyPaid,
                                onChanged: (value) {
                                  setState(() {
                                    isFullyPaid = false;
                                  });
                                },
                                activeColor: theme.primaryColor,
                              ),
                              Text(
                                'دفع جزئي',
                                style: TextStyle(fontSize: Sizes.textSize_14),
                              ),
                              Spacer(),
                              Icon(
                                Icons.check_circle,
                                color: !isFullyPaid
                                    ? theme.primaryColor
                                    : Colors.transparent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Partial payment fields
                AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  height: !isFullyPaid ? null : 0,
                  child: !isFullyPaid
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: Sizes.height_16),
                            CustomizedInputField(
                              controller: salesProvider.cashAmountController,
                              labelText: 'المبلغ المدفوع',
                              keyboardType: TextInputType.number,
                              errorText: salesProvider.errorMessages,
                              // prefixIcon: Icon(Icons.payment),
                              onChanged: (_) {
                                setState(() {});
                              },
                            ),
                            SizedBox(height: Sizes.height_10),
                            Container(
                              padding: EdgeInsets.all(Sizes.paddingAll_8),
                              decoration: BoxDecoration(
                                color: salesProvider.remainingAmount < 0
                                    ? Colors.red.withAlpha(11)
                                    : Colors.green.withAlpha(11),
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    salesProvider.remainingAmount < 0
                                        ? Icons.error_outline
                                        : Icons.check_circle_outline,
                                    color: salesProvider.remainingAmount < 0
                                        ? Colors.red
                                        : Colors.green,
                                    size: Sizes.iconSize_10,
                                  ),
                                  SizedBox(width: Sizes.width_5),
                                  Text(
                                    'المبلغ المتبقي: ${numberFormatter.format(salesProvider.remainingAmount)}',
                                    style: TextStyle(
                                      color: salesProvider.remainingAmount < 0
                                          ? Colors.red
                                          : Colors.green,
                                      fontSize: Sizes.textSize_14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Customer warning for partial payment
                            if (salesProvider.selectedCustomer == null)
                              Padding(
                                padding:
                                    EdgeInsets.only(top: Sizes.paddingAll_8),
                                child: Row(
                                  children: [
                                    Icon(Icons.warning_amber_rounded,
                                        color: Colors.orange,
                                        size: Sizes.iconSize_10),
                                    SizedBox(width: Sizes.size_5),
                                    Expanded(
                                      child: Text(
                                        'يرجى اختيار زبون للطلب غير المدفوع بالكامل',
                                        style: TextStyle(
                                          color: Colors.orange,
                                          fontSize: Sizes.textSize_12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        )
                      : SizedBox(),
                ),

                SizedBox(height: Sizes.height_25),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cancel button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => router.pop(false),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              vertical: Sizes.paddingAll_12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          side: BorderSide(color: Colors.grey),
                        ),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ),
                    SizedBox(width: Sizes.width_12),

                    // Confirm button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: (!isFullyPaid &&
                                    salesProvider.selectedCustomer == null) ||
                                isLoading
                            ? null
                            : () async {
                                setState(() {
                                  isLoading = true;
                                });

                                final success = await salesProvider.confirmSale(
                                  fullyPaid: isFullyPaid,
                                );

                                setState(() {
                                  isLoading = false;
                                });

                                if (success) {
                                  router.pop(true);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              vertical: Sizes.paddingAll_12),
                          backgroundColor: theme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                        ),
                        child: isLoading
                            ? SizedBox(
                                width: Sizes.size_20,
                                height: Sizes.size_20,
                                child: CircularProgressIndicator(
                                  strokeWidth: Sizes.size_1,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Text(
                                'تأكيد الطلب',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
                // if (UserManager.store?.enableChecks ?? false)
                  ...[
                  SizedBox(height: Sizes.height_16),
                  OutlinedButton.icon(
                    onPressed: () {
                      router.push('/multi-payment');
                    },
                    icon: Icon(Icons.account_balance_wallet),
                    label: Text('الدفع بشيكات'),
                    style: OutlinedButton.styleFrom(
                      padding:
                          EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
                      minimumSize: Size(double.infinity, 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_8),
                      ),
                    ),
                  ),
                ],

                SizedBox(height: Sizes.height_20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
