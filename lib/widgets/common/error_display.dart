import 'package:flutter/material.dart';
import '../../utils/sizes.dart';

class ErrorDisplay extends StatelessWidget {
  final String error;

  const ErrorDisplay({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              error,
              style: textTheme.bodyMedium?.copyWith(color: Colors.red.shade800),
            ),
          ),
        ],
      ),
    );
  }
}
