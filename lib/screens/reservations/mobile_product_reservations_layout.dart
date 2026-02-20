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

class MobileProductReservationsLayout extends StatelessWidget {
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

  const MobileProductReservationsLayout({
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

    return Column(
      children: [
        _buildFilterSection(context),
        Expanded(
          child: reservations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_busy,
                        size: Sizes.iconSize_65,
                        color: Colors.grey,
                      ),
                      SizedBox(height: Sizes.height_16),
                      Text(
                        'لا توجد حجوزات لعرضها',
                        style: TextStyle(
                          fontSize: Sizes.textSize_18,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: Sizes.height_16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.search),
                        label: const Text('اختيار منتج آخر'),
                        onPressed: onClearProduct,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => refreshReservations(),
                  child: ListView.builder(
                    padding: EdgeInsets.all(Sizes.paddingAll_8),
                    itemCount: reservations.length,
                    itemBuilder: (context, index) {
                      final reservation = reservations[index];
                      return _buildReservationCard(context, reservation);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.all(Sizes.paddingAll_8),
      child: ExpansionTile(
        title: const Text('تصفية الحجوزات'),
        leading: const Icon(Icons.filter_list),
        children: [
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'حالة الحجز',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.search, size: 16),
                      label: const Text('تغيير المنتج'),
                      onPressed: onClearProduct,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.horizontal_8,
                          vertical: Sizes.vertical_4,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationCard(BuildContext context, Reservation reservation) {
    final hasUnpaidAmount = reservation.unpaidAmount > 0;

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: Sizes.height_4, horizontal: 0),
      child: InkWell(
        onTap: () => context.push('/reservations/${reservation.id}'),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      reservation.contactName,
                      style: TextStyle(
                        fontSize: Sizes.textSize_18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_8,
                      vertical: Sizes.vertical_6,
                    ),
                    decoration: BoxDecoration(
                      color: reservation.status.getStatusColor(),
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                    ),
                    child: Text(
                      reservation.status.toDisplayString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Sizes.textSize_12,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_4),
              Row(
                children: [
                  Icon(Icons.shopping_cart, size: Sizes.iconSize_16),
                  SizedBox(width: Sizes.width_4),
                  Text(
                    'الكمية: ${reservation.quantity}',
                    style: TextStyle(fontSize: Sizes.textSize_16),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: Sizes.iconSize_16),
                      SizedBox(width: Sizes.width_4),
                      Text(
                        'من: ${dateFormatter.format(reservation.reservationStartDate)}',
                        style: TextStyle(
                          fontSize: Sizes.textSize_14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: Sizes.iconSize_16),
                      SizedBox(width: Sizes.width_4),
                      Text(
                        'إلى: ${dateFormatter.format(reservation.reservationEndDate)}',
                        style: TextStyle(
                          fontSize: Sizes.textSize_14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'السعر: ${numberFormatter.format(reservation.totalPrice)}',
                    style: TextStyle(
                      fontSize: Sizes.textSize_16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (hasUnpaidAmount)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.horizontal_8,
                        vertical: Sizes.vertical_4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(Sizes.radius_8),
                        border: Border.all(
                          color: Colors.red.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: Sizes.iconSize_16,
                            color: Colors.red,
                          ),
                          SizedBox(width: Sizes.width_4),
                          Text(
                            'غير مدفوع: ${numberFormatter.format(reservation.unpaidAmount)}',
                            style: TextStyle(
                              fontSize: Sizes.textSize_14,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
