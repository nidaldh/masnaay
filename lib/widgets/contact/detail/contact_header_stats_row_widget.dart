import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ContactHeaderStatsRowWidget extends StatelessWidget {
  final String title1Key;
  final double value1;
  final Color color1;
  final String title2Key;
  final double value2;
  final Color color2;

  const ContactHeaderStatsRowWidget({
    super.key,
    required this.title1Key,
    required this.value1,
    required this.color1,
    required this.title2Key,
    required this.value2,
    required this.color2,
  });

  Widget _buildStatItem(
      BuildContext context, String titleKey, double value, Color color) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titleKey.tr(),
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            numberFormatter.format(value),
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatItem(context, title1Key, value1, color1),
        SizedBox(width: Sizes.width_12),
        _buildStatItem(context, title2Key, value2, color2),
      ],
    );
  }
}
