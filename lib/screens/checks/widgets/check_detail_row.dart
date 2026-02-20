import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class CheckDetailRow extends StatelessWidget {
  final String label;
  final String? value;

  const CheckDetailRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          Expanded(
            child: Text(value!, softWrap: true),
          ),
        ],
      ),
    );
  }
}
