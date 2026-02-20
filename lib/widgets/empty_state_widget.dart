import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/sizes.dart';

class EmptyStateWidget extends StatelessWidget {
  final String messageKey;
  final String buttonTextKey;
  final String? navigationPath;
  final VoidCallback? onPressed;
  final IconData iconData;
  final double iconSize;
  final double fontSize;

  const EmptyStateWidget({
    super.key,
    required this.messageKey,
    required this.buttonTextKey,
    this.navigationPath,
    this.onPressed,
    this.iconData = Icons.info_outline, // Default icon
    this.iconSize = 65.0,
    this.fontSize = 18.0,
  }) : assert(navigationPath != null || onPressed != null,
            'Either navigationPath or onPressed must be provided.');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(iconData, size: iconSize, color: Colors.grey),
          SizedBox(height: Sizes.height_16),
          Text(
            messageKey.tr(),
            style: TextStyle(fontSize: fontSize, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(buttonTextKey.tr()),
            onPressed: onPressed ??
                () {
                  if (navigationPath != null && navigationPath!.isNotEmpty) {
                    context.push(navigationPath!);
                  }
                },
          ),
        ],
      ),
    );
  }
}
