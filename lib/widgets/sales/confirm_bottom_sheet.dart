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
  bool isLoading = false;
  late final SalesProvider salesProvider;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    salesProvider = Provider.of<SalesProvider>(context, listen: false);
    salesProvider.cashAmountController.text =
        salesProvider.requiredAmount.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final compactLayout = screenHeight < 700;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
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
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16,
              vertical:
                  compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sheet handle indicator
                Center(
                  child: Container(
                    width: Sizes.width_40,
                    height: Sizes.size_5,
                    margin: EdgeInsets.only(
                        bottom:
                            compactLayout ? Sizes.height_8 : Sizes.height_10),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(30),
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                ),

                // Header with title and order summary icon
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'تأكيد البيع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: compactLayout
                              ? Sizes.textSize_18
                              : Sizes.textSize_20,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.receipt_outlined,
                          color: theme.primaryColor, size: Sizes.iconSize_20),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                      onPressed: () {
                        // Show compact order summary dialog
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('ملخص الطلب'),
                            content: Text(
                                'مجموع المبلغ: ${numberFormatter.format(salesProvider.netTotalPrice)}'),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingAll_16,
                                vertical: Sizes.paddingAll_8),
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
                Divider(
                    height: compactLayout ? Sizes.height_16 : Sizes.height_20),

                // Error messages display
                if (salesProvider.errorMessages != null)
                  Container(
                    margin: EdgeInsets.only(bottom: Sizes.height_10),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(10),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.red.withAlpha(50)),
                    ),
                    padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingAll_12,
                        vertical: Sizes.paddingAll_8),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: Colors.red, size: Sizes.iconSize_20),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            salesProvider.errorMessages!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: Sizes.textSize_12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Price information cards - now more compact and side by side for medium/large screens
                if (salesProvider.requiredAmount > 0)
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(bottom: Sizes.height_10),
                          padding: EdgeInsets.all(compactLayout
                              ? Sizes.paddingAll_8
                              : Sizes.paddingAll_12),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withAlpha(10),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.shopping_cart,
                                  color: theme.primaryColor,
                                  size: Sizes.iconSize_20),
                              SizedBox(width: Sizes.width_8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'المبلغ المطلوب',
                                    style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_12
                                          : Sizes.textSize_14,
                                    ),
                                  ),
                                  Text(
                                    numberFormatter
                                        .format(salesProvider.requiredAmount),
                                    style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_14
                                          : Sizes.textSize_16,
                                      fontWeight: FontWeight.bold,
                                      color: theme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: Sizes.width_8),
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(bottom: Sizes.height_10),
                          padding: EdgeInsets.all(compactLayout
                              ? Sizes.paddingAll_8
                              : Sizes.paddingAll_12),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withAlpha(10),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.payments_outlined,
                                  color: theme.primaryColor,
                                  size: Sizes.iconSize_20),
                              SizedBox(width: Sizes.width_8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'المبلغ المدفوع',
                                    style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_12
                                          : Sizes.textSize_14,
                                    ),
                                  ),
                                  Text(
                                    numberFormatter
                                        .format(salesProvider.getPaidAmount),
                                    style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_14
                                          : Sizes.textSize_16,
                                      fontWeight: FontWeight.bold,
                                      color: theme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                // Customer information (collapsible for compact layout)
                if (UserManager.store?.enableCustomers ?? false)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    title: Text(
                      'بيانات الزبون',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    initiallyExpanded: !compactLayout,
                    children: [
                      CustomerAutocomplete(
                        onContactSelected: (contact) {
                          // Force refresh when contact is selected/changed
                          setState(() {});
                        },
                      ),
                      SizedBox(height: Sizes.height_8),

                      // Credit usage notification - shows when a contact with credit is selected
                      if (salesProvider.selectedContact != null &&
                          salesProvider.usedContactCredit > 0)
                        Container(
                          margin: EdgeInsets.only(
                              top: Sizes.height_5, bottom: Sizes.height_8),
                          padding: EdgeInsets.all(Sizes.paddingAll_10),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                            border: Border.all(
                                color: Colors.green.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                color: Colors.green,
                                size: Sizes.iconSize_20,
                              ),
                              SizedBox(width: Sizes.width_8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'استخدام رصيد العميل',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade800,
                                        fontSize: Sizes.textSize_14,
                                      ),
                                    ),
                                    Text(
                                      'تم استخدام ${numberFormatter.format(salesProvider.usedContactCredit)} من رصيد العميل في هذه الفاتورة',
                                      style: TextStyle(
                                        fontSize: Sizes.textSize_12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),

                // Payment options
                if (salesProvider.requiredAmount > 0) ...[
                  SizedBox(
                      height: compactLayout ? Sizes.height_5 : Sizes.height_8),
                  Text(
                    'خيارات الدفع',
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Sizes.height_5),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withAlpha(30)),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    child: Column(
                      children: [
                        // Full payment option
                        InkWell(
                          onTap: () {
                            setState(() {
                              isFullyPaid = true;
                              salesProvider.cashAmountController.text =
                                  salesProvider.requiredAmount.toString();
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_12,
                              vertical: compactLayout
                                  ? Sizes.paddingAll_8
                                  : Sizes.paddingAll_12,
                            ),
                            decoration: BoxDecoration(
                              color: isFullyPaid
                                  ? theme.primaryColor.withAlpha(10)
                                  : null,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(Sizes.radius_8),
                                topRight: Radius.circular(Sizes.radius_8),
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
                                      salesProvider.cashAmountController.text =
                                          salesProvider.requiredAmount
                                              .toString();
                                    });
                                  },
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  activeColor: theme.primaryColor,
                                ),
                                Text(
                                  'الطلب مدفوع بالكامل',
                                  style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_14
                                          : Sizes.textSize_14),
                                ),
                                Spacer(),
                                Icon(
                                  Icons.check_circle,
                                  color: isFullyPaid
                                      ? theme.primaryColor
                                      : Colors.transparent,
                                  size: Sizes.iconSize_20,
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
                              salesProvider.cashAmountController.text = '0';
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_12,
                              vertical: compactLayout
                                  ? Sizes.paddingAll_8
                                  : Sizes.paddingAll_12,
                            ),
                            decoration: BoxDecoration(
                              color: !isFullyPaid
                                  ? theme.primaryColor.withAlpha(10)
                                  : null,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(Sizes.radius_8),
                                bottomRight: Radius.circular(Sizes.radius_8),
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
                                      salesProvider.cashAmountController.text =
                                          '0';
                                    });
                                  },
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  activeColor: theme.primaryColor,
                                ),
                                Text(
                                  'دفع جزئي',
                                  style: TextStyle(
                                      fontSize: compactLayout
                                          ? Sizes.textSize_14
                                          : Sizes.textSize_14),
                                ),
                                Spacer(),
                                Icon(
                                  Icons.check_circle,
                                  color: !isFullyPaid
                                      ? theme.primaryColor
                                      : Colors.transparent,
                                  size: Sizes.iconSize_20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Partial payment input fields
                AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  height: !isFullyPaid ? null : 0,
                  child: !isFullyPaid
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: Sizes.height_10),
                            CustomizedInputField(
                              controller: salesProvider.cashAmountController,
                              labelText: 'المبلغ المدفوع',
                              keyboardType: TextInputType.number,
                              errorText: salesProvider.errorMessages,
                              // contentPadding: EdgeInsets.symmetric(
                              //   horizontal: Sizes.paddingAll_12,
                              //   vertical: compactLayout ? Sizes.paddingAll_12 : Sizes.paddingAll_16,
                              // ),
                              onChanged: (_) {
                                setState(() {});
                              },
                            ),
                            SizedBox(height: Sizes.height_8),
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
                                    size: Sizes.iconSize_20,
                                  ),
                                  SizedBox(width: Sizes.width_5),
                                  Text(
                                    'المبلغ المتبقي: ${numberFormatter.format(salesProvider.remainingAmount)}',
                                    style: TextStyle(
                                      color: salesProvider.remainingAmount < 0
                                          ? Colors.red
                                          : Colors.green,
                                      fontSize: compactLayout
                                          ? Sizes.textSize_12
                                          : Sizes.textSize_14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Customer warning for partial payment
                            if (salesProvider.selectedContact == null)
                              Padding(
                                padding:
                                    EdgeInsets.only(top: Sizes.paddingAll_8),
                                child: Row(
                                  children: [
                                    Icon(Icons.warning_amber_rounded,
                                        color: Colors.orange,
                                        size: Sizes.iconSize_20),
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

                SizedBox(height: Sizes.height_10),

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
                              vertical: compactLayout
                                  ? Sizes.paddingAll_8
                                  : Sizes.paddingAll_12),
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
                    SizedBox(width: Sizes.width_8),

                    // Confirm button
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: (!isFullyPaid &&
                                    salesProvider.selectedContact == null) ||
                                isLoading
                            ? null
                            : () async {
                                setState(() {
                                  isLoading = true;
                                });

                                final success = await salesProvider.addPayment(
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
                              vertical: compactLayout
                                  ? Sizes.paddingAll_8
                                  : Sizes.paddingAll_12),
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

                // Additional options (collapsible for better space usage)
                if ((UserManager.store?.enableChecks ?? false) &&
                    salesProvider.requiredAmount > 0) ...[
                  SizedBox(height: Sizes.height_8),
                  ExpansionTile(
                    title: Text('خيارات دفع إضافية',
                        style: TextStyle(fontSize: Sizes.textSize_14)),
                    tilePadding:
                        EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
                    childrenPadding: EdgeInsets.zero,
                    initiallyExpanded: false,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          router.push('/multi-payment');
                        },
                        icon: Icon(Icons.account_balance_wallet,
                            size: Sizes.iconSize_20),
                        label: Text('الدفع بشيكات'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              vertical: compactLayout
                                  ? Sizes.paddingAll_8
                                  : Sizes.paddingAll_12),
                          minimumSize: Size(double.infinity, 0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                        ),
                      ),
                      SizedBox(height: Sizes.height_8),
                    ],
                  ),
                ],

                SizedBox(
                    height: compactLayout ? Sizes.height_8 : Sizes.height_16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
