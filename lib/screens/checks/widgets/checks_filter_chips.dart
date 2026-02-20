import 'package:flutter/material.dart';

class ChecksFilterChips extends StatelessWidget {
  final List<Map<String, dynamic>> filters;
  final dynamic selectedStatus;
  final void Function(dynamic) onSelected;

  const ChecksFilterChips({
    super.key,
    required this.filters,
    required this.selectedStatus,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: filters.map((filter) {
        final isSelected = selectedStatus == filter['status'];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: FilterChip(
            selected: isSelected,
            showCheckmark: false,
            label: Text(filter['label']),
            onSelected: (_) => onSelected(filter['status']),
          ),
        );
      }).toList(),
    );
  }
}
