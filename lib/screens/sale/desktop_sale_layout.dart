import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/desktop/cart_card.dart';
import 'package:mahaly/widgets/sales/desktop/order_summary_confirmation_card.dart';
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
  bool isFullyPaid = true;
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
          // Left panel - Unified order management section
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: OrderSummaryConfirmationCard(
                isFullyPaid: isFullyPaid,
                isLoading: isLoading,
                searchController: widget.searchController,
                invoiceAttributes: widget.invoiceAttributes,
                onFullyPaidChanged: (value) {
                  setState(() {
                    isFullyPaid = value;
                    if (!value) {
                      // Clear cash amount when switching to partial
                      salesProvider.cashAmountController.text = '0';
                    }
                  });
                },
                onConfirm: () async {
                  setState(() {
                    isLoading = true;
                  });
                  await salesProvider.addPayment(fullyPaid: isFullyPaid);
                  setState(() {
                    isLoading = false;
                  });
                  // Optionally navigate or show success message after confirmation
                },
                onCustomerSelected: () {
                  // Force rebuild when customer is selected to update UI state
                  setState(() {});
                },
              ),
            ),
          ),

          SizedBox(width: Sizes.width_16),

          // Right panel - Cart
          Expanded(
            flex: 8,
            child: CartCard(),
          ),
        ],
      ),
    );
  }
}
