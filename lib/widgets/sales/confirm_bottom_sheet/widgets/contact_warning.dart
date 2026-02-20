import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';

/// Contact warning widget for partial payments
///
/// Displays an orange warning message when partial payment is selected
/// but no contact is chosen, informing user of the requirement
class ContactWarning extends StatelessWidget {
  /// Payment provider to check contact selection
  final BasePaymentProvider provider;

  /// Whether partial payment is selected
  final bool isPartialPayment;

  /// Whether contact section is shown
  final bool showContactSection;

  const ContactWarning({
    super.key,
    required this.provider,
    required this.isPartialPayment,
    required this.showContactSection,
  });

  @override
  Widget build(BuildContext context) {
    // Only show warning if partial payment is selected, contact section is shown,
    // but no contact is selected
    if (!isPartialPayment ||
        !showContactSection ||
        provider.selectedContact != null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_8,
        ),
        decoration: ConfirmSheetStyles.warningDecoration(),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: Sizes.iconSize_20,
            ),
            SizedBox(width: Sizes.width_8),
            Expanded(
              child: Text(
                'selectCustomerPartialWarning'.tr(),
                style: ConfirmSheetStyles.warningTextStyle(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
