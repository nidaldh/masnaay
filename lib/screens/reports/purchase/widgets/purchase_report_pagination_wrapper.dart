import 'package:flutter/material.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';

class PurchaseReportPaginationWrapper extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int currentItemsCount;
  final int rowsPerPage;
  final Function(int) onPageChanged;
  final Function(int) onRowsPerPageChanged;

  const PurchaseReportPaginationWrapper({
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
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return PaginationControls(
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: totalItems,
      currentItemsCount: currentItemsCount,
      rowsPerPage: rowsPerPage,
      onPageChanged: onPageChanged,
      onRowsPerPageChanged: onRowsPerPageChanged,
    );
  }
}
