import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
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
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_8,
        ),
        child: Flex(
          direction: Axis.horizontal,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(flex: 1, child: _buildRowsPerPage(theme)),
            Flexible(flex: 5, child: _buildPageNavigation(theme, context)),
          ],
        ),
      ),
    );
  }

  Widget _buildRowsPerPage(ThemeData theme) {
    if (rowsPerPage == null) {
      return const SizedBox.shrink(); // Return empty space if not configured
    }
    return Row(
      children: [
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

  Widget _buildPageNavigation(ThemeData theme, BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ResponsiveUtils.isDesktopOrTabletScreen(context))
          Text(
            'showingTransactionsCount'.tr(namedArgs: {
              'current': currentItemsCount.toString(),
              'total': totalItems.toString(),
            }),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (ResponsiveUtils.isDesktopOrTabletScreen(context))
          IconButton(
            icon: const Icon(Icons.first_page),
            tooltip: 'firstPage'.tr(),
            onPressed: currentPage > 0 ? () => onPageChanged(0) : null,
            padding: EdgeInsets.zero,
          ),
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'previousPage'.tr(),
          onPressed:
              currentPage > 0 ? () => onPageChanged(currentPage - 1) : null,
          padding: EdgeInsets.zero,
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
          tooltip: 'nextPage'.tr(),
          onPressed: currentPage < totalPages - 1
              ? () => onPageChanged(currentPage + 1)
              : null,
          padding: EdgeInsets.zero,
        ),
        if (ResponsiveUtils.isDesktopOrTabletScreen(context))
          IconButton(
            icon: const Icon(Icons.last_page),
            tooltip: 'lastPage'.tr(),
            onPressed: currentPage < totalPages - 1
                ? () => onPageChanged(totalPages - 1)
                : null,
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }
}
