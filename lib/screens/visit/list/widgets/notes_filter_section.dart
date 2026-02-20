import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class NotesFilterSection extends StatelessWidget {
  final bool? hasNotesFilter;
  final Function(bool?) onNotesFilterChanged;

  const NotesFilterSection({
    super.key,
    required this.hasNotesFilter,
    required this.onNotesFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'filterByNotes'.tr()),
        SizedBox(height: Sizes.height_12),
        ..._buildNotesFilterOptions(context),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  List<Widget> _buildNotesFilterOptions(BuildContext context) {
    final currentFilter = hasNotesFilter;

    return [
      _buildNotesFilterOption(
        context,
        'all'.tr(),
        null,
        Icons.all_inclusive,
        currentFilter,
      ),
      _buildNotesFilterOption(
        context,
        'withNotes'.tr(),
        true,
        Icons.note,
        currentFilter,
      ),
      _buildNotesFilterOption(
        context,
        'withoutNotes'.tr(),
        false,
        Icons.note_outlined,
        currentFilter,
      ),
    ];
  }

  Widget _buildNotesFilterOption(
    BuildContext context,
    String title,
    bool? value,
    IconData icon,
    bool? currentFilter,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSelected = currentFilter == value;

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      child: InkWell(
        onTap: () => onNotesFilterChanged(value),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_12,
            vertical: Sizes.paddingAll_8,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primaryContainer.withOpacity(0.1)
                : colors.surface,
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(
              color:
                  isSelected ? colors.primary : colors.outline.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: Sizes.iconSize_16,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        isSelected ? colors.primary : colors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  size: Sizes.iconSize_16,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
