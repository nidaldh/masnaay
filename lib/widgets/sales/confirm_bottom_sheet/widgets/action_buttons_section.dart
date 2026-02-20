import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'confirm_button.dart';

/// Action buttons section containing cancel and confirm buttons
///
/// Provides the bottom action area with properly styled cancel and
/// confirm buttons following Material Design guidelines
class ActionButtonsSection extends StatelessWidget {
  /// Payment provider for validation checks
  final BasePaymentProvider provider;

  /// Confirmation callback
  final VoidCallback onConfirm;

  /// Localization key for confirm button text
  final String confirmButtonTextKey;

  /// Whether currently loading
  final bool isLoading;

  /// Whether partial payment is selected
  final bool isPartialPayment;

  /// Whether contact section is shown
  final bool showContactSection;

  /// Whether to use compact layout
  final bool compactLayout;

  const ActionButtonsSection({
    super.key,
    required this.provider,
    required this.onConfirm,
    required this.confirmButtonTextKey,
    required this.isLoading,
    required this.isPartialPayment,
    required this.showContactSection,
    required this.compactLayout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: Sizes.height_24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _buildCancelButton(context),
            ),
            SizedBox(width: Sizes.width_8),
            Expanded(
              flex: 2,
              child: ConfirmButton(
                onConfirm: onConfirm,
                isLoading: isLoading,
                confirmButtonTextKey: confirmButtonTextKey,
                compactLayout: compactLayout,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the cancel button
  Widget _buildCancelButton(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : () => Navigator.pop(context),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          vertical: compactLayout ? Sizes.paddingAll_8 : Sizes.paddingAll_12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        side: BorderSide(color: Colors.grey),
      ),
      child: Text(
        'cancel'.tr(),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade700,
            ),
      ),
    );
  }
}
