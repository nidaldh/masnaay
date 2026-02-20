import 'package:flutter/material.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/checks/widgets/check_status_chip.dart';
import 'package:mahaly/utils/date_formatter.dart';

class CheckListItemPanel {
  // widget data
  final CheckModel check;
  final bool isExpanded;
  final VoidCallback onHeaderTap;
  final Widget infoCard;
  final String checkNumberLabel;
  final String amountLabel;
  final String dueDateLabel;

  CheckListItemPanel({
    required this.check,
    required this.isExpanded,
    required this.onHeaderTap,
    required this.infoCard,
    required this.checkNumberLabel,
    required this.amountLabel,
    required this.dueDateLabel,
  });

  ExpansionPanel toExpansionPanel(BuildContext context) {
    return ExpansionPanel(
      canTapOnHeader: true,
      isExpanded: isExpanded,
      backgroundColor: Colors.grey[50],
      headerBuilder: (context, isOpen) {
        return ListTile(
          title: Text(
            '$amountLabel ${check.amount}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          subtitle: Text(
            '$dueDateLabel: ${dateFormatter.format(check.dueDate!)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).hintColor,
                ),
          ),
          trailing: CheckStatusChip(status: check.status),
        );
      },
      body: infoCard,
    );
  }
}
