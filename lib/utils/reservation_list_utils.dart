import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/reservation/reservation.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';

class ReservationListUtils {
  static List<Reservation> filterReservations({
    required List<Reservation> reservations,
    required String searchQuery,
    required ReservationStatus? selectedStatus,
    required DateTime? startDate,
    required DateTime? endDate,
    required bool showOnlyUnpaid,
  }) {
    return reservations.where((reservation) {
      final matchesSearch = searchQuery.isEmpty ||
          reservation.productName
              .toLowerCase()
              .contains(searchQuery.toLowerCase()) ||
          reservation.contactName
              .toLowerCase()
              .contains(searchQuery.toLowerCase());

      final matchesStatus =
          selectedStatus == null || reservation.status == selectedStatus;

      final matchesStartDate = startDate == null ||
          !reservation.reservationEndDate.isBefore(startDate);

      final matchesEndDate =
          endDate == null || !reservation.reservationStartDate.isAfter(endDate);

      final matchesUnpaidFilter =
          !showOnlyUnpaid || reservation.unpaidAmount > 0;

      return matchesSearch &&
          matchesStatus &&
          matchesStartDate &&
          matchesEndDate &&
          matchesUnpaidFilter;
    }).toList();
  }

  static List<Reservation> sortReservations({
    required List<Reservation> reservations,
    required int sortColumnIndex,
    required bool sortAscending,
  }) {
    reservations.sort((a, b) {
      int comparison;
      switch (sortColumnIndex) {
        case 0: // Product name
          comparison = a.productName.compareTo(b.productName);
          break;
        case 1: // Customer name
          comparison = a.contactName.compareTo(b.contactName);
          break;
        case 2: // Quantity
          comparison = a.quantity.compareTo(b.quantity);
          break;
        case 3: // Start date
          comparison = a.reservationStartDate.compareTo(b.reservationStartDate);
          break;
        case 4: // End date
          comparison = a.reservationEndDate.compareTo(b.reservationEndDate);
          break;
        case 5: // Price
          comparison = a.totalPrice.compareTo(b.totalPrice);
          break;
        case 6: // Unpaid amount
          comparison = a.unpaidAmount.compareTo(b.unpaidAmount);
          break;
        default:
          return 0;
      }
      return sortAscending ? comparison : -comparison;
    });
    return reservations;
  }

  static Map<String, String> getColumnTooltips() {
    return {
      'productName': 'productNameTooltip'.tr(),
      'contactName': 'customerNameTooltip'.tr(),
      'quantity': 'quantityTooltip'.tr(),
      'reservationStartDate': 'startDateTooltip'.tr(),
      'reservationEndDate': 'endDateTooltip'.tr(),
      'totalPrice': 'totalPriceTooltip'.tr(),
      'unpaidAmount': 'unpaidAmountTooltip'.tr(),
    };
  }

  static List<DataColumn> getTableColumns({
    required Function(int, bool) onSort,
    required int sortColumnIndex,
    required bool sortAscending,
  }) {
    final tooltips = getColumnTooltips();
    return [
      DataColumn(
        label: Text('productName'.tr()),
        tooltip: tooltips['productName'],
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('columnCustomerName'.tr()),
        tooltip: tooltips['contactName'],
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('quantity'.tr()),
        tooltip: tooltips['quantity'],
        numeric: true,
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('columnStartDate'.tr()),
        tooltip: tooltips['reservationStartDate'],
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('columnEndDate'.tr()),
        tooltip: tooltips['reservationEndDate'],
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('columnTotalPrice'.tr()),
        tooltip: tooltips['totalPrice'],
        numeric: true,
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(
        label: Text('columnUnpaidAmount'.tr()),
        tooltip: tooltips['unpaidAmount'],
        numeric: true,
        onSort: (columnIndex, ascending) => onSort(columnIndex, ascending),
      ),
      DataColumn(label: Text('actions'.tr())),
    ];
  }
}
