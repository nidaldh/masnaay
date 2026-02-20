import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart';

class ConfirmBottomSheet extends StatefulWidget {
  final String title;
  final String confirmButtonText;
  final VoidCallback onConfirm;
  final num totalAmount;
  final BasePaymentProvider provider;
  final bool showContactSection;
  final ContactType? contactTypeToAdd;

  const ConfirmBottomSheet({
    super.key,
    this.title = 'تأكيد البيع',
    this.confirmButtonText = 'تأكيد الطلب',
    required this.onConfirm,
    required this.totalAmount,
    required this.provider,
    this.showContactSection = true,
    this.contactTypeToAdd,
  });

  @override
  _ConfirmBottomSheetState createState() => _ConfirmBottomSheetState();
}

class _ConfirmBottomSheetState extends State<ConfirmBottomSheet> {
  bool isFullyPaid = true;
  bool isLoading = false;

  bool get shouldShowPaymentOptions {
    // Hide payment options if contact credit equals or exceeds total amount
    return widget.provider.contactCredit < widget.totalAmount;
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
                      bottom: compactLayout ? Sizes.height_8 : Sizes.height_10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(30),
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                ),

                // Header with title and summary icon
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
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
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('ملخص الدفع'),
                            content: Text(
                                'المبلغ الإجمالي: ${numberFormatter.format(widget.totalAmount)}'),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_16,
                              vertical: Sizes.paddingAll_8,
                            ),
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
                if (widget.provider.errorMessages != null)
                  Container(
                    margin: EdgeInsets.only(bottom: Sizes.height_10),
                    decoration: BoxDecoration(
                      color: Colors.red.withAlpha(10),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.red.withAlpha(50)),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_12,
                      vertical: Sizes.paddingAll_8,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: Colors.red, size: Sizes.iconSize_20),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            widget.provider.errorMessages!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: Sizes.textSize_12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Price information cards
                if (widget.provider.unpaidAmount > 0)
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
                                        .format(widget.provider.unpaidAmount),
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
                                        .format(widget.provider.paymentTotal),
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

                // Customer information section (optional)
                if (widget.showContactSection &&
                    (UserManager.store?.enableCustomers ?? false))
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
                      ContactAutocomplete(
                        contactTypeToAdd:
                            widget.contactTypeToAdd ?? ContactType.customer,
                        selectedContact: widget.provider.selectedContact,
                        onContactSelected: (contact) {
                          if (widget.provider is SalesProvider) {
                            (widget.provider as SalesProvider)
                                .setSelectedContact(contact);
                          } else {
                            widget.provider.selectedContact = contact;
                          }
                          setState(() {});
                        },
                      ),

                      // Credit usage notification
                    ],
                  ),

                if (widget.provider.selectedContact != null &&
                    widget.provider.contactCredit > 0)
                  Container(
                    margin: EdgeInsets.only(
                      top: Sizes.height_5,
                      bottom: Sizes.height_8,
                    ),
                    padding: EdgeInsets.all(Sizes.paddingAll_10),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                      ),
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
                                'تم استخدام ${numberFormatter.format(widget.provider.contactCredit)} من رصيد العميل في هذه الفاتورة',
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

                // Payment options
                if (shouldShowPaymentOptions &&
                    widget.provider.unpaidAmount > 0) ...[
                  SizedBox(
                      height: compactLayout ? Sizes.height_8 : Sizes.height_16),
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
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    child: Column(
                      children: [
                        // Full payment option
                        InkWell(
                          onTap: () {
                            setState(() {
                              isFullyPaid = true;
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
                                    });
                                  },
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  activeColor: theme.primaryColor,
                                ),
                                Text(
                                  'دفع بالكامل',
                                  style: TextStyle(
                                    fontSize: compactLayout
                                        ? Sizes.textSize_14
                                        : Sizes.textSize_14,
                                  ),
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
                        Divider(height: Sizes.size_1, thickness: Sizes.size_1),

                        // Partial payment option
                        InkWell(
                          onTap: () {
                            setState(() {
                              isFullyPaid = false;
                              widget.provider.cashAmountController.text = '0';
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
                                      widget.provider.cashAmountController
                                          .text = '0';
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
                                        : Sizes.textSize_14,
                                  ),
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
                            SizedBox(height: Sizes.height_16),
                            CustomizedInputField(
                              controller: widget.provider.cashAmountController,
                              labelText: 'المبلغ المدفوع',
                              keyboardType: TextInputType.number,
                              errorText: widget.provider.errorMessages,
                              onChanged: (_) {
                                setState(() {});
                              },
                            ),
                            SizedBox(height: Sizes.height_8),
                            Container(
                              padding: EdgeInsets.all(Sizes.paddingAll_8),
                              decoration: BoxDecoration(
                                color: widget.provider.remainingAmount < 0
                                    ? Colors.red.withAlpha(11)
                                    : Colors.green.withAlpha(11),
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    widget.provider.remainingAmount < 0
                                        ? Icons.error_outline
                                        : Icons.check_circle_outline,
                                    color: widget.provider.remainingAmount < 0
                                        ? Colors.red
                                        : Colors.green,
                                    size: Sizes.iconSize_20,
                                  ),
                                  SizedBox(width: Sizes.width_5),
                                  Text(
                                    'المبلغ المتبقي: ${numberFormatter.format(widget.provider.remainingAmount)}',
                                    style: TextStyle(
                                      color: widget.provider.remainingAmount < 0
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
                          ],
                        )
                      : SizedBox(),
                ),

                // Contact warning for partial payment
                if (!isFullyPaid &&
                    widget.showContactSection &&
                    widget.provider.selectedContact == null)
                  Padding(
                    padding: EdgeInsets.only(top: Sizes.paddingAll_8),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange, size: Sizes.iconSize_20),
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

                SizedBox(height: Sizes.height_24),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: compactLayout
                                ? Sizes.paddingAll_8
                                : Sizes.paddingAll_12,
                          ),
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
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: isLoading ||
                                (!isFullyPaid &&
                                    widget.showContactSection &&
                                    widget.provider.selectedContact == null)
                            ? null
                            : () async {
                                setState(() {
                                  isLoading = true;
                                });

                                if (widget.provider is SalesProvider) {
                                  await (widget.provider as SalesProvider)
                                      .addPayment(
                                    paymentState: isFullyPaid
                                        ? PaymentState.fullyPaid
                                        : PaymentState.partiallyPaid,
                                    context: context,
                                  );
                                } else {
                                  widget.onConfirm();
                                }
                                setState(() {
                                  isLoading = false;
                                });
                                Navigator.pop(context);
                              },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: compactLayout
                                ? Sizes.paddingAll_8
                                : Sizes.paddingAll_12,
                          ),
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
                                widget.confirmButtonText,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
