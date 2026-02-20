import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';

class DueDateEditor extends StatelessWidget {
  final DateTime dueDate;
  final bool isEditing;
  final DateTime? selectedDate;
  final VoidCallback onEditPressed;
  final ValueChanged<DateTime?> onDateChanged;
  final VoidCallback onUpdateDate;
  final String dueDateLabel;
  final String updateDateButtonLabel;

  const DueDateEditor({
    super.key,
    required this.dueDate,
    required this.isEditing,
    required this.selectedDate,
    required this.onEditPressed,
    required this.onDateChanged,
    required this.onUpdateDate,
    required this.dueDateLabel,
    required this.updateDateButtonLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$dueDateLabel: ${dueDate.toLocal().toString().split(' ')[0]}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: onEditPressed,
            ),
          ],
        ),
        if (isEditing) ...[
          DateDropdowns(
            selectedDate: selectedDate,
            onDateChanged: onDateChanged,
          ),
          SizedBox(height: Sizes.height_10),
          ElevatedButton.icon(
            onPressed: onUpdateDate,
            icon: const Icon(Icons.update),
            label: Text(updateDateButtonLabel),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
