import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';

class PaginationControls extends StatelessWidget {
  static const List<int> defaultRowsPerPageOptions = [10, 25, 50, 100];

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  final int? rowsPerPage;
  final ValueChanged<int> onRowsPerPageChanged;

  final int totalItems;
  final int currentItemsCount;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    this.rowsPerPage,
    required this.onRowsPerPageChanged,
    required this.totalItems,
    required this.currentItemsCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_8,
        horizontal: Sizes.paddingAll_16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildRowsPerPage(theme),
          _buildPageNavigation(theme),
        ],
      ),
    );
  }

  Widget _buildRowsPerPage(ThemeData theme) {
    if (rowsPerPage == null) {
      return const SizedBox.shrink(); // Return empty space if not configured
    }
    return Row(
      children: [
        Text(
          'rows_per_page'.tr(),
          style: theme.textTheme.bodyMedium,
        ),
        SizedBox(width: Sizes.width_8),
        DropdownButton<int>(
          value: rowsPerPage,
          items: defaultRowsPerPageOptions.map((int value) {
            return DropdownMenuItem<int>(
              value: value,
              child: Text(value.toString(), style: theme.textTheme.bodyMedium),
            );
          }).toList(),
          onChanged: (value) =>
              onRowsPerPageChanged(value ?? defaultRowsPerPageOptions.first),
          underline: Container(),
        ),
      ],
    );
  }

  Widget _buildPageNavigation(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(right: Sizes.paddingAll_16),
          child: Text(
            'showing_transactions_count'.tr(namedArgs: {
              'current': currentItemsCount.toString(),
              'total': totalItems.toString(),
            }),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.first_page),
          tooltip: 'first_page'.tr(),
          onPressed: currentPage > 0 ? () => onPageChanged(0) : null,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'previous_page'.tr(),
          onPressed:
              currentPage > 0 ? () => onPageChanged(currentPage - 1) : null,
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
          child: Text(
            'pageOf'.tr(namedArgs: {
              'current': (currentPage + 1).toString(),
              'total': totalPages.toString(),
            }),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: 'next_page'.tr(),
          onPressed: currentPage < totalPages - 1
              ? () => onPageChanged(currentPage + 1)
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.last_page),
          tooltip: 'last_page'.tr(),
          onPressed: currentPage < totalPages - 1
              ? () => onPageChanged(totalPages - 1)
              : null,
        ),
      ],
    );
  }
}
