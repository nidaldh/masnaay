import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/widgets/sales/desktop/cart_card.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_confirmation_card.dart';
import 'package:mahaly/widgets/sales/desktop/product_list_section.dart';
import 'package:mahaly/widgets/sales/desktop/payment_section.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class DesktopSaleLayout extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final MobileScannerController cameraController;

  const DesktopSaleLayout({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
  });

  @override
  State<DesktopSaleLayout> createState() => _DesktopSaleLayoutState();
}

class _DesktopSaleLayoutState extends State<DesktopSaleLayout> {
  PaymentState paymentState = PaymentState.fullyPaid;
  bool isLoading = false;
  late final SalesProvider salesProvider;

  @override
  void initState() {
    super.initState();
    salesProvider = Provider.of<SalesProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              child: OrderSummaryConfirmationCard(
                paymentState: paymentState,
                isLoading: isLoading,
                onPaymentStateChanged: (newState) {
                  setState(() {
                    paymentState = newState;
                    if (newState == PaymentState.notPaid) {
                      salesProvider.cashAmountController.text = '0';
                      salesProvider.handleCashAmountChange();
                    }
                  });
                },
                onConfirm: () async {
                  setState(() {
                    isLoading = true;
                  });
                  await salesProvider.addPayment(
                    paymentState: paymentState,
                    context: context,
                  );
                  setState(() {
                    isLoading = false;
                  });
                },
                onCustomerSelected: () {
                  setState(() {});
                },
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: ProductListSection(
              searchController: widget.searchController,
              invoiceAttributes: widget.invoiceAttributes,
              provider: salesProvider,
            ),
          ),
          Expanded(
            flex: 4,
            child: CartCard(),
          ),
        ],
      ),
    );
  }
}
