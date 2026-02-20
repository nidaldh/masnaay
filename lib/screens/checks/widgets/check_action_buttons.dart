import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class CheckActionButtons extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onBounce;
  final String clearLabel;
  final String bounceLabel;

  const CheckActionButtons({
    super.key,
    required this.onClear,
    required this.onBounce,
    required this.clearLabel,
    required this.bounceLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        ElevatedButton(
          onPressed: onClear,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
          ),
          child: Text(
            clearLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ),
        SizedBox(height: Sizes.height_10),
        ElevatedButton(
          onPressed: onBounce,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
          ),
          child: Text(
            bounceLabel,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
          ),
        ),
      ],
    );
  }
}
