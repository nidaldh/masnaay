import 'package:flutter/material.dart';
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
    switch (status) {
      case CheckStatus.pending:
        background = Colors.orange.shade200;
        break;
      case CheckStatus.cleared:
        background = Colors.green.shade200;
        break;
      case CheckStatus.bounced:
        background = Colors.red.shade200;
        break;
      default:
        background = Colors.grey.shade300;
    }
    return Chip(
      backgroundColor: background,
      label: Text(
        status.name,
        style: textStyle,
      ),
    );
  }
}
