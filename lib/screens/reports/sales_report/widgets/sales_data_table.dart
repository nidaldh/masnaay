import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/pagination_controls.dart';
import 'package:mahaly/screens/reports/sales_report/utils/sales_report_utils.dart';

/// Widget for displaying sales data in a table format (desktop)
class SalesDataTable extends StatefulWidget {
  final SalesReportProvider provider;
  final List<OrderModel> orders;
  final String? searchQuery;
  final String? selectedStatusFilter;
  final Function(String) onSortChanged;
  final Function(bool) onSortDirectionChanged;
  final String sortColumn;
  final bool sortAscending;
  final int currentPage;
  final int rowsPerPage;
  final Function(int) onPageChanged;
  final Function(int) onRowsPerPageChanged;

  const SalesDataTable({
    super.key,
    required this.provider,
    required this.orders,
    this.searchQuery,
    this.selectedStatusFilter,
    required this.onSortChanged,
    required this.onSortDirectionChanged,
    required this.sortColumn,
    required this.sortAscending,
    required this.currentPage,
    required this.rowsPerPage,
    required this.onPageChanged,
    required this.onRowsPerPageChanged,
  });

  @override
  State<SalesDataTable> createState() => _SalesDataTableState();
}

class _SalesDataTableState extends State<SalesDataTable> {
  @override
  Widget build(BuildContext context) {
    final filteredOrders = _getFilteredOrders();
    final paginatedOrders = _getPaginatedOrders(filteredOrders);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: DataTable(
              columns: _buildTableHeaders(),
              rows: _buildTableRows(paginatedOrders),
            ),
          ),
        ),
        if (filteredOrders.isNotEmpty)
          PaginationControls(
            currentPage: widget.currentPage,
            totalPages: (filteredOrders.length / widget.rowsPerPage).ceil(),
            onPageChanged: widget.onPageChanged,
            rowsPerPage: widget.rowsPerPage,
            onRowsPerPageChanged: widget.onRowsPerPageChanged,
            totalItems: filteredOrders.length,
            currentItemsCount: paginatedOrders.length,
          ),
      ],
    );
  }

  List<DataColumn> _buildTableHeaders() {
    return [
      DataColumn(
        label: Text('orderNumberLabel'.tr()),
      ),
      DataColumn(
        label: Text('date'.tr()),
      ),
      DataColumn(
        label: Text('orderCustomerLabel'.tr()),
      ),
      DataColumn(
        label: Text('amount'.tr()),
      ),
      DataColumn(
        label: Text('status'.tr()),
      ),
      DataColumn(
        label: Text('options'.tr()),
      ),
    ];
  }

  List<DataRow> _buildTableRows(List<OrderModel> orders) {
    return orders.map((order) {
      return DataRow(
        cells: [
          DataCell(Text('#${order.id}')),
          DataCell(Text(dateFormatter.format(order.date))),
          DataCell(Text(order.name ?? 'unknown'.tr())),
          DataCell(Text(numberFormatter.format(order.totalPrice))),
          DataCell(
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_8,
                vertical: Sizes.vertical_4,
              ),
              decoration: BoxDecoration(
                color: SalesReportUtils.getStatusColor(order).withOpacity(0.1),
                borderRadius: BorderRadius.circular(Sizes.radius_4),
              ),
              child: Text(
                SalesReportUtils.formatOrderStatus(order),
                style: TextStyle(
                  color: SalesReportUtils.getStatusColor(order),
                  fontSize: 12,
                ),
              ),
            ),
          ),
          DataCell(IconButton(
            onPressed: () =>
                SalesReportUtils.navigateToOrderDetails(context, order),
            icon: Icon(
              Icons.visibility,
              size: Sizes.iconSize_16,
            ),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
          )),
        ],
      );
    }).toList();
  }

  List<OrderModel> _getFilteredOrders() {
    List<OrderModel> filtered = widget.orders;

    // Apply search filter
    if (widget.searchQuery?.isNotEmpty == true) {
      filtered = filtered.where((order) {
        final searchLower = widget.searchQuery!.toLowerCase();
        return order.id.toString().contains(searchLower) ||
            (order.name?.toLowerCase().contains(searchLower) ?? false);
      }).toList();
    }

    // Apply status filter
    if (widget.selectedStatusFilter != null &&
        widget.selectedStatusFilter != 'all') {
      filtered = filtered.where((order) {
        final status = SalesReportUtils.formatOrderStatus(order);
        return status == widget.selectedStatusFilter;
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      switch (widget.sortColumn) {
        case 'orderNumber':
          comparison = a.id.compareTo(b.id);
          break;
        case 'date':
          comparison = a.date.compareTo(b.date);
          break;
        case 'customer':
          comparison = (a.name ?? '').compareTo(b.name ?? '');
          break;
        case 'amount':
          comparison = a.totalPrice.compareTo(b.totalPrice);
          break;
        case 'status':
          comparison = SalesReportUtils.formatOrderStatus(a)
              .compareTo(SalesReportUtils.formatOrderStatus(b));
          break;
      }
      return widget.sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  List<OrderModel> _getPaginatedOrders(List<OrderModel> filteredOrders) {
    final startIndex = widget.currentPage * widget.rowsPerPage;
    final endIndex = startIndex + widget.rowsPerPage > filteredOrders.length
        ? filteredOrders.length
        : startIndex + widget.rowsPerPage;
    return filteredOrders.sublist(startIndex, endIndex);
  }
}
