import 'package:flutter/material.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/screens/abstract/desktop_payment_layout.dart';
import 'package:mahaly/screens/abstract/mobile_payment_layout.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:provider/provider.dart'; // Keep Provider for the layout widgets

class BasePaymentScreen extends StatelessWidget {
  // Change to StatelessWidget
  final BasePaymentProvider paymentProvider; // Accept the base class
  final String title; // Accept title
  final VoidCallback onSubmit; // Accept onSubmit
  final Widget? discountWidget;
  final bool showCustomerAutocomplete;
  final bool isPayable; // Keep isPayable if needed by layout
  final bool showPaymentDirectionToggle;

  const BasePaymentScreen({
    super.key,
    required this.paymentProvider,
    required this.title,
    required this.onSubmit,
    this.discountWidget,
    this.showCustomerAutocomplete = false,
    this.isPayable = false, // Default to false
    required this.showPaymentDirectionToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Remove the internal provider state and initialization
    // Remove the SegmentedButton UI

    return BaseScreen(
      title: title, // Use the passed title
      body: Column(
        children: [
          // Remove the SegmentedButton Padding and SegmentedButton widget
          Expanded(
            // Keep ChangeNotifierProvider and Consumer to pass the provider down
            child: ChangeNotifierProvider<BasePaymentProvider>.value(
              value: paymentProvider, // Use the passed provider
              child: Consumer<BasePaymentProvider>(
                builder: (context, provider, child) {
                  return ResponsiveLayout(
                    mobileBody: MobilePaymentLayout(
                      paymentProvider: provider,
                      onSubmit: onSubmit,
                      // Use the passed onSubmit
                      isPayable: isPayable,
                      // Use the passed isPayable
                      discountWidget: discountWidget,
                      showCustomerAutocomplete: showCustomerAutocomplete,
                      showPaymentDirectionToggle: showPaymentDirectionToggle,
                    ),
                    desktopBody: DesktopPaymentLayout(
                      paymentProvider: provider,
                      onSubmit: onSubmit,
                      // Use the passed onSubmit
                      isPayable: isPayable,
                      // Use the passed isPayable
                      discountWidget: discountWidget,
                      showCustomerAutocomplete: showCustomerAutocomplete,
                      showPaymentDirectionToggle: showPaymentDirectionToggle,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
