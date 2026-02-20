import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/reservation/customer_reservation.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerReservationsSection extends StatelessWidget {
  const CustomerReservationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final contactProvider = context.watch<ContactProvider>();
    final reservations = contactProvider.reservations;
    final isLoading = contactProvider.isLoadingReservations;

    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section header - styled like desktop_product_reservations_layout
          Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'reservations'.tr(),
                  style: TextStyle(
                    fontSize: Sizes.textSize_18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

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
            size: Sizes.iconSize_80,
            color: Colors.grey,
          ),
          SizedBox(height: Sizes.height_20),
          Text(
            'noCustomerReservations'.tr(),
            style: TextStyle(
              fontSize: Sizes.textSize_22,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // Updated table to match reference style
  Widget _buildReservationsTable(
      BuildContext context, List<CustomerReservation> reservations) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: Sizes.width_20,
          headingRowHeight: Sizes.height_50,
          dataRowMinHeight: Sizes.height_60,
          dataRowMaxHeight: Sizes.height_80,
          columns: [
            DataColumn(
                label: Text('product'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('quantity'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('totalPrice'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('unpaidAmount'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold)),
                numeric: true),
            DataColumn(
                label: Text('startDate'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('endDate'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('status'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Text('actions'.tr(),
                    style: TextStyle(fontWeight: FontWeight.bold))),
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
                            color: Colors.red.withAlpha(10),
                            borderRadius: BorderRadius.circular(Sizes.radius_4),
                            border: Border.all(
                              color: Colors.red.withAlpha(50),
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
                    : '')),
                DataCell(Text(res.reservationEndDate != null
                    ? dateFormatter.format(res.reservationEndDate!)
                    : '')),
                // Status chip
                DataCell(
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_8,
                      vertical: Sizes.vertical_5,
                    ),
                    decoration: BoxDecoration(
                      color: res.status.getStatusColor(),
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
                    tooltip: 'viewDetails'.tr(),
                    onPressed: () {
                      // TODO: Implement navigation or detail view logic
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
