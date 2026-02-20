import 'package:flutter/material.dart';
import '../../utils/sizes.dart';

class ReservationSubmitButton extends StatelessWidget {
  final bool isLoading;
  final bool showPaymentOptions;
  final VoidCallback onSubmit;

  const ReservationSubmitButton({
    super.key,
    required this.isLoading,
    required this.showPaymentOptions,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SizedBox(
        width: 250,
        child: ElevatedButton.icon(
          icon: isLoading
              ? SizedBox(
                  width: Sizes.width_20,
                  height: Sizes.height_20,
                  child: CircularProgressIndicator(
                    strokeWidth: Sizes.width_4,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.save_alt_outlined),
          label: Text(
            isLoading
                ? 'جاري الحفظ...'
                : showPaymentOptions
                    ? 'متابعة للدفع'
                    : 'حفظ الحجز',
            style: textTheme.labelLarge?.copyWith(color: Colors.white),
          ),
          onPressed: isLoading ? null : onSubmit,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: Sizes.vertical_16),
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            textStyle: TextStyle(
              fontSize: Sizes.textSize_16,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            elevation: Sizes.elevation_3,
          ),
        ),
      ),
    );
  }
}
