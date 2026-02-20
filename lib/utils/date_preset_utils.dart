import 'package:flutter/material.dart';

/// Utility class for generating common date presets for reports.
class DatePresetUtils {
  /// Returns a DateTimeRange for today.
  static DateTimeRange today() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: today, end: today);
  }

  /// Returns a DateTimeRange for this week.
  /// [weekStart] is the first day of the week (default: Saturday).
  static DateTimeRange thisWeek({int weekStart = DateTime.saturday}) {
    final now = DateTime.now();
    final int daysSinceWeekStart = (now.weekday - weekStart + 7) % 7;
    final firstDay = now.subtract(Duration(days: daysSinceWeekStart));
    final start = DateTime(firstDay.year, firstDay.month, firstDay.day);
    final end = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }

  /// Returns a DateTimeRange for this month.
  static DateTimeRange thisMonth() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }

  /// Returns a DateTimeRange for the last [days] days (default: 30).
  static DateTimeRange lastDays([int days = 30]) {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: days));
    final end = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }

  /// Returns a DateTimeRange for this year.
  static DateTimeRange thisYear() {
    final now = DateTime.now();
    final start = DateTime(now.year, 1, 1);
    final end = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }
}
