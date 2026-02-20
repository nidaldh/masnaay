import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/utils/number_formatter.dart';
import '../../models/reservation/reservation_detail.dart';
import '../../utils/date_formatter.dart';
import '../../utils/sizes.dart';

class DesktopReservationDetailLayout extends StatelessWidget {
  final ReservationDetail? reservation;
  final Function(BuildContext, ReservationDetail) confirmCancellation;
  final Function(BuildContext, ReservationDetail) showStatusChangeDialog;
  final Function(String) getStatusColor;
  final String? detailError;
  final Function refreshDetails;
  final bool isLoading;

  const DesktopReservationDetailLayout({
    super.key,
    required this.reservation,
    required this.confirmCancellation,
    required this.getStatusColor,
    required this.detailError,
    required this.refreshDetails,
    required this.isLoading,
    required this.showStatusChangeDialog,
  });

  @override
  Widget build(BuildContext context) {
    if (reservation == null) {
      return const Center(
        child: Text('لم يتم العثور على تفاصيل الحجز.'),
      );
    }

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side - Main details
          Expanded(
            flex: 3,
            child: ListView(
              children: [
                _buildHeaderSection(context, reservation!),
                SizedBox(height: Sizes.height_20),
                _buildContactSection(reservation!),
                SizedBox(height: Sizes.height_20),
                _buildReservationDetails(reservation!),
                SizedBox(height: Sizes.height_20),
                if (reservation!.notes != null &&
                    reservation!.notes!.isNotEmpty) ...[
                  _buildNotesSection(reservation!),
                ],
              ],
            ),
          ),

          SizedBox(width: Sizes.width_24),

          // Right side - History and actions
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Action buttons
                _buildActionButtons(context, reservation!),

                SizedBox(height: Sizes.height_20),

                // History section
                Expanded(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سجل التغييرات',
                            style: TextStyle(
                              fontSize: Sizes.textSize_20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: Sizes.height_16),
                          Expanded(
                            child: reservation!.history.isEmpty
                                ? Center(
                                    child: Text(
                                      'لا يوجد سجل تغييرات.',
                                      style: TextStyle(
                                        fontSize: Sizes.textSize_16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: reservation!.history.length,
                                    separatorBuilder: (context, index) =>
                                        Divider(height: Sizes.height_20),
                                    itemBuilder: (context, index) {
                                      final history =
                                          reservation!.history[index];
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.history,
                                                  size: Sizes.iconSize_20,
                                                  color: Colors.blue),
                                              SizedBox(width: Sizes.width_8),
                                              Expanded(
                                                child: Text(
                                                  history.newStatus
                                                      .toDisplayString(),
                                                  style: TextStyle(
                                                    fontSize: Sizes.textSize_16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: Sizes.height_8),
                                          Padding(
                                            padding: EdgeInsets.only(
                                                right: Sizes.paddingAll_28),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'بواسطة: ${history.userName}',
                                                  style: TextStyle(
                                                      fontSize:
                                                          Sizes.textSize_14),
                                                ),
                                                Text(
                                                  'التاريخ: ${dateFormatter.format(history.createdAt)}',
                                                  style: TextStyle(
                                                      fontSize:
                                                          Sizes.textSize_14),
                                                ),
                                                if (history.changeReason !=
                                                    null)
                                                  Text(
                                                    'السبب: ${history.changeReason}',
                                                    style: TextStyle(
                                                        fontSize:
                                                            Sizes.textSize_14),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context, ReservationDetail reservation) {
    final hasUnpaidAmount = reservation.unpaidAmount > 0;
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.shopping_cart,
                  size: Sizes.iconSize_30,
                  color: Colors.blue[700],
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'حجز ${reservation.productName}',
                        style: TextStyle(
                          fontSize: Sizes.textSize_24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: Sizes.height_4),
                      Text(
                        'رقم: ${reservation.id} • تاريخ الإنشاء: ${dateFormatter.format(reservation.createdAt)}',
                        style: TextStyle(
                          fontSize: Sizes.textSize_14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_16,
                      vertical: Sizes.vertical_8),
                  decoration: BoxDecoration(
                    color: reservation.status.getStatusColor(),
                    borderRadius: BorderRadius.circular(Sizes.radius_20),
                  ),
                  child: Text(
                    reservation.status.toDisplayString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: Sizes.textSize_16,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoChip(
                  'تاريخ البدء',
                  dateFormatter.format(reservation.reservationStartDate),
                  Colors.blue[100]!,
                ),
                _buildInfoChip(
                  'تاريخ الانتهاء',
                  dateFormatter.format(reservation.reservationEndDate),
                  Colors.blue[100]!,
                ),
                _buildInfoChip(
                  'الكمية',
                  '${reservation.quantity}',
                  Colors.green[100]!,
                ),
                _buildInfoChip(
                  'المجموع',
                  numberFormatter.format((reservation.totalPrice)),
                  Colors.amber[100]!,
                ),
                if (hasUnpaidAmount)
                  _buildInfoChip(
                    'غير مدفوع',
                    numberFormatter.format(reservation.unpaidAmount),
                    Colors.red[100]!,
                  ),
              ],
            ),
            if (hasUnpaidAmount) ...[
              SizedBox(height: Sizes.height_16),
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: Sizes.iconSize_24,
                      color: Colors.red,
                    ),
                    SizedBox(width: Sizes.width_12),
                    Text(
                      'يوجد مبلغ غير مدفوع قدره ${numberFormatter.format(reservation.unpaidAmount)}',
                      style: TextStyle(
                        fontSize: Sizes.textSize_16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, Color color) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_12,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: Sizes.height_2),
          Text(
            value,
            style: TextStyle(fontSize: Sizes.textSize_14),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSection(ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.inventory,
                    color: Colors.blue, size: Sizes.iconSize_24),
                SizedBox(width: Sizes.width_8),
                Text(
                  'معلومات المنتج',
                  style: TextStyle(
                    fontSize: Sizes.textSize_20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            _buildDetailRow(
              icon: Icons.inventory_2,
              label: 'اسم المنتج:',
              value: reservation.productName,
            ),
            _buildDetailRow(
              icon: Icons.shopping_cart,
              label: 'الكمية:',
              value: reservation.quantity.toString(),
            ),
            _buildDetailRow(
              icon: Icons.attach_money,
              label: 'السعر:',
              value: numberFormatter.format(reservation.price),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection(ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person,
                    color: Colors.green, size: Sizes.iconSize_24),
                SizedBox(width: Sizes.width_8),
                Text(
                  'معلومات الزبون',
                  style: TextStyle(
                    fontSize: Sizes.textSize_20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            _buildDetailRow(
              icon: Icons.person_outline,
              label: 'الاسم:',
              value: reservation.contact.name,
            ),
            _buildDetailRow(
              icon: Icons.phone,
              label: 'الهاتف:',
              value: reservation.contact.phone,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationDetails(ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_note,
                    color: Colors.purple, size: Sizes.iconSize_24),
                SizedBox(width: Sizes.width_8),
                Text(
                  'تفاصيل الحجز',
                  style: TextStyle(
                    fontSize: Sizes.textSize_20,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // First column of details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        icon: Icons.calendar_today,
                        label: 'تاريخ البدء:',
                        value: dateFormatter
                            .format(reservation.reservationStartDate),
                      ),
                      _buildDetailRow(
                        icon: Icons.calendar_today,
                        label: 'تاريخ الانتهاء:',
                        value: dateFormatter
                            .format(reservation.reservationEndDate),
                      ),
                    ],
                  ),
                ),

                // Second column of details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                        icon: Icons.attach_money,
                        label: 'السعر:',
                        value: numberFormatter.format(reservation.price),
                      ),
                      _buildDetailRow(
                        icon: Icons.shopping_cart_checkout,
                        label: 'المجموع:',
                        value: numberFormatter.format(reservation.totalPrice),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.note, color: Colors.amber, size: Sizes.iconSize_24),
                SizedBox(width: Sizes.width_8),
                Text(
                  'ملاحظات',
                  style: TextStyle(
                    fontSize: Sizes.textSize_20,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_12),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Text(
                reservation.notes ?? '',
                style: TextStyle(fontSize: Sizes.textSize_16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.vertical_8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: Sizes.iconSize_20, color: Colors.grey[600]),
          SizedBox(width: Sizes.width_8),
          SizedBox(
            width: Sizes.width_110,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Sizes.textSize_16,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: Sizes.textSize_16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إجراءات',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_16),
            // Edit reservation button
            ElevatedButton.icon(
              onPressed: () =>
                  context.push('/reservations/${reservation.id}/edit'),
              icon: const Icon(Icons.edit),
              label: const Text('تعديل الحجز'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical: Sizes.vertical_12,
                ),
                minimumSize: Size(double.infinity, Sizes.height_50),
              ),
            ),
            SizedBox(height: Sizes.height_12),
            // Status change button - only show for active or with_customer status
            if (reservation.status.name == 'active' ||
                reservation.status.name == 'withCustomer')
              ElevatedButton.icon(
                onPressed: () => showStatusChangeDialog(context, reservation),
                icon: const Icon(Icons.sync),
                label: const Text('تغيير حالة الحجز'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.vertical_12,
                  ),
                  backgroundColor: Colors.blue,
                  minimumSize: Size(double.infinity, Sizes.height_50),
                ),
              ),
            if (reservation.status.name == 'active' ||
                reservation.status.name == 'withCustomer')
              SizedBox(height: Sizes.height_12),
            // Only show the cancel button for active reservations
            if (reservation.status.name == 'active')
              OutlinedButton.icon(
                onPressed: () => confirmCancellation(context, reservation),
                icon: Icon(Icons.cancel,
                    color: Colors.red, size: Sizes.iconSize_20),
                label: Text('إلغاء الحجز', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.vertical_12,
                    horizontal: Sizes.horizontal_16,
                  ),
                  side: const BorderSide(color: Colors.red),
                  minimumSize: Size(double.infinity, Sizes.height_50),
                ),
              ),
            if (reservation.status.name == 'active')
              SizedBox(height: Sizes.height_12),
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: Icon(Icons.arrow_back, size: Sizes.iconSize_20),
              label: const Text('الرجوع إلى القائمة'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical: Sizes.vertical_12,
                  horizontal: Sizes.horizontal_16,
                ),
                minimumSize: Size(double.infinity, Sizes.height_50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
