import 'package:intl/intl.dart';

/// Utility class for parsing and comparing date strings
class DateParser {
  static final List<DateFormat> _commonFormats = [
    DateFormat('yyyy-MM-dd'),
    DateFormat('dd/MM/yyyy'),
    DateFormat('MM/dd/yyyy'),
    DateFormat('dd-MM-yyyy'),
    DateFormat('yyyy/MM/dd'),
    DateFormat('dd MMM yyyy'),
    DateFormat('MMM dd, yyyy'),
  ];

  /// Attempts to parse a date string using common formats
  static DateTime? tryParseDate(String dateString) {
    if (dateString.isEmpty) return null;

    for (final format in _commonFormats) {
      try {
        return format.parse(dateString);
      } catch (e) {
        // Continue to next format
      }
    }

    // If all formats fail, try DateTime.tryParse as fallback
    return DateTime.tryParse(dateString);
  }

  /// Compares two date strings, handling various formats
  static int compareDateStrings(String dateA, String dateB) {
    final parsedA = tryParseDate(dateA);
    final parsedB = tryParseDate(dateB);

    // If both dates parsed successfully, compare them
    if (parsedA != null && parsedB != null) {
      return parsedA.compareTo(parsedB);
    }

    // If one or both failed to parse, fall back to string comparison
    return dateA.compareTo(dateB);
  }
}
