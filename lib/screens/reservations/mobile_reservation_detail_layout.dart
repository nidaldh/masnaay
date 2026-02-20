import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/reservation/reservation_detail.dart';
import '../../utils/date_formatter.dart';
import '../../utils/sizes.dart';

class MobileReservationDetailLayout extends StatelessWidget {
  final ReservationDetail? reservation;
  final Function(BuildContext, ReservationDetail) confirmCancellation;
  final Function(BuildContext, ReservationDetail) showStatusChangeDialog;
  final Function(String) getStatusColor;
  final String? detailError;
  final Function refreshDetails;
  final bool isLoading;

  const MobileReservationDetailLayout({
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
    return RefreshIndicator(
      onRefresh: () => refreshDetails(),
      child: ListView(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        children: [
          if (reservation != null) ...[
            _buildStatusCard(context, reservation!),
            SizedBox(height: Sizes.height_16),
            _buildProductSection(reservation!),
            SizedBox(height: Sizes.height_16),
            _buildContactSection(reservation!),
            SizedBox(height: Sizes.height_16),
            _buildReservationDetails(reservation!),
            if (reservation!.notes != null &&
                reservation!.notes!.isNotEmpty) ...[
              SizedBox(height: Sizes.height_16),
              _buildNotesSection(reservation!),
            ],
            SizedBox(height: Sizes.height_24),
            _buildHistorySection(reservation!),
            SizedBox(height: Sizes.height_24),
            ElevatedButton.icon(
              onPressed: () =>
                  context.push('/reservations/${reservation!.id}/edit'),
              icon: const Icon(Icons.edit),
              label: const Text('تعديل الحجز'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  vertical: Sizes.vertical_12,
                ),
              ),
            ),
            SizedBox(height: Sizes.height_10),
            // Status change button - only show for active or with_customer status
            if (reservation!.status.name == 'active' ||
                reservation!.status.name == 'withCustomer') ...[
              ElevatedButton.icon(
                onPressed: () => showStatusChangeDialog(context, reservation!),
                icon: const Icon(Icons.sync),
                label: const Text('تغيير حالة الحجز'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.vertical_12,
                  ),
                  backgroundColor: Colors.blue,
                ),
              ),
              SizedBox(height: Sizes.height_10),
            ],
            // Only show the cancel button for active reservations
            if (reservation!.status.name == 'active')
              OutlinedButton.icon(
                onPressed: () => confirmCancellation(context, reservation!),
                icon: Icon(Icons.cancel, color: Colors.red),
                label: Text('إلغاء الحجز', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: Sizes.vertical_12,
                  ),
                  side: const BorderSide(color: Colors.red),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_16,
                      vertical: Sizes.vertical_6),
                  decoration: BoxDecoration(
                    color: reservation.status.getStatusColor(),
                    borderRadius: BorderRadius.circular(Sizes.radius_20),
                  ),
                  child: Text(
                    reservation.status.toDisplayString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: Sizes.textSize_14,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              'تاريخ الإنشاء: ${dateFormatter.format(reservation.createdAt)}',
              style: TextStyle(
                color: Colors.grey,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ],
        ),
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
            Text(
              'معلومات المنتج',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            _buildDetailRow(
              icon: Icons.inventory,
              label: 'اسم المنتج:',
              value: reservation.productName,
            ),
            _buildDetailRow(
              icon: Icons.shopping_cart,
              label: 'الكمية:',
              value: reservation.quantity.toString(),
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
            Text(
              'معلومات العميل',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            _buildDetailRow(
              icon: Icons.person,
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
    final hasUnpaidAmount = reservation.unpaidAmount > 0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تفاصيل الحجز',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            _buildDetailRow(
              icon: Icons.calendar_today,
              label: 'تاريخ البدء:',
              value: dateFormatter.format(reservation.reservationStartDate),
            ),
            _buildDetailRow(
              icon: Icons.calendar_today,
              label: 'تاريخ الانتهاء:',
              value: dateFormatter.format(reservation.reservationEndDate),
            ),
            _buildDetailRow(
              icon: Icons.attach_money,
              label: 'السعر:',
              value: reservation.price.toString(),
            ),
            _buildDetailRow(
              icon: Icons.shopping_cart_checkout,
              label: 'المجموع:',
              value: reservation.totalPrice.toString(),
            ),
            if (hasUnpaidAmount)
              Padding(
                padding: EdgeInsets.only(top: Sizes.vertical_8),
                child: Container(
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
                      SizedBox(width: Sizes.width_8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'المبلغ غير المدفوع:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Sizes.textSize_16,
                                color: Colors.red,
                              ),
                            ),
                            SizedBox(height: Sizes.height_4),
                            Text(
                              '${reservation.unpaidAmount}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Sizes.textSize_14,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
            Text(
              'ملاحظات',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            Text(
              reservation.notes ?? '',
              style: TextStyle(fontSize: Sizes.textSize_16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(ReservationDetail reservation) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سجل التغييرات',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            if (reservation.history.isEmpty)
              Text(
                'لا يوجد سجل تغييرات.',
                style: TextStyle(fontSize: Sizes.textSize_16),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reservation.history.length,
                itemBuilder: (context, index) {
                  final history = reservation.history[index];
                  return ListTile(
                    leading: Icon(Icons.history, size: Sizes.iconSize_20),
                    title: Text(
                      history.newStatus.toDisplayString(),
                      style: TextStyle(fontSize: Sizes.textSize_14),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'بواسطة: ${history.userName}',
                          style: TextStyle(fontSize: Sizes.textSize_12),
                        ),
                        Text(
                          'التاريخ: ${dateFormatter.format(history.createdAt)}',
                          style: TextStyle(fontSize: Sizes.textSize_12),
                        ),
                        if (history.changeReason != null)
                          Text(
                            'السبب: ${history.changeReason}',
                            style: TextStyle(fontSize: Sizes.textSize_12),
                          ),
                      ],
                    ),
                  );
                },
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
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: Sizes.textSize_14,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(fontSize: Sizes.textSize_14),
            ),
          ),
        ],
      ),
    );
  }
}
