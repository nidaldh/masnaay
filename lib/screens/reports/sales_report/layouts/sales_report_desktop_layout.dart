import 'package:flutter/material.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_filter_panel.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_analytics_panel.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_data_table.dart';
import 'package:mahaly/screens/reports/sales_report/utils/sales_report_utils.dart';

/// Simplified desktop layout for sales report using modular widgets
class SalesReportDesktopLayout extends StatefulWidget {
  final SalesReportProvider provider;

  const SalesReportDesktopLayout({
    super.key,
    required this.provider,
  });

  @override
  State<SalesReportDesktopLayout> createState() =>
      _SalesReportDesktopLayoutState();
}

class _SalesReportDesktopLayoutState extends State<SalesReportDesktopLayout> {
  String _sortColumn = 'date';
  bool _sortAscending = false;
  int _rowsPerPage = 25;
  int _currentPage = 1; // Changed to 1-based indexing

  @override
  void initState() {
    super.initState();
    // Listen to provider changes to reset pagination when filters change
    widget.provider.addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  void _onProviderChanged() {
    // Reset to first page when filters change
    if (widget.provider.filtersChanged) {
      setState(() {
        _currentPage = 1;
      });
      // Reset the flag after handling the change
      widget.provider.resetFiltersChangedFlag();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel - Filters, analytics, and export options
        Expanded(
          flex: 3,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SalesFilterPanel(
                      provider: widget.provider,
                    ),
                    SizedBox(height: Sizes.height_24),
                    SalesAnalyticsPanel(
                      provider: widget.provider,
                      orders: widget.provider.filteredOrders,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Right panel - Data table
        Expanded(
          flex: 7,
          child: Card(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildDataTable(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDataTable() {
    if (widget.provider.isLoading) {
      return SalesReportUtils.buildLoadingState(context);
    }

    if (widget.provider.errorMessage.isNotEmpty) {
      return SalesReportUtils.buildErrorState(context, widget.provider);
    }

    if (widget.provider.filteredOrders.isEmpty) {
      return SalesReportUtils.buildEmptyState(context);
    }

    return SalesDataTable(
      provider: widget.provider,
      orders: widget.provider.filteredOrders,
      sortColumn: _sortColumn,
      sortAscending: _sortAscending,
      currentPage:
          _currentPage - 1, // Convert to 0-based for pagination component
      rowsPerPage: _rowsPerPage,
      onSortChanged: _onSortChanged,
      onSortDirectionChanged: _onSortDirectionChanged,
      onPageChanged: _onPageChanged,
      onRowsPerPageChanged: _onRowsPerPageChanged,
    );
  }

  void _onSortChanged(String column) {
    setState(() {
      _sortColumn = column;
    });
  }

  void _onSortDirectionChanged(bool ascending) {
    setState(() {
      _sortAscending = ascending;
    });
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page + 1; // Convert from 0-based to 1-based
    });
  }

  void _onRowsPerPageChanged(int rowsPerPage) {
    setState(() {
      _rowsPerPage = rowsPerPage;
      _currentPage = 1; // Reset to first page when changing rows per page
    });
  }
}
