import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';
import '../../models/reservation/reservation.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/error_box.dart';
import '../../utils/sizes.dart';
import '../../widgets/sales/date_dropdowns.dart';

class DesktopReservationListLayout extends StatefulWidget {
  final Function refreshReservations;

  const DesktopReservationListLayout({
    super.key,
    required this.refreshReservations,
  });

  @override
  State<DesktopReservationListLayout> createState() =>
      _DesktopReservationListLayoutState();
}

class _DesktopReservationListLayoutState
    extends State<DesktopReservationListLayout> {
  // Filter state variables
  String _searchQuery = '';
  ReservationStatus? _selectedStatus;
  bool _showOnlyUnpaid = false;

  // Date filter variables
  int? _startDay;
  int? _startMonth;
  int? _startYear;
  int? _endDay;
  int? _endMonth;
  int? _endYear;
  final TextEditingController _searchController = TextEditingController();
  bool _sortAscending = true;
  int _sortColumnIndex = 0;

  // Pagination variables
  int _currentPage = 0;
  int _rowsPerPage = 10;
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  // Gets start date based on dropdown selections
  DateTime? get _startDateFilter {
    if (_startYear != null && _startMonth != null && _startDay != null) {
      return DateTime(_startYear!, _startMonth!, _startDay!);
    }
    return null;
  }

  // Gets end date based on dropdown selections
  DateTime? get _endDateFilter {
    if (_endYear != null && _endMonth != null && _endDay != null) {
      return DateTime(_endYear!, _endMonth!, _endDay!);
    }
    return null;
  }

  // Filter reservations based on the current filter settings
  List<Reservation> _filterReservations(List<Reservation> reservations) {
    return reservations.where((reservation) {
      // Apply text search filter
      final matchesSearch = _searchQuery.isEmpty ||
          reservation.productName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          reservation.contactName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      // Apply status filter
      final matchesStatus =
          _selectedStatus == null || reservation.status == _selectedStatus;

      // Apply date range filter
      final matchesStartDate = _startDateFilter == null ||
          !reservation.reservationEndDate.isBefore(_startDateFilter!);

      final matchesEndDate = _endDateFilter == null ||
          !reservation.reservationStartDate.isAfter(_endDateFilter!);

      // Apply unpaid filter
      final matchesUnpaidFilter =
          !_showOnlyUnpaid || reservation.unpaidAmount > 0;

      return matchesSearch &&
          matchesStatus &&
          matchesStartDate &&
          matchesEndDate &&
          matchesUnpaidFilter;
    }).toList();
  }

  // Sort reservations based on the current sort settings
  List<Reservation> _sortReservations(List<Reservation> reservations) {
    if (_sortColumnIndex == 0) {
      // Product name
      reservations.sort((a, b) => _sortAscending
          ? a.productName.compareTo(b.productName)
          : b.productName.compareTo(a.productName));
    } else if (_sortColumnIndex == 1) {
      // Customer name
      reservations.sort((a, b) => _sortAscending
          ? a.contactName.compareTo(b.contactName)
          : b.contactName.compareTo(a.contactName));
    } else if (_sortColumnIndex == 2) {
      // Quantity
      reservations.sort((a, b) => _sortAscending
          ? a.quantity.compareTo(b.quantity)
          : b.quantity.compareTo(a.quantity));
    } else if (_sortColumnIndex == 3) {
      // Start date
      reservations.sort((a, b) => _sortAscending
          ? a.reservationStartDate.compareTo(b.reservationStartDate)
          : b.reservationStartDate.compareTo(a.reservationStartDate));
    } else if (_sortColumnIndex == 4) {
      // End date
      reservations.sort((a, b) => _sortAscending
          ? a.reservationEndDate.compareTo(b.reservationEndDate)
          : b.reservationEndDate.compareTo(a.reservationEndDate));
    } else if (_sortColumnIndex == 5) {
      // Price
      reservations.sort((a, b) => _sortAscending
          ? a.totalPrice.compareTo(b.totalPrice)
          : b.totalPrice.compareTo(a.totalPrice));
    } else if (_sortColumnIndex == 6) {
      // Unpaid amount
      reservations.sort((a, b) => _sortAscending
          ? a.unpaidAmount.compareTo(b.unpaidAmount)
          : b.unpaidAmount.compareTo(a.unpaidAmount));
    }

    return reservations;
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _startDay = null;
      _startMonth = null;
      _startYear = null;
      _endDay = null;
      _endMonth = null;
      _endYear = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reservationProvider = context.watch<ReservationProvider>();

    if (reservationProvider.isLoadingList &&
        reservationProvider.reservations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    } else if (reservationProvider.listError != null) {
      return Center(
        child: ErrorBox(
          message: reservationProvider.listError!,
          onClose: () => widget.refreshReservations(),
        ),
      );
    } else if (reservationProvider.reservations.isEmpty) {
      return _buildEmptyStateWidget(context);
    }

    // Filter and sort the reservations
    final filteredReservations = _sortReservations(
        _filterReservations(reservationProvider.reservations));

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'قائمة الحجوزات',
                style: TextStyle(
                  fontSize: Sizes.textSize_24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة حجز جديد'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: Sizes.vertical_12,
                        horizontal: Sizes.horizontal_16,
                      ),
                    ),
                    onPressed: () => context.push('/reservations/add'),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: Sizes.height_16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter Panel
                Card(
                  elevation: 2,
                  child: Container(
                    width: Sizes.width_300,
                    padding: EdgeInsets.all(Sizes.paddingAll_16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تصفية الحجوزات',
                          style: TextStyle(
                            fontSize: Sizes.textSize_18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'يمكنك استخدام عدة معايير للتصفية في وقت واحد',
                          style: TextStyle(
                            fontSize: Sizes.textSize_12,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: Sizes.height_20),

                        // Search field
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            labelText: 'البحث',
                            hintText: 'اسم المنتج أو العميل',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(Sizes.radius_8),
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'ابحث عن طريق اسم المنتج أو اسم العميل',
                          style: TextStyle(
                            fontSize: Sizes.textSize_12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: Sizes.height_20),

                        // Status filter
                        Text(
                          'الحالة',
                          style: TextStyle(
                            fontSize: Sizes.textSize_16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Wrap(
                          spacing: Sizes.width_8,
                          children: ReservationStatus.allStatuses.map((status) {
                            final isSelected = _selectedStatus == status;
                            return FilterChip(
                              label: Text(status.toDisplayString()),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedStatus = selected ? status : null;
                                });
                              },
                              backgroundColor: Colors.grey[200],
                              selectedColor: status.getStatusColor(),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'اضغط على حالة للتصفية، اضغط مرة أخرى لإلغاء التصفية',
                          style: TextStyle(
                            fontSize: Sizes.textSize_12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: Sizes.height_20),

                        // Start date filter using DateDropdowns
                        DateDropdowns(
                          title: 'تاريخ البداية',
                          selectedDay: _startDay,
                          selectedMonth: _startMonth,
                          selectedYear: _startYear,
                          onDayChanged: (day) {
                            setState(() {
                              _startDay = day;
                            });
                          },
                          onMonthChanged: (month) {
                            setState(() {
                              _startMonth = month;
                              // Adjust day if it exceeds days in the selected month
                              if (_startDay != null && _startYear != null) {
                                final daysInMonth = DateDropdowns.daysInMonth(
                                    _startYear, month);
                                if (_startDay! > daysInMonth) {
                                  _startDay = daysInMonth;
                                }
                              }
                            });
                          },
                          onYearChanged: (year) {
                            setState(() {
                              _startYear = year;
                              // Adjust day for leap years
                              if (_startDay != null &&
                                  _startMonth == 2 &&
                                  _startDay! > 28) {
                                final daysInMonth = DateDropdowns.daysInMonth(
                                    year, _startMonth);
                                if (_startDay! > daysInMonth) {
                                  _startDay = daysInMonth;
                                }
                              }
                            });
                          },
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'تصفية الحجوزات التي تنتهي بعد هذا التاريخ',
                          style: TextStyle(
                            fontSize: Sizes.textSize_12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        SizedBox(height: Sizes.height_16),

                        // End date filter using DateDropdowns
                        DateDropdowns(
                          title: 'تاريخ النهاية',
                          selectedDay: _endDay,
                          selectedMonth: _endMonth,
                          selectedYear: _endYear,
                          onDayChanged: (day) {
                            setState(() {
                              _endDay = day;
                            });
                          },
                          onMonthChanged: (month) {
                            setState(() {
                              _endMonth = month;
                              // Adjust day if it exceeds days in the selected month
                              if (_endDay != null && _endYear != null) {
                                final daysInMonth =
                                    DateDropdowns.daysInMonth(_endYear, month);
                                if (_endDay! > daysInMonth) {
                                  _endDay = daysInMonth;
                                }
                              }
                            });
                          },
                          onYearChanged: (year) {
                            setState(() {
                              _endYear = year;
                              // Adjust day for leap years
                              if (_endDay != null &&
                                  _endMonth == 2 &&
                                  _endDay! > 28) {
                                final daysInMonth =
                                    DateDropdowns.daysInMonth(year, _endMonth);
                                if (_endDay! > daysInMonth) {
                                  _endDay = daysInMonth;
                                }
                              }
                            });
                          },
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'تصفية الحجوزات التي تبدأ قبل هذا التاريخ',
                          style: TextStyle(
                            fontSize: Sizes.textSize_12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        SizedBox(height: Sizes.height_20),

                        // Unpaid filter
                        Row(
                          children: [
                            Checkbox(
                              value: _showOnlyUnpaid,
                              onChanged: (value) {
                                setState(() {
                                  _showOnlyUnpaid = value ?? false;
                                });
                              },
                            ),
                            SizedBox(width: Sizes.width_8),
                            Expanded(
                              child: Text(
                                'إظهار الحجوزات التي لم تدفع بالكامل فقط',
                                style: TextStyle(
                                  fontSize: Sizes.textSize_14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        // Reset filters button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.clear),
                            label: const Text('إعادة تعيين التصفية'),
                            onPressed: _resetFilters,
                          ),
                        ),

                        // Filter statistics
                        SizedBox(height: Sizes.height_16),
                        Text(
                          'إظهار ${filteredReservations.length} من ${reservationProvider.reservations.length} حجوزات',
                          style: TextStyle(
                            fontSize: Sizes.textSize_14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: Sizes.width_16),

                // Reservations Table
                Expanded(
                  child: Card(
                    elevation: 2,
                    child:
                        _buildReservationsTable(context, filteredReservations),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today,
              size: Sizes.iconSize_80, color: Colors.grey),
          SizedBox(height: Sizes.height_20),
          Text(
            'لا توجد حجوزات لعرضها.',
            style: TextStyle(fontSize: Sizes.textSize_22, color: Colors.grey),
          ),
          SizedBox(height: Sizes.height_24),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('إضافة حجز جديد'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                  vertical: Sizes.vertical_12, horizontal: Sizes.horizontal_16),
            ),
            onPressed: () => context.push('/reservations/add'),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationsTable(
      BuildContext context, List<Reservation> reservations) {
    // Calculate pagination values
    final int totalItems = reservations.length;
    final int totalPages = (totalItems / _rowsPerPage).ceil();
    final int startIndex = _currentPage * _rowsPerPage;
    final int endIndex = (startIndex + _rowsPerPage > totalItems)
        ? totalItems
        : startIndex + _rowsPerPage;

    // Get current page items
    final currentPageItems = reservations.sublist(startIndex,
        endIndex > reservations.length ? reservations.length : endIndex);

    return Column(
      children: [
        // Table header with refresh action
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(10),
            borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'قائمة الحجوزات',
                style: TextStyle(
                  fontSize: Sizes.textSize_18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'تحديث',
                onPressed: () => widget.refreshReservations(),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Table content
        Expanded(
          child: Column(
            children: [
              // Table Header
              Row(
                children: _buildTableHeaders(),
              ),

              // Table Body
              Expanded(
                child: SingleChildScrollView(
                  controller: _verticalScrollController,
                  child: SizedBox(
                    width: double.infinity,
                    child: Table(
                      columnWidths: _getColumnWidths(),
                      border: TableBorder(
                        horizontalInside: BorderSide(color: Colors.grey[300]!),
                        verticalInside: BorderSide(color: Colors.grey[300]!),
                      ),
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      children: currentPageItems.map((reservation) {
                        return TableRow(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(color: Colors.grey[300]!),
                            ),
                          ),
                          children: [
                            _buildTableCell(Text(
                              reservation.productName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            )),
                            _buildTableCell(Text(
                              reservation.contactName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            )),
                            _buildTableCell(Text('${reservation.quantity}')),
                            _buildTableCell(Text(dateFormatter
                                .format(reservation.reservationStartDate))),
                            _buildTableCell(Text(dateFormatter
                                .format(reservation.reservationEndDate))),
                            _buildTableCell(Text(numberFormatter
                                .format(reservation.totalPrice))),
                            _buildTableCell(reservation.unpaidAmount > 0
                                ? Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: Sizes.horizontal_8,
                                      vertical: Sizes.vertical_2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius:
                                          BorderRadius.circular(Sizes.radius_4),
                                      border: Border.all(
                                        color: Colors.red.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Text(
                                      numberFormatter
                                          .format(reservation.unpaidAmount),
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : Text(numberFormatter
                                    .format(reservation.unpaidAmount))),
                            _buildTableCell(Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Sizes.horizontal_8,
                                vertical: Sizes.vertical_4,
                              ),
                              decoration: BoxDecoration(
                                color: reservation.status.getStatusColor(),
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_12),
                              ),
                              child: Text(
                                reservation.status.toDisplayString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: Sizes.textSize_12,
                                ),
                              ),
                            )),
                            _buildTableCell(Center(
                              child: IconButton(
                                icon: Icon(Icons.visibility,
                                    size: Sizes.iconSize_20),
                                tooltip: 'عرض التفاصيل',
                                onPressed: () => context
                                    .push('/reservations/${reservation.id}'),
                              ),
                            )),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Table footer with statistics
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingAll_16,
            vertical: Sizes.paddingAll_12,
          ),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('عدد الحجوزات: ${reservations.length}',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(width: Sizes.width_16),
                if (reservations.isNotEmpty) ...[
                  Text('|'),
                  SizedBox(width: Sizes.width_16),
                  Text(
                    'إجمالي القيمة: ${numberFormatter.format(_calculateTotalValue(reservations))}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                  SizedBox(width: Sizes.width_16),
                  Text('|'),
                  SizedBox(width: Sizes.width_16),
                  Text(
                    'إجمالي غير المدفوع: ${numberFormatter.format(_calculateTotalUnpaid(reservations))}',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Pagination controls
        _buildPaginationControls(totalPages),
      ],
    );
  }

  List<Widget> _buildTableHeaders() {
    return [
      _buildHeaderCell('المنتج', null, true, 0),
      _buildHeaderCell('العميل', null, true, 1),
      _buildHeaderCell('الكمية', null, true, 2),
      _buildHeaderCell('من', null, true, 3),
      _buildHeaderCell('إلى', null, true, 4),
      _buildHeaderCell('السعر', null, true, 5),
      _buildHeaderCell('المبلغ غير المدفوع', null, true, 6),
      _buildHeaderCell('الحالة', null, false, -1),
      _buildHeaderCell('الإجراءات', null, false, -1),
    ];
  }

  Map<int, TableColumnWidth> _getColumnWidths() {
    return {
      0: FlexColumnWidth(2),     // Product name (wider)
      1: FlexColumnWidth(2),     // Customer name (wider)
      2: FlexColumnWidth(1),     // Quantity
      3: FlexColumnWidth(1.5),   // Start date
      4: FlexColumnWidth(1.5),   // End date
      5: FlexColumnWidth(1.5),   // Price
      6: FlexColumnWidth(1.5),   // Unpaid amount
      7: FlexColumnWidth(1.5),   // Status
      8: FlexColumnWidth(1),     // Actions
    };
  }

  Widget _buildHeaderCell(String title, double? width, bool sortable, int columnIndex) {
    return Expanded(
      flex: _getColumnFlexFactor(columnIndex),
      child: Container(
        height: Sizes.height_56,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          border: Border(
            right: BorderSide(color: Colors.grey[300]!),
            bottom: BorderSide(color: Colors.grey[300]!),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_8),
          child: sortable
              ? _buildSortableHeader(title, columnIndex)
              : Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
        ),
      ),
    );
  }

  int _getColumnFlexFactor(int columnIndex) {
    // Get the flex factor based on the column index to match table widths
    final columnWidth = _getColumnWidths()[columnIndex];
    if (columnWidth is FlexColumnWidth) {
      return (columnWidth.value * 10).toInt(); // Multiply by 10 to avoid decimal flex values
    }
    // Default flex value if something goes wrong
    return 10;
  }

  Widget _buildSortableHeader(String title, int columnIndex) {
    final isSorted = _sortColumnIndex == columnIndex;
    final isAscending = _sortAscending;

    return InkWell(
      onTap: () {
        setState(() {
          if (_sortColumnIndex == columnIndex) {
            _sortAscending = !_sortAscending;
          } else {
            _sortColumnIndex = columnIndex;
            _sortAscending = true;
          }
        });
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isSorted)
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: Sizes.size_15,
              color: Colors.blue,
            ),
        ],
      ),
    );
  }

  // Helper method to calculate total value
  num _calculateTotalValue(List<Reservation> reservations) {
    return reservations.fold(0, (sum, res) => sum + res.totalPrice);
  }

  // Helper method to calculate total unpaid amount
  num _calculateTotalUnpaid(List<Reservation> reservations) {
    return reservations.fold(0, (sum, res) => sum + res.unpaidAmount);
  }

  Widget _buildTableCell(Widget child) {
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.vertical_12,
          horizontal: Sizes.horizontal_8,
        ),
        child: child,
      ),
    );
  }

  Widget _buildPaginationControls(int totalPages) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_8,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text('عدد العناصر في الصفحة: '),
              DropdownButton<int>(
                value: _rowsPerPage,
                items: [10, 25, 50, 100].map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value'),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      _rowsPerPage = newValue;
                      _currentPage = 0; // Reset to first page
                    });
                  }
                },
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.first_page),
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage = 0)
                    : null,
              ),
              IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: _currentPage > 0
                    ? () => setState(() => _currentPage--)
                    : null,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                child: Text(
                  'صفحة ${_currentPage + 1} من $totalPages',
                  style: TextStyle(fontSize: Sizes.textSize_14),
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right),
                onPressed: _currentPage < totalPages - 1
                    ? () => setState(() => _currentPage++)
                    : null,
              ),
              IconButton(
                icon: Icon(Icons.last_page),
                onPressed: _currentPage < totalPages - 1
                    ? () => setState(() => _currentPage = totalPages - 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
