import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/desktop/cart_card.dart';
import 'package:mahaly/widgets/sales/desktop/date_section_card.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_confirmation_card.dart';
import 'package:mahaly/widgets/sales/desktop/product_list_section.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopSaleLayout extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final MobileScannerController cameraController;
  final dynamic orderId;

  const DesktopSaleLayout({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
    this.orderId,
  });

  @override
  State<DesktopSaleLayout> createState() => _DesktopSaleLayoutState();
}

class _DesktopSaleLayoutState extends State<DesktopSaleLayout> {
  PaymentState paymentState = PaymentState.fullyPaid;
  late final SalesProvider salesProvider;

  @override
  void initState() {
    super.initState();
    salesProvider = Provider.of<SalesProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            child: Column(
              children: [
                DateSectionCard(
                  selectedDate: salesProvider.selectedDate,
                  onDateChanged: (_) {
                    salesProvider.setSelectedDate(_);
                    setState(() {});
                  },
                ),

                // Always show OrderSummaryConfirmationCard
                OrderSummaryConfirmationCard(
                  paymentState: paymentState,
                  onPaymentStateChanged: (newState) {
                    setState(() {
                      paymentState = newState;
                      if (newState == PaymentState.notPaid) {
                        salesProvider.cashAmountController.text = '0';
                        salesProvider.handleCashAmountChange();
                      }
                    });
                  },
                  onCustomerSelected: () {
                    setState(() {});
                  },
                  orderId: widget.orderId,
                ),
              ],
            ),
          ),
        ),

        // Right panel - Product section or empty state
        Expanded(
          flex: 3,
          child: Consumer<SalesProvider>(
            builder: (context, salesProvider, _) {
              if (!salesProvider.hasProducts) {
                // Show helpful message for manual entry mode
                return Center(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 64,
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withAlpha(60),
                          ),
                          SizedBox(height: Sizes.height_16),
                          Text(
                            'manualEntryMode'.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: Sizes.height_8),
                          Text(
                            'salesEnableProductsHint'.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              } else {
                return ProductListSection(
                  searchController: widget.searchController,
                  invoiceAttributes: widget.invoiceAttributes,
                  provider: salesProvider,
                );
              }
            },
          ),
        ),

        Expanded(
          flex: 4,
          child: CartCard(),
        ),
      ],
    );
  }
}
