import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/reservation/reservation.dart';
import '../../models/reservation/reservation_status.dart';
import '../../providers/reservation_provider.dart';
import '../../utils/date_formatter.dart';
import '../../utils/number_formatter.dart';
import '../../utils/sizes.dart';
import '../../widgets/error_box.dart';
import '../../widgets/sales/date_dropdowns.dart';

class DesktopProductReservationsLayout extends StatelessWidget {
  final Function refreshReservations;
  final ReservationStatus? selectedStatus;
  final Function(ReservationStatus?) onStatusChanged;
  final int? startDay;
  final int? startMonth;
  final int? startYear;
  final int? endDay;
  final int? endMonth;
  final int? endYear;
  final Function(int?) onStartDayChanged;
  final Function(int?) onStartMonthChanged;
  final Function(int?) onStartYearChanged;
  final Function(int?) onEndDayChanged;
  final Function(int?) onEndMonthChanged;
  final Function(int?) onEndYearChanged;
  final VoidCallback onApplyFilters;
  final VoidCallback onResetFilters;
  final VoidCallback onClearProduct;

  const DesktopProductReservationsLayout({
    super.key,
    required this.refreshReservations,
    required this.selectedStatus,
    required this.onStatusChanged,
    required this.startDay,
    required this.startMonth,
    required this.startYear,
    required this.endDay,
    required this.endMonth,
    required this.endYear,
    required this.onStartDayChanged,
    required this.onStartMonthChanged,
    required this.onStartYearChanged,
    required this.onEndDayChanged,
    required this.onEndMonthChanged,
    required this.onEndYearChanged,
    required this.onApplyFilters,
    required this.onResetFilters,
    required this.onClearProduct,
  });

  @override
  Widget build(BuildContext context) {
    final reservationProvider = context.watch<ReservationProvider>();

    if (reservationProvider.isLoadingProductReservations &&
        reservationProvider.filteredProductReservations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    } else if (reservationProvider.productReservationsError != null) {
      return Center(
        child: ErrorBox(
          message: reservationProvider.productReservationsError!,
          onClose: () => refreshReservations(),
        ),
      );
    }

    final reservations = reservationProvider.filteredProductReservations;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side - Filter panel
          Card(
            elevation: 2,
            child: Container(
              width: Sizes.width_300,
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'تصفية الحجوزات',
                        style: TextStyle(
                          fontSize: Sizes.textSize_18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search, size: 18),
                        tooltip: 'تغيير المنتج',
                        onPressed: onClearProduct,
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_20),

                  // Status filter
                  Text(
                    'حالة الحجز',
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  Wrap(
                    spacing: Sizes.width_8,
                    children: ReservationStatus.allStatuses.map((status) {
                      final isSelected = selectedStatus == status;
                      return FilterChip(
                        label: Text(status.toDisplayString()),
                        selected: isSelected,
                        onSelected: (selected) {
                          onStatusChanged(selected ? status : null);
                        },
                        backgroundColor: Colors.grey[200],
                        selectedColor: status.getStatusColor(),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: Sizes.height_20),

                  // Date filters
                  DateDropdowns(
                    title: 'تاريخ البداية',
                    selectedDay: startDay,
                    selectedMonth: startMonth,
                    selectedYear: startYear,
                    onDayChanged: onStartDayChanged,
                    onMonthChanged: onStartMonthChanged,
                    onYearChanged: onStartYearChanged,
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

                  DateDropdowns(
                    title: 'تاريخ النهاية',
                    selectedDay: endDay,
                    selectedMonth: endMonth,
                    selectedYear: endYear,
                    onDayChanged: onEndDayChanged,
                    onMonthChanged: onEndMonthChanged,
                    onYearChanged: onEndYearChanged,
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

                  const Spacer(),

                  // Action buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onApplyFilters,
                      icon: const Icon(Icons.search),
                      label: const Text('تطبيق التصفية'),
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onResetFilters,
                      icon: const Icon(Icons.clear),
                      label: const Text('إعادة تعيين'),
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onClearProduct,
                      icon: const Icon(Icons.search),
                      label: const Text('تغيير المنتج'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                      ),
                    ),
                  ),

                  // Filter statistics
                  SizedBox(height: Sizes.height_16),
                  Text(
                    'إظهار ${reservations.length} حجوزات',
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

          // Right side - Reservations table
          Expanded(
            child: Card(
              elevation: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.all(Sizes.paddingAll_16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الحجوزات',
                          style: TextStyle(
                            fontSize: Sizes.textSize_18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => refreshReservations(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('تحديث'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Table or empty state
                  Expanded(
                    child: reservations.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.event_busy,
                                  size: Sizes.iconSize_80,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: Sizes.height_20),
                                Text(
                                  'لا توجد حجوزات لعرضها',
                                  style: TextStyle(
                                    fontSize: Sizes.textSize_22,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: Sizes.height_20),
                                ElevatedButton.icon(
                                  onPressed: onClearProduct,
                                  icon: const Icon(Icons.search),
                                  label: const Text('اختيار منتج آخر'),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columnSpacing: Sizes.width_20,
                                headingRowHeight: Sizes.height_50,
                                dataRowMinHeight: Sizes.height_60,
                                dataRowMaxHeight: Sizes.height_80,
                                columns: [
                                  DataColumn(
                                    label: Text('العميل',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  DataColumn(
                                    label: Text('الكمية',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    numeric: true,
                                  ),
                                  DataColumn(
                                    label: Text('من',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  DataColumn(
                                    label: Text('إلى',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  DataColumn(
                                    label: Text('السعر',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    numeric: true,
                                  ),
                                  DataColumn(
                                    label: Text('المبلغ غير المدفوع',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    numeric: true,
                                  ),
                                  DataColumn(
                                    label: Text('الحالة',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  DataColumn(
                                    label: Text('الإجراءات',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                                rows: reservations.map((reservation) {
                                  return DataRow(
                                    cells: [
                                      DataCell(Text(reservation.contactName)),
                                      DataCell(Text(
                                          reservation.quantity.toString())),
                                      DataCell(Text(dateFormatter.format(
                                          reservation.reservationStartDate))),
                                      DataCell(Text(dateFormatter.format(
                                          reservation.reservationEndDate))),
                                      DataCell(Text(numberFormatter
                                          .format(reservation.totalPrice))),
                                      DataCell(
                                        reservation.unpaidAmount > 0
                                            ? Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal:
                                                      Sizes.horizontal_8,
                                                  vertical: Sizes.vertical_2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.red
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          Sizes.radius_4),
                                                  border: Border.all(
                                                    color: Colors.red
                                                        .withOpacity(0.5),
                                                  ),
                                                ),
                                                child: Text(
                                                  numberFormatter.format(
                                                      reservation.unpaidAmount),
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              )
                                            : Text(numberFormatter.format(
                                                reservation.unpaidAmount)),
                                      ),
                                      DataCell(
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Sizes.horizontal_8,
                                            vertical: Sizes.vertical_5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: reservation.status
                                                .getStatusColor(),
                                            borderRadius: BorderRadius.circular(
                                                Sizes.radius_12),
                                          ),
                                          child: Text(
                                            reservation.status
                                                .toDisplayString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: Sizes.textSize_12,
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        IconButton(
                                          icon: Icon(Icons.visibility,
                                              size: Sizes.iconSize_20),
                                          tooltip: 'عرض التفاصيل',
                                          onPressed: () => context.push(
                                              '/reservations/${reservation.id}'),
                                        ),
                                      ),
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
          ),
        ],
      ),
    );
  }
}
