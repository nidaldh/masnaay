import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mahaly/utils/date_formatter.dart';
import '../../models/reservation/reservation.dart';
import '../../utils/sizes.dart';

class ActiveReservationsTable extends StatelessWidget {
  final List<Reservation> reservations;
  final bool isLoading;

  const ActiveReservationsTable({
    super.key,
    required this.reservations,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (isLoading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (reservations.isEmpty) {
      return Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(
          child: Text(
            'لا توجد حجوزات نشطة لهذا المنتج',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Column(
            children: [
              _buildHeader(context, colorScheme, textTheme),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reservations.length,
                separatorBuilder: (context, index) =>
                    Divider(height: Sizes.height_2),
                itemBuilder: (context, index) => _buildReservationRow(
                  context,
                  reservations[index],
                  index,
                  textTheme,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: Sizes.height_12),
        Text(
          '* هذه الحجوزات قد تتعارض مع حجزك الجديد. يرجى التحقق من التواريخ.',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: Colors.red.shade700,
            fontSize: Sizes.textSize_12,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(
      BuildContext context, ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Sizes.radius_8),
          topRight: Radius.circular(Sizes.radius_8),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.horizontal_16,
        vertical: Sizes.vertical_12,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'العميل',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'الكمية',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'تاريخ البدء',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'تاريخ الإنتهاء',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'الحالة',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReservationRow(BuildContext context, Reservation reservation,
      int index, TextTheme textTheme) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.horizontal_16,
        vertical: Sizes.vertical_12,
      ),
      color: index % 2 == 0 ? Colors.white : Colors.grey.shade50,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              reservation.contactName,
              style: textTheme.bodyMedium,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${reservation.quantity}',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              dateFormatter.format(reservation.reservationStartDate),
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              dateFormatter.format(reservation.reservationEndDate),
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_8,
                vertical: Sizes.vertical_5,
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
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
