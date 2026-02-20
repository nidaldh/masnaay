// filepath: /Users/nidaldh98/code/flutter/stocktaking/lib/screens/sales/desktop_sales_report_layout.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/sales/base_sales_report_screen.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales_report/summary_card.dart';
import 'package:provider/provider.dart';

class DesktopSalesReportLayout extends StatefulWidget {
  final SalesReportProvider provider;

  const DesktopSalesReportLayout({
    super.key,
    required this.provider,
  });

  @override
  State<DesktopSalesReportLayout> createState() =>
      _DesktopSalesReportLayoutState();
}

class _DesktopSalesReportLayoutState extends State<DesktopSalesReportLayout> {
  String _searchQuery = '';
  String _sortColumn = 'date';
  bool _sortAscending = false;
  String _selectedStatusFilter = 'all';
  int _rowsPerPage = 25;
  int _currentPage = 0;
  List<int> _availableRowsPerPage = [25, 50, 75, 100];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left panel - Filters and summary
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
                    _buildFilterTitle(context),
                    SizedBox(height: Sizes.height_16),
                    _buildDateRangeFilter(context),
                    SizedBox(height: Sizes.height_24),
                    _buildDatePresetFilters(context),
                    SizedBox(height: Sizes.height_24),
                    _buildStatusFilter(context),
                    SizedBox(height: Sizes.height_24),
                    _buildSearchFilter(context),
                    SizedBox(height: Sizes.height_24),
                    _buildSalesSummary(context),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Right panel - Orders data table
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
                  _buildTableTitle(context),
                  SizedBox(height: Sizes.height_16),
                  Expanded(
                    child: _buildOrderList(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTitle(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.filter_list,
          color: Theme.of(context).colorScheme.primary,
          size: Sizes.iconSize_24,
        ),
        SizedBox(width: Sizes.width_8),
        Text(
          'تصفية وتحليل المبيعات',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildTableTitle(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        var filteredList = _getFilteredOrders(provider.filteredOrders);

        return Row(
          children: [
            Icon(
              Icons.receipt_long,
              color: Theme.of(context).colorScheme.primary,
              size: Sizes.iconSize_24,
            ),
            SizedBox(width: Sizes.width_8),
            Text(
              'قائمة المبيعات',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(width: Sizes.width_8),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_8,
                vertical: Sizes.paddingAll_4,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Sizes.radius_16),
              ),
              child: Text(
                '${filteredList.length} طلب',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontSize: Sizes.textSize_12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Spacer(),
            Text('عرض:'),
            SizedBox(width: 8),
            DropdownButton<int>(
              value: _rowsPerPage,
              isDense: true,
              underline: Container(height: 0),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _rowsPerPage = value;
                    _currentPage = 0;
                  });
                }
              },
              items: _availableRowsPerPage.map((rows) {
                return DropdownMenuItem<int>(
                  value: rows,
                  child: Text('$rows'),
                );
              }).toList(),
            ),
            SizedBox(width: 16),
            if (_searchQuery.isNotEmpty || _selectedStatusFilter != 'all')
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _selectedStatusFilter = 'all';
                  });
                },
                icon: Icon(Icons.clear),
                label: Text('إعادة ضبط التصفية'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        return TextField(
          controller: provider.dateRangeController,
          decoration: InputDecoration(
            labelText: 'اختيار الفترة الزمنية',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            prefixIcon: Icon(
              Icons.calendar_today,
              color: Theme.of(context).colorScheme.primary,
            ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
          ),
          readOnly: true,
          onTap: () async {
            await BaseSalesReportUtils.selectDateRange(context, provider);
          },
        );
      },
    );
  }

  Widget _buildDatePresetFilters(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        return Wrap(
          spacing: Sizes.width_8,
          runSpacing: Sizes.height_8,
          children: [
            _buildDatePresetButton(context, 'اليوم', () {
              final today = DateTime.now();
              provider.setDateRange(
                DateTimeRange(
                  start: DateTime(today.year, today.month, today.day),
                  end: today,
                ),
              );
              provider.fetchOrders();
            }),
            _buildDatePresetButton(context, 'هذا الأسبوع', () {
              final now = DateTime.now();
              DateTime firstDayOfWeek;
              if (now.weekday >= DateTime.friday) {
                firstDayOfWeek =
                    now.subtract(Duration(days: now.weekday - DateTime.friday));
              } else {
                firstDayOfWeek = now.subtract(
                    Duration(days: now.weekday + (7 - DateTime.friday)));
              }

              provider.setDateRange(
                DateTimeRange(
                  start: DateTime(firstDayOfWeek.year, firstDayOfWeek.month,
                      firstDayOfWeek.day),
                  end: now,
                ),
              );
              provider.fetchOrders();
            }),
            _buildDatePresetButton(context, 'هذا الشهر', () {
              final now = DateTime.now();
              provider.setDateRange(
                DateTimeRange(
                  start: DateTime(now.year, now.month, 1),
                  end: now,
                ),
              );
              provider.fetchOrders();
            }),
            _buildDatePresetButton(context, 'آخر 30 يوم', () {
              final now = DateTime.now();
              provider.setDateRange(
                DateTimeRange(
                  start: now.subtract(const Duration(days: 30)),
                  end: now,
                ),
              );
              provider.fetchOrders();
            }),
            _buildDatePresetButton(context, 'آخر 90 يوم', () {
              final now = DateTime.now();
              provider.setDateRange(
                DateTimeRange(
                  start: now.subtract(const Duration(days: 90)),
                  end: now,
                ),
              );
              provider.fetchOrders();
            }),
            _buildDatePresetButton(context, 'هذه السنة', () {
              final now = DateTime.now();
              provider.setDateRange(
                DateTimeRange(
                  start: DateTime(now.year, 1, 1),
                  end: now,
                ),
              );
              provider.fetchOrders();
            }),
          ],
        );
      },
    );
  }

  Widget _buildStatusFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'حالة الدفع',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        SizedBox(height: Sizes.height_8),
        SegmentedButton<String>(
          selected: {_selectedStatusFilter},
          onSelectionChanged: (value) {
            setState(() {
              _selectedStatusFilter = value.first;
            });
          },
          segments: [
            ButtonSegment<String>(
              value: 'all',
              label: Text('الكل'),
              icon: Icon(Icons.list_alt),
            ),
            ButtonSegment<String>(
              value: 'paid',
              label: Text('مسدد'),
              icon: Icon(Icons.check_circle),
            ),
            ButtonSegment<String>(
              value: 'unpaid',
              label: Text('غير مسدد'),
              icon: Icon(Icons.warning),
            ),
          ],
          style: SegmentedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchFilter(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        labelText: 'بحث عن طلب أو عميل',
        hintText: 'اسم العميل، رقم الطلب...',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
        prefixIcon: Icon(Icons.search),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
      ),
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
    );
  }

  Widget _buildSalesSummary(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        final totalSales = provider.filteredOrders.fold<double>(
          0.0,
          (total, order) => total + order.totalPrice,
        );

        final paidSales = provider.filteredOrders
            .where((order) => order.unpaidAmount == 0)
            .fold<double>(0.0, (total, order) => total + order.totalPrice);

        final unpaidSales = totalSales - paidSales;

        return SalesReportSummaryCard(
          totalSales: totalSales,
          paidSales: paidSales,
          unpaidSales: unpaidSales,
          ordersCount: provider.filteredOrders.length,
        );
      },
    );
  }

  Widget _buildDatePresetButton(
      BuildContext context, String label, VoidCallback onTap) {
    return BaseSalesReportUtils.buildDatePresetButton(context, label, onTap);
  }

  List<OrderModel> _getFilteredOrders(List<OrderModel> allOrders) {
    return allOrders.where((order) {
      bool matchesSearch = _searchQuery.isEmpty ||
          (order.id.toString().contains(_searchQuery) ||
              (order.name?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
                  false));

      bool matchesStatus = _selectedStatusFilter == 'all' ||
          (_selectedStatusFilter == 'paid' && order.unpaidAmount == 0) ||
          (_selectedStatusFilter == 'unpaid' && order.unpaidAmount > 0);

      return matchesSearch && matchesStatus;
    }).toList();
  }

  List<OrderModel> _getSortedAndPaginatedOrders(
      List<OrderModel> filteredOrders) {
    filteredOrders.sort((a, b) {
      if (_sortColumn == 'date') {
        return _sortAscending
            ? a.date.compareTo(b.date)
            : b.date.compareTo(a.date);
      } else if (_sortColumn == 'price') {
        return _sortAscending
            ? a.totalPrice.compareTo(b.totalPrice)
            : b.totalPrice.compareTo(a.totalPrice);
      } else if (_sortColumn == 'id') {
        return _sortAscending ? a.id.compareTo(b.id) : b.id.compareTo(a.id);
      }
      return 0;
    });

    int startIndex = _currentPage * _rowsPerPage;

    if (startIndex >= filteredOrders.length && filteredOrders.isNotEmpty) {
      _currentPage = (filteredOrders.length - 1) ~/ _rowsPerPage;
      startIndex = _currentPage * _rowsPerPage;
    }

    int endIndex = (startIndex + _rowsPerPage > filteredOrders.length)
        ? filteredOrders.length
        : startIndex + _rowsPerPage;

    return filteredOrders.sublist(startIndex, endIndex);
  }

  Widget _buildOrderList(BuildContext context) {
    return Consumer<SalesReportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return BaseSalesReportUtils.buildLoadingState(context);
        }

        if (provider.errorMessage.isNotEmpty) {
          return BaseSalesReportUtils.buildErrorState(context, provider);
        }

        if (provider.filteredOrders.isEmpty) {
          return BaseSalesReportUtils.buildEmptyState(context);
        }

        var filteredList = _getFilteredOrders(provider.filteredOrders);

        if (filteredList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 48,
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                ),
                SizedBox(height: 16),
                Text(
                  'لا توجد نتائج مطابقة للبحث',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.7),
                  ),
                ),
              ],
            ),
          );
        }

        var paginatedList = _getSortedAndPaginatedOrders(filteredList);

        return Column(
          children: [
            Expanded(
              child: _buildEnhancedDataTable(context, paginatedList),
            ),
            _buildPaginationControls(context, filteredList.length),
          ],
        );
      },
    );
  }

  Widget _buildPaginationControls(BuildContext context, int totalItems) {
    int totalPages = (totalItems / _rowsPerPage).ceil();
    bool canGoBack = _currentPage > 0;
    bool canGoForward = _currentPage < totalPages - 1;

    int startItem = _currentPage * _rowsPerPage + 1;
    int endItem = (_currentPage + 1) * _rowsPerPage;
    if (endItem > totalItems) endItem = totalItems;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'عرض $startItem-$endItem من $totalItems',
            style: TextStyle(
                color:
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.first_page),
                onPressed:
                    canGoBack ? () => setState(() => _currentPage = 0) : null,
                tooltip: 'الصفحة الأولى',
              ),
              IconButton(
                icon: Icon(Icons.navigate_before),
                onPressed:
                    canGoBack ? () => setState(() => _currentPage--) : null,
                tooltip: 'الصفحة السابقة',
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${_currentPage + 1} / $totalPages',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.navigate_next),
                onPressed:
                    canGoForward ? () => setState(() => _currentPage++) : null,
                tooltip: 'الصفحة التالية',
              ),
              IconButton(
                icon: Icon(Icons.last_page),
                onPressed: canGoForward
                    ? () => setState(() => _currentPage = totalPages - 1)
                    : null,
                tooltip: 'الصفحة الأخيرة',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDataTable(
      BuildContext context, List<OrderModel> orders) {
    return SingleChildScrollView(
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
            Theme.of(context).colorScheme.surfaceContainerHigh),
        dataRowMaxHeight: 60,
        columnSpacing: 20,
        horizontalMargin: 16,
        showCheckboxColumn: false,
        sortColumnIndex: _sortColumn == 'id'
            ? 0
            : (_sortColumn == 'date' ? 1 : (_sortColumn == 'price' ? 4 : null)),
        sortAscending: _sortAscending,
        columns: [
          DataColumn(
            label: Text('رقم الطلب'),
            onSort: (_, __) {
              setState(() {
                if (_sortColumn == 'id') {
                  _sortAscending = !_sortAscending;
                } else {
                  _sortColumn = 'id';
                  _sortAscending = true;
                }
              });
            },
          ),
          DataColumn(
            label: Text('التاريخ'),
            onSort: (_, __) {
              setState(() {
                if (_sortColumn == 'date') {
                  _sortAscending = !_sortAscending;
                } else {
                  _sortColumn = 'date';
                  _sortAscending = false;
                }
              });
            },
          ),
          DataColumn(label: Text('الزبون')),
          DataColumn(
            label: Text('المبلغ'),
            onSort: (_, __) {
              setState(() {
                if (_sortColumn == 'price') {
                  _sortAscending = !_sortAscending;
                } else {
                  _sortColumn = 'price';
                  _sortAscending = false;
                }
              });
            },
          ),
          DataColumn(label: Text('الحالة')),
          DataColumn(label: Text('خيارات')),
        ],
        rows: orders.map((order) => _buildDataRow(context, order)).toList(),
      ),
    );
  }

  DataRow _buildDataRow(BuildContext context, OrderModel order) {
    final isFullyPaid = order.unpaidAmount == 0;
    final formattedDate = DateFormat('yyyy-MM-dd – HH:mm').format(order.date);
    final theme = Theme.of(context);

    return DataRow(
      onSelectChanged: (_) =>
          BaseSalesReportUtils.navigateToOrderDetails(context, order),
      cells: [
        DataCell(
          Text(
            '#${order.id}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: 4),
              Text(formattedDate),
            ],
          ),
        ),
        DataCell(
          Text(
            order.name ?? 'غير معروف',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                numberFormatter.format(order.totalPrice),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              if (order.unpaidAmount > 0)
                Text(
                  'متبقي: ${numberFormatter.format(order.unpaidAmount)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_8,
              vertical: Sizes.paddingAll_5,
            ),
            decoration: BoxDecoration(
              color: isFullyPaid
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(Sizes.radius_16),
            ),
            child: Text(
              isFullyPaid ? 'مسدد' : 'غير مسدد',
              style: TextStyle(
                color: isFullyPaid ? Colors.green : Colors.red,
                fontSize: Sizes.textSize_12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.visibility, color: theme.colorScheme.primary),
                onPressed: () =>
                    BaseSalesReportUtils.navigateToOrderDetails(context, order),
                tooltip: 'عرض',
              ),
              // IconButton(
              //   icon: Icon(Icons.print, color: theme.colorScheme.secondary),
              //   onPressed: () {
              //     // TODO: Implement print functionality
              //     ScaffoldMessenger.of(context).showSnackBar(
              //       SnackBar(content: Text('طباعة الطلب رقم #${order.id}')),
              //     );
              //   },
              //   tooltip: 'طباعة',
              // ),
            ],
          ),
        ),
      ],
    );
  }
}
