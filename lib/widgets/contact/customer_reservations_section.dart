import 'package:flutter/material.dart';
// import 'package:intl/intl.dart'; // No longer needed directly here if using date_formatter
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';
import 'package:mahaly/models/reservation/reservation_status.dart'; // Import status
import 'package:mahaly/utils/date_formatter.dart'; // Import date formatter
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
// import 'package:go_router/go_router.dart'; // Import if navigation is needed

class CustomerReservationsSection extends StatelessWidget {
  const CustomerReservationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final contactProvider = context.watch<ContactProvider>();
    final reservations = contactProvider.reservations;
    final isLoading = contactProvider.isLoadingReservations;

    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // Stretch header
        children: [
          // Section header - styled like desktop_product_reservations_layout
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
                // Optional: Add refresh button if needed
                // TextButton.icon(
                //   onPressed: () => contactProvider.fetchReservations(), // Example refresh
                //   icon: const Icon(Icons.refresh),
                //   label: const Text('تحديث'),
                // ),
              ],
            ),
          ),
          const Divider(height: 1), // Divider like in the reference

          // Table or empty state
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : reservations.isEmpty
                    ? _buildEmptyState(context)
                    : _buildReservationsTable(context, reservations),
          ),
        ],
      ),
    );
  }

  // Updated empty state to match reference style
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy,
            size: Sizes.iconSize_80, // Use consistent size
            color: Colors.grey,
          ),
          SizedBox(height: Sizes.height_20),
          Text(
            'لا توجد حجوزات لهذا العميل',
            style: TextStyle(
              fontSize: Sizes.textSize_22, // Use consistent size
              color: Colors.grey,
            ),
          ),
          // Optional: Add a button if needed
          // SizedBox(height: Sizes.height_20),
          // ElevatedButton.icon(
          //   onPressed: () {}, // Placeholder
          //   icon: const Icon(Icons.add),
          //   label: const Text('إضافة حجز'),
          // ),
        ],
      ),
    );
  }

  // Updated table to match reference style
  Widget _buildReservationsTable(
      BuildContext context, List<CustomerReservation> reservations) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: SingleChildScrollView(
        // Add horizontal scroll for smaller screens if needed
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: Sizes.width_20, // Consistent spacing
          headingRowHeight: Sizes.height_50, // Consistent height
          dataRowMinHeight: Sizes.height_60, // Consistent height
          dataRowMaxHeight: Sizes.height_80, // Consistent height
          columns: const [
            DataColumn(
                label: Text('المنتج',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('الكمية',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('السعر الإجمالي',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('غير مدفوع',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('تاريخ البدء',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('تاريخ الانتهاء',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('الحالة',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('الإجراءات',
                    style: TextStyle(
                        fontWeight: FontWeight.bold))), // Actions column
          ],
          rows: reservations.map((res) {
            return DataRow(
              cells: [
                DataCell(Text(res.productName)),
                DataCell(Text(numberFormatter.format(res.quantity))),
                DataCell(Text(numberFormatter.format(res.totalPrice))),
                // Conditional styling for unpaid amount
                DataCell(
                  res.unpaidAmount > 0
                      ? Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.horizontal_8,
                            vertical: Sizes.vertical_2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_4),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            numberFormatter.format(res.unpaidAmount),
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : Text(numberFormatter.format(res.unpaidAmount)),
                ),
                DataCell(Text(res.reservationStartDate != null
                    ? dateFormatter.format(res.reservationStartDate!)
                    : '')), // Handle null date
                DataCell(Text(res.reservationEndDate != null
                    ? dateFormatter.format(res.reservationEndDate!)
                    : '')), // Handle null date
                // Status chip
                DataCell(
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_8,
                      vertical: Sizes.vertical_5,
                    ),
                    decoration: BoxDecoration(
                      color: res.status.getStatusColor(), // Use status color
                      borderRadius: BorderRadius.circular(Sizes.radius_12),
                    ),
                    child: Text(
                      res.status.toDisplayString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Sizes.textSize_12,
                      ),
                    ),
                  ),
                ),
                // Actions cell
                DataCell(
                  IconButton(
                    icon: Icon(Icons.visibility, size: Sizes.iconSize_20),
                    tooltip: 'عرض التفاصيل',
                    onPressed: () {
                      // TODO: Implement navigation or detail view logic
                      // Example: context.push('/reservations/${res.id}');
                    },
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
