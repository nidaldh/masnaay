import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/enums.dart';

class CheckStatusChip extends StatelessWidget {
  final CheckStatus status;
  final TextStyle? textStyle;

  const CheckStatusChip({
    super.key,
    required this.status,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    Color background;
    String label;

    switch (status) {
      case CheckStatus.pending:
        background = Colors.orange.shade200;
        label = 'filterPending'.tr();
        break;
      case CheckStatus.cleared:
        background = Colors.green.shade200;
        label = 'filterCleared'.tr();
        break;
      case CheckStatus.bounced:
        background = Colors.red.shade200;
        label = 'filterBounced'.tr();
        break;
      case CheckStatus.cancelled:
        background = Colors.grey.shade300;
        label = 'statusCancelled'.tr();
        break;
      default:
        background = Colors.grey.shade300;
        label = status.name;
    }

    return Chip(
      backgroundColor: background,
      label: Text(
        label,
        style: textStyle,
      ),
    );
  }
}
