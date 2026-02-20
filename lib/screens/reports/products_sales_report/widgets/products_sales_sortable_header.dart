import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesSortableHeader extends StatelessWidget {
  final String title;
  final String sortKey;
  final String currentSortBy;
  final bool isAscending;
  final VoidCallback onSort;
  final bool showSortIcon;

  const ProductsSalesSortableHeader({
    super.key,
    required this.title,
    required this.sortKey,
    required this.currentSortBy,
    required this.isAscending,
    required this.onSort,
    this.showSortIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final isSortedByThisColumn = currentSortBy == sortKey;

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onSort();
      },
      borderRadius: BorderRadius.circular(Sizes.radius_4),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_8,
          horizontal: Sizes.paddingAll_4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (showSortIcon) ...[
              SizedBox(width: Sizes.width_4),
              if (isSortedByThisColumn)
                Icon(
                  isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: Sizes.iconSize_10,
                  color: Colors.blue[700],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class ProductsSalesSortableHeaderWithTooltip extends StatelessWidget {
  final String title;
  final String tooltip;
  final String sortKey;
  final String currentSortBy;
  final bool isAscending;
  final VoidCallback onSort;

  const ProductsSalesSortableHeaderWithTooltip({
    super.key,
    required this.title,
    required this.tooltip,
    required this.sortKey,
    required this.currentSortBy,
    required this.isAscending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final isSortedByThisColumn = currentSortBy == sortKey;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onSort();
        },
        borderRadius: BorderRadius.circular(Sizes.radius_4),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: Sizes.vertical_8,
            horizontal: Sizes.paddingAll_4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: Sizes.width_4),
              if (isSortedByThisColumn)
                Icon(
                  isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: Sizes.iconSize_10,
                  color: Colors.blue[700],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductsSalesSortableHeaderWithIcon extends StatelessWidget {
  final String title;
  final IconData icon;
  final String sortKey;
  final String currentSortBy;
  final bool isAscending;
  final VoidCallback onSort;

  const ProductsSalesSortableHeaderWithIcon({
    super.key,
    required this.title,
    required this.icon,
    required this.sortKey,
    required this.currentSortBy,
    required this.isAscending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final isSortedByThisColumn = currentSortBy == sortKey;

    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onSort();
      },
      borderRadius: BorderRadius.circular(Sizes.radius_4),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_8,
          horizontal: Sizes.paddingAll_4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: Sizes.iconSize_14,
              color: Colors.blueGrey[600],
            ),
            SizedBox(width: Sizes.width_4),
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: Sizes.width_4),
            if (isSortedByThisColumn)
              Icon(
                isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                size: Sizes.iconSize_10,
                color: Colors.blue[700],
              ),
          ],
        ),
      ),
    );
  }
}
