import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/reservation_provider.dart';
import '../../models/reservation/reservation.dart';
import '../../models/reservation/reservation_status.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/error_box.dart';
import '../../utils/sizes.dart';
import '../../widgets/sales/date_dropdowns.dart';
import '../../widgets/empty_state_widget.dart';
import '../../utils/reservation_list_utils.dart';

class DesktopReservationListLayout extends StatefulWidget {
  final Function refreshReservations;

  const DesktopReservationListLayout(
      {super.key, required this.refreshReservations});

  @override
  State<DesktopReservationListLayout> createState() =>
      _DesktopReservationListLayoutState();
}

class _DesktopReservationListLayoutState
    extends State<DesktopReservationListLayout> {
  String _searchQuery = '';
  ReservationStatus? _selectedStatus;
  bool _showOnlyUnpaid = false;
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _searchController = TextEditingController();
  bool _sortAscending = true;
  int _sortColumnIndex = 0;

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

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
      _startDate = null;
      _endDate = null;
      _showOnlyUnpaid = false;
      _searchController.clear();
      _currentPage = 0; // Reset to first page
    });
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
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
    } else if (reservationProvider.reservations.isEmpty &&
        _searchQuery.isEmpty &&
        _selectedStatus == null &&
        _startDate == null &&
        _endDate == null &&
        !_showOnlyUnpaid) {
      return EmptyStateWidget(
        messageKey: "noReservationsToDisplay",
        buttonTextKey: "addNewReservationAction",
        navigationPath: '/reservations/add',
        iconData: Icons.calendar_today,
        iconSize: Sizes.iconSize_80,
        fontSize: Sizes.textSize_22,
      );
    }

    final filteredList = ReservationListUtils.filterReservations(
      reservations: reservationProvider.reservations,
      searchQuery: _searchQuery,
      selectedStatus: _selectedStatus,
      startDate: _startDate,
      endDate: _endDate,
      showOnlyUnpaid: _showOnlyUnpaid,
    );

    final sortedAndFilteredList = ReservationListUtils.sortReservations(
      reservations: filteredList,
      sortColumnIndex: _sortColumnIndex,
      sortAscending: _sortAscending,
    );

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'reservationsListTitle'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: Text('addNewReservationAction'.tr()),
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
          SizedBox(height: Sizes.height_16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterPanel(context),
                SizedBox(width: Sizes.width_16),
                Expanded(
                  child:
                      _buildReservationsTable(context, sortedAndFilteredList),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPanel(BuildContext context) {
    return Card(
      elevation: 2,
      child: Container(
        width: Sizes.width_300,
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'filterReservationsTitle'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                'filterCriteriaHint'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: Sizes.height_20),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'search'.tr(),
                  hintText: 'searchHintProductOrCustomer'.tr(),
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _currentPage = 0;
                  });
                },
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                'searchHelperTextProductCustomer'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: Sizes.height_20),
              Text(
                'statusFilterTitle'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Sizes.height_8),
              Wrap(
                spacing: Sizes.width_8,
                runSpacing: Sizes.height_8,
                children: ReservationStatus.allStatuses.map((status) {
                  final isSelected = _selectedStatus == status;
                  return ChoiceChip(
                    label: Text(status.code.tr()),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = selected ? status : null;
                        _currentPage = 0;
                      });
                    },
                  );
                }).toList(),
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                'filterByStatusHint'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: Sizes.height_20),
              Text(
                'dateRangeFilterTitle'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Sizes.height_8),
              DateDropdowns(
                title: 'columnStartDate'.tr(),
                selectedDate: _startDate,
                onDateChanged: (date) {
                  setState(() {
                    _startDate = date;
                    _currentPage = 0;
                  });
                },
              ),
              SizedBox(height: Sizes.height_12),
              DateDropdowns(
                title: 'columnEndDate'.tr(),
                selectedDate: _endDate,
                onDateChanged: (date) {
                  setState(() {
                    _endDate = date;
                    _currentPage = 0;
                  });
                },
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                'filterByDateHint'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: Sizes.height_20),
              Row(
                children: [
                  Checkbox(
                    value: _showOnlyUnpaid,
                    onChanged: (value) {
                      setState(() {
                        _showOnlyUnpaid = value ?? false;
                        _currentPage = 0;
                      });
                    },
                  ),
                  Text('unpaidOnlyFilterLabel'.tr()),
                ],
              ),
              SizedBox(height: Sizes.height_20),
              Center(
                child: ElevatedButton(
                  onPressed: _resetFilters,
                  child: Text('resetFiltersButton'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReservationsTable(
      BuildContext context, List<Reservation> reservations) {
    final int totalItems = reservations.length;
    final int totalPages = (totalItems / _rowsPerPage).ceil();
    final int startIndex = _currentPage * _rowsPerPage;
    final int endIndex = (startIndex + _rowsPerPage > totalItems)
        ? totalItems
        : startIndex + _rowsPerPage;

    final List<Reservation> currentPageItems =
        (reservations.isNotEmpty && startIndex < endIndex)
            ? reservations.sublist(startIndex, endIndex)
            : [];

    if (reservations.isNotEmpty &&
        currentPageItems.isEmpty &&
        _currentPage > 0) {
      // If current page is out of bounds after filtering, reset to last valid page
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Check if the widget is still in the tree
          setState(() {
            _currentPage = totalPages > 0 ? totalPages - 1 : 0;
          });
        }
      });
    }

    if (reservations.isEmpty &&
        (_searchQuery.isNotEmpty ||
            _selectedStatus != null ||
            _startDate != null ||
            _endDate != null ||
            _showOnlyUnpaid)) {
      return EmptyStateWidget(
        messageKey: "noReservationsFoundAfterFilter",
        buttonTextKey: "resetFiltersButton",
        navigationPath: '',
        // No navigation, button will call _resetFilters
        // Pass the reset function
        iconData: Icons.filter_list_off,
        iconSize: Sizes.iconSize_65,
        fontSize: Sizes.textSize_18,
      );
    }

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(10),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${'reservations'.tr()} (${reservations.length})'),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'refresh'.tr(),
                onPressed: () => widget.refreshReservations(),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Scrollbar(
            controller: _verticalScrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _verticalScrollController,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    width: constraints.maxWidth,
                    child: DataTable(
                      sortAscending: _sortAscending,
                      sortColumnIndex: _sortColumnIndex,
                      dataRowMinHeight: 60,
                      dataRowMaxHeight: 65,
                      headingRowColor: MaterialStateColor.resolveWith(
                        (states) =>
                            Theme.of(context).primaryColor.withOpacity(0.15),
                      ),
                      horizontalMargin: 16,
                      columnSpacing: 24,
                      dividerThickness: 1,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          width: 1,
                          color: Colors.grey.withOpacity(0.2),
                        ),
                      ),
                      columns: ReservationListUtils.getTableColumns(
                        onSort: _onSort,
                        sortColumnIndex: _sortColumnIndex,
                        sortAscending: _sortAscending,
                      ),
                      rows: currentPageItems.map((reservation) {
                        return DataRow(
                          color: MaterialStateProperty.resolveWith<Color?>(
                            (Set<MaterialState> states) {
                              if (states.contains(MaterialState.selected)) {
                                return Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(0.08);
                              }
                              return null; // Use default value for other states
                            },
                          ),
                          cells: [
                            DataCell(Text(
                              reservation.productName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            )),
                            DataCell(Text(reservation.contactName)),
                            DataCell(
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Sizes.horizontal_8,
                                    vertical: Sizes.vertical_4),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  reservation.quantity.toString(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            DataCell(Text(dateFormatter
                                .format(reservation.reservationStartDate))),
                            DataCell(Text(dateFormatter
                                .format(reservation.reservationEndDate))),
                            DataCell(Text(
                              reservation.totalPrice.toStringAsFixed(2),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            )),
                            DataCell(
                              reservation.unpaidAmount > 0
                                  ? Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Sizes.horizontal_8,
                                        vertical: Sizes.vertical_4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(
                                            Sizes.radius_8),
                                      ),
                                      child: Text(
                                        reservation.unpaidAmount
                                            .toStringAsFixed(2),
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      reservation.unpaidAmount
                                          .toStringAsFixed(2),
                                      style: TextStyle(
                                          color: Colors.green.shade700),
                                    ),
                            ),
                            DataCell(
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: Sizes.horizontal_8,
                                      vertical: Sizes.vertical_4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: reservation.status
                                          .getStatusColor()
                                          .withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(
                                          Sizes.radius_12),
                                    ),
                                    child: Text(
                                      reservation.status.toDisplayString(),
                                      style: TextStyle(
                                        color:
                                            reservation.status.getStatusColor(),
                                        fontWeight: FontWeight.bold,
                                        fontSize: Sizes.textSize_12,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: Sizes.width_8),
                                  IconButton(
                                    icon: Icon(Icons.visibility,
                                        size: Sizes.iconSize_20),
                                    tooltip: 'viewReservationDetails'.tr(),
                                    onPressed: () => context.push(
                                        '/reservations/${reservation.id}'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        _buildPaginationControls(totalPages, totalItems),
      ],
    );
  }

  Widget _buildPaginationControls(int totalPages, int totalItems) {
    if (totalItems == 0 &&
        !(_searchQuery.isNotEmpty ||
            _selectedStatus != null ||
            _startDate != null ||
            _endDate != null ||
            _showOnlyUnpaid)) {
      return const SizedBox.shrink();
    }
    // Show pagination even if current page has no items due to filtering, but not if the initial list is empty.
    if (totalItems == 0 &&
        (_searchQuery.isNotEmpty ||
            _selectedStatus != null ||
            _startDate != null ||
            _endDate != null ||
            _showOnlyUnpaid)) {
      // Optionally, show a simplified pagination or a message,
      // for now, let's keep it consistent or hide if no items and filters are active.
      // return SizedBox.shrink(); // Or a custom message
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${'rowsPerPageLabel'.tr()} ',
            style: TextStyle(fontSize: Sizes.textSize_14),
          ),
          SizedBox(width: Sizes.width_8),
          SizedBox(
            width: Sizes.width_80,
            child: DropdownButton<int>(
              isDense: true,
              value: _rowsPerPage,
              items: [5, 10, 20, 50, 100].map((value) {
                return DropdownMenuItem<int>(
                  value: value,
                  child: Text(value.toString()),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _rowsPerPage = value;
                    _currentPage = 0; // Reset to first page
                  });
                }
              },
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.first_page),
            tooltip: 'first_page'.tr(), // Assuming you have this key
            onPressed: _currentPage > 0
                ? () {
                    setState(() {
                      _currentPage = 0;
                    });
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: 'previous_page'.tr(), // Assuming you have this key
            onPressed: _currentPage > 0
                ? () {
                    setState(() {
                      _currentPage--;
                    });
                  }
                : null,
          ),
          Text(
            'pageIndicatorOutOf'.tr(namedArgs: {
              'currentPage':
                  (totalPages == 0 ? 0 : _currentPage + 1).toString(),
              'totalPages': (totalPages == 0 ? 0 : totalPages).toString()
            }),
            style: TextStyle(fontSize: Sizes.textSize_14),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'next_page'.tr(), // Assuming you have this key
            onPressed: _currentPage < totalPages - 1
                ? () {
                    setState(() {
                      _currentPage++;
                    });
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.last_page),
            tooltip: 'last_page'.tr(), // Assuming you have this key
            onPressed: _currentPage < totalPages - 1
                ? () {
                    setState(() {
                      _currentPage = totalPages - 1;
                    });
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
