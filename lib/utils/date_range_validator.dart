import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

/// Utility class for validating and creating date ranges from individual start and end dates
class DateRangeValidator {
  /// Validates that the start date is not after the end date
  /// Returns an error message if validation fails, null if valid
  static String? validateDateRange(DateTime? startDate, DateTime? endDate) {
    if (startDate != null && endDate != null && startDate.isAfter(endDate)) {
      return 'start_date_after_end_date_error'.tr();
    }
    return null;
  }

  /// Creates a DateTimeRange from individual start and end dates
  /// Uses sensible defaults when one or both dates are null:
  /// - If both null: returns null
  /// - If only start date: end date defaults to current date
  /// - If only end date: start date defaults to beginning of current year
  /// - If start date is after end date: returns null (invalid range)
  static DateTimeRange? createDateRange(
      DateTime? startDate, DateTime? endDate) {
    // If both dates are null, no filtering needed
    if (startDate == null && endDate == null) return null;

    // If validation fails, return null to prevent invalid range
    if (validateDateRange(startDate, endDate) != null) return null;

    DateTime effectiveStartDate;
    DateTime effectiveEndDate;

    if (startDate != null && endDate != null) {
      // Both dates provided and valid
      effectiveStartDate = startDate;
      effectiveEndDate = endDate;
    } else if (startDate != null) {
      // Only start date provided - end date defaults to current date
      effectiveStartDate = startDate;
      effectiveEndDate = DateTime.now();
    } else {
      // Only end date provided - start date defaults to beginning of current year
      // But ensure start date is not after end date
      final currentYear = DateTime.now().year;
      final yearStart = DateTime(currentYear, 1, 1);

      // If end date is before current year start, use beginning of end date's year
      effectiveStartDate = endDate!.isBefore(yearStart)
          ? DateTime(endDate.year, 1, 1)
          : yearStart;
      effectiveEndDate = endDate;
    }

    return DateTimeRange(start: effectiveStartDate, end: effectiveEndDate);
  }

  /// Checks if a date range is valid (start date is not after end date)
  static bool isValidDateRange(DateTime? startDate, DateTime? endDate) {
    return validateDateRange(startDate, endDate) == null;
  }

  /// Creates a user-friendly display string for the selected date range
  /// Returns appropriate text based on what dates are selected
  static String getDateRangeDisplayText(
      DateTime? startDate, DateTime? endDate) {
    final dateFormatter = DateFormat('dd/MM/yyyy');

    if (startDate == null && endDate == null) {
      return 'choose_date'.tr();
    } else if (startDate != null && endDate != null) {
      return '${dateFormatter.format(startDate)} - ${dateFormatter.format(endDate)}';
    } else if (startDate != null) {
      return '${'from'.tr()} ${dateFormatter.format(startDate)}';
    } else {
      return '${'until'.tr()} ${dateFormatter.format(endDate!)}';
    }
  }
}
