import 'package:flutter/material.dart';
import 'package:mahaly/models/check_model.dart';

class ChecksExpansionList extends StatelessWidget {
  final List<CheckModel> checks;
  final Map<dynamic, bool> expandedList;
  final void Function(int, bool) onExpansionChanged;
  final List<ExpansionPanel> Function(
      BuildContext, List<CheckModel>, Map<dynamic, bool>) buildPanels;

  const ChecksExpansionList({
    super.key,
    required this.checks,
    required this.expandedList,
    required this.onExpansionChanged,
    required this.buildPanels,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionPanelList(
      animationDuration: const Duration(milliseconds: 300),
      expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 4),
      dividerColor: Colors.grey[300],
      elevation: 1,
      expansionCallback: onExpansionChanged,
      children: buildPanels(context, checks, expandedList),
    );
  }
}
