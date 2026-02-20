import 'package:flutter/material.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/screens/abstract/desktop_payment_layout.dart';
import 'package:mahaly/screens/abstract/mobile_payment_layout.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:provider/provider.dart';

class BasePaymentScreen extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final String title;
  final VoidCallback onSubmit;
  final bool showCustomerAutocomplete;
  final bool isPayable;
  final bool showPaymentDirectionToggle;
  final bool enableContactSelection;

  const BasePaymentScreen({
    super.key,
    required this.paymentProvider,
    required this.title,
    required this.onSubmit,
    this.showCustomerAutocomplete = false,
    this.isPayable = false,
    required this.showPaymentDirectionToggle,
    this.enableContactSelection = false,
  });

  @override
  State<BasePaymentScreen> createState() => _BasePaymentScreenState();
}

class _BasePaymentScreenState extends State<BasePaymentScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.paymentProvider.fetchAvailableChecks();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BaseScreen(
      selectable: false,
      title: widget.title,
      body: Column(
        children: [
          Expanded(
            child: ChangeNotifierProvider<BasePaymentProvider>.value(
              value: widget.paymentProvider,
              child: Consumer<BasePaymentProvider>(
                builder: (context, provider, child) {
                  return ResponsiveLayout(
                    mobileBody: MobilePaymentLayout(
                      paymentProvider: provider,
                      onSubmit: widget.onSubmit,
                      isPayable: widget.isPayable,
                      showCustomerAutocomplete: widget.showCustomerAutocomplete,
                      showPaymentDirectionToggle:
                          widget.showPaymentDirectionToggle,
                      enableContactSelection: widget.enableContactSelection,
                    ),
                    desktopBody: DesktopPaymentLayout(
                      paymentProvider: provider,
                      onSubmit: widget.onSubmit,
                      isPayable: widget.isPayable,
                      showCustomerAutocomplete: widget.showCustomerAutocomplete,
                      showPaymentDirectionToggle:
                          widget.showPaymentDirectionToggle,
                      enableContactSelection: widget.enableContactSelection,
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
