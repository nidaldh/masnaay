import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';
import '../../models/reservation/reservation.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/error_box.dart';
import '../../utils/sizes.dart';

class MobileReservationListLayout extends StatelessWidget {
  final Function refreshReservations;

  const MobileReservationListLayout({
    super.key,
    required this.refreshReservations,
  });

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
          onClose: () => refreshReservations(),
        ),
      );
    } else if (reservationProvider.reservations.isEmpty) {
      return _buildEmptyStateWidget(context);
    }

    return RefreshIndicator(
      onRefresh: () => reservationProvider.fetchReservations(),
      child: ListView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        itemCount: reservationProvider.reservations.length,
        itemBuilder: (context, index) {
          final reservation = reservationProvider.reservations[index];
          return _buildReservationCard(context, reservation);
        },
      ),
    );
  }

  Widget _buildEmptyStateWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today,
              size: Sizes.iconSize_65, color: Colors.grey),
          SizedBox(height: Sizes.height_16),
          Text(
            'لا توجد حجوزات لعرضها.',
            style: TextStyle(fontSize: Sizes.textSize_18, color: Colors.grey),
          ),
          SizedBox(height: Sizes.height_16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('إضافة حجز جديد'),
            onPressed: () => context.push('/reservations/add'),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationCard(BuildContext context, Reservation reservation) {
    final theme = Theme.of(context);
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
                      reservation.productName,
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
              SizedBox(height: Sizes.height_8),
              Row(
                children: [
                  Icon(Icons.person_outline, size: Sizes.iconSize_16),
                  SizedBox(width: Sizes.width_4),
                  Text(
                    reservation.contactName,
                    style: TextStyle(fontSize: Sizes.textSize_16),
                  ),
                ],
              ),
              SizedBox(height: Sizes.height_4),
              Row(
                children: [
                  Icon(Icons.shopping_basket_outlined, size: Sizes.iconSize_16),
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
                    'السعر: ${reservation.totalPrice}',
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
                            'غير مدفوع: ${reservation.unpaidAmount}',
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
