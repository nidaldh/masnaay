import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';

class ProductsSalesPaginationWrapper extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int currentItemsCount;
  final int rowsPerPage;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onRowsPerPageChanged;

  const ProductsSalesPaginationWrapper({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.currentItemsCount,
    required this.rowsPerPage,
    required this.onPageChanged,
    required this.onRowsPerPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: PaginationControls(
        currentPage: currentPage,
        totalPages: totalPages,
        onPageChanged: onPageChanged,
        rowsPerPage: rowsPerPage,
        onRowsPerPageChanged: onRowsPerPageChanged,
        totalItems: totalItems,
        currentItemsCount: currentItemsCount,
      ),
    );
  }
}
