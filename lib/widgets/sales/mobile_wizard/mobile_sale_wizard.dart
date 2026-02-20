import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/bottom_nav.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/confirmation_step.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/customer_step.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/details_step.dart';
import 'package:mahaly/widgets/sales/mobile_wizard/steps/totals_step.dart';

class MobileSaleWizard extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final dynamic cameraController; // kept dynamic to avoid tight coupling
  final dynamic orderId;
  final SalesProvider provider;

  const MobileSaleWizard({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
    required this.provider,
    this.orderId,
  });

  @override
  State<MobileSaleWizard> createState() => _MobileSaleWizardState();
}

class _MobileSaleWizardState extends State<MobileSaleWizard> {
  late final PageController _pageController;
  int _currentStep = 0;

  static const int _stepDetails = 0; // Combined type + content
  static const int _stepCustomer = 1;
  static const int _stepTotals = 2;
  static const int _stepConfirmation = 3;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _canGoNext() {
    final provider = widget.provider;
    if (_currentStep == _stepDetails) {
      if (provider.hasProducts) {
        return provider.selectedProducts.isNotEmpty;
      } else {
        return provider.getTotalPrice > 0;
      }
    }
    if (_currentStep == _stepCustomer) {
      // Customer optional at this step based on store rules; allow next
      return true;
    }
    if (_currentStep == _stepTotals) {
      // Totals step always valid
      return true;
    }
    return true;
  }

  void _goNext() {
    if (!_canGoNext()) return;
    if (_currentStep < _stepConfirmation) {
      setState(() => _currentStep += 1);
      _pageController.animateToPage(
        _currentStep,
        duration: Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
      _pageController.animateToPage(
        _currentStep,
        duration: Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }

  String _stepTitle(BuildContext context) {
    final provider = widget.provider;
    if (_currentStep == _stepDetails) {
      return provider.hasProducts ? 'products'.tr() : 'manualEntryMode'.tr();
    }
    if (_currentStep == _stepCustomer) return 'customerData'.tr();
    if (_currentStep == _stepTotals) return 'orderSummary'.tr();
    return 'confirmSale'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _WizardProgressHeader(
          currentStep: _currentStep,
          title: _stepTitle(context),
          hasProducts: provider.hasProducts,
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            physics: NeverScrollableScrollPhysics(),
            children: [
              DetailsStep(
                provider: provider,
                searchController: widget.searchController,
                invoiceAttributes: widget.invoiceAttributes,
              ),
              CustomerStep(provider: provider),
              TotalsStep(provider: provider),
              ConfirmationStep(
                provider: provider,
                orderId: widget.orderId,
              ),
            ],
          ),
        ),
        SizedBox(height: Sizes.height_8),
        MobileWizardBottomNav(
          canGoBack: _currentStep > 0,
          canGoNext: _canGoNext() && _currentStep < _stepConfirmation,
          onBack: _goBack,
          onNext: _goNext,
          isLastStep: _currentStep == _stepConfirmation,
          provider: provider,
          orderId: widget.orderId,
        ),
      ],
    );
  }
}

class _WizardProgressHeader extends StatelessWidget {
  final int currentStep;
  final String title;
  final bool hasProducts;

  const _WizardProgressHeader({
    required this.currentStep,
    required this.title,
    required this.hasProducts,
  });

  @override
  Widget build(BuildContext context) {
    final labels = <String>[
      hasProducts ? 'products'.tr() : 'manualEntryMode'.tr(),
      'customerData'.tr(),
      'orderSummary'.tr(),
      'confirmSale'.tr(),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSwitcher(
            duration: Duration(milliseconds: 200),
            child: Text(
              title,
              key: ValueKey(title),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          SizedBox(height: Sizes.height_6),
          Row(
            children: List.generate(4, (index) {
              final isActive = index <= currentStep;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: Sizes.width_4),
                  height: Sizes.height_6,
                  decoration: BoxDecoration(
                    color: isActive
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(Sizes.radius_12),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: Sizes.height_6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < 4; i++)
                Expanded(
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
