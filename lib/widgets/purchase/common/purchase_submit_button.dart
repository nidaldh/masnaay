import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseSubmitButton extends StatelessWidget {
  final VoidCallback onSubmit;
  final bool isSubmitting;
  final bool isFullWidth;

  const PurchaseSubmitButton({
    super.key,
    required this.onSubmit,
    required this.isSubmitting,
    this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton.icon(
      icon: isSubmitting
          ? SizedBox(
              width: Sizes.iconSize_20,
              height: Sizes.iconSize_20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(Icons.save),
      label: Text(
        isSubmitting ? 'purchaseSaving'.tr() : 'saveInvoice'.tr(),
      ),
      onPressed: isSubmitting ? null : onSubmit,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: isFullWidth ? Sizes.paddingAll_16 : Sizes.paddingAll_32,
          vertical: Sizes.paddingAll_16,
        ),
        textStyle: Theme.of(context)
            .textTheme
            .bodyLarge
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }
}
