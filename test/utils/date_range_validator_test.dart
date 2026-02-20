import 'package:flutter_test/flutter_test.dart';
import 'package:mahaly/utils/date_range_validator.dart';

// Mock the tr() extension for testing
extension on String {
  String tr() => this;
}

void main() {
  group('DateRangeValidator', () {
    late DateTime startDate;
    late DateTime endDate;
    late DateTime laterDate;

    setUp(() {
      startDate = DateTime(2024, 1, 15);
      endDate = DateTime(2024, 2, 15);
      laterDate = DateTime(2024, 3, 15);
    });

    group('validateDateRange', () {
      test('returns null when both dates are null', () {
        expect(DateRangeValidator.validateDateRange(null, null), isNull);
      });

      test('returns null when only start date is provided', () {
        expect(DateRangeValidator.validateDateRange(startDate, null), isNull);
      });

      test('returns null when only end date is provided', () {
        expect(DateRangeValidator.validateDateRange(null, endDate), isNull);
      });

      test('returns null when start date is before end date', () {
        expect(
            DateRangeValidator.validateDateRange(startDate, endDate), isNull);
      });

      test('returns null when start date equals end date', () {
        expect(
            DateRangeValidator.validateDateRange(startDate, startDate), isNull);
      });

      test('returns error message when start date is after end date', () {
        final result = DateRangeValidator.validateDateRange(endDate, startDate);
        expect(result, isNotNull);
        expect(result, equals('start_date_after_end_date_error'));
      });
    });

    group('createDateRange', () {
      test('returns null when both dates are null', () {
        expect(DateRangeValidator.createDateRange(null, null), isNull);
      });

      test('returns null when start date is after end date', () {
        expect(DateRangeValidator.createDateRange(endDate, startDate), isNull);
      });

      test('creates valid range when both dates are provided and valid', () {
        final result = DateRangeValidator.createDateRange(startDate, endDate);
        expect(result, isNotNull);
        expect(result!.start, equals(startDate));
        expect(result.end, equals(endDate));
      });

      test('uses current date as end when only start date provided', () {
        final result = DateRangeValidator.createDateRange(startDate, null);
        expect(result, isNotNull);
        expect(result!.start, equals(startDate));
        // End date should be today or later (allowing for test execution time)
        expect(
            result.end.isAfter(startDate) ||
                result.end.isAtSameMomentAs(startDate),
            isTrue);
      });

      test(
          'uses appropriate year start as start date when only end date provided',
          () {
        final result = DateRangeValidator.createDateRange(null, endDate);
        expect(result, isNotNull);
        expect(result!.end, equals(endDate));
        expect(result.start.month, equals(1));
        expect(result.start.day, equals(1));
        expect(
            result.start.isBefore(endDate) ||
                result.start.isAtSameMomentAs(endDate),
            isTrue);
      });

      test('handles same start and end date', () {
        final result = DateRangeValidator.createDateRange(startDate, startDate);
        expect(result, isNotNull);
        expect(result!.start, equals(startDate));
        expect(result.end, equals(startDate));
      });
    });

    group('isValidDateRange', () {
      test('returns true for valid date ranges', () {
        expect(DateRangeValidator.isValidDateRange(startDate, endDate), isTrue);
        expect(
            DateRangeValidator.isValidDateRange(startDate, startDate), isTrue);
        expect(DateRangeValidator.isValidDateRange(null, null), isTrue);
        expect(DateRangeValidator.isValidDateRange(startDate, null), isTrue);
        expect(DateRangeValidator.isValidDateRange(null, endDate), isTrue);
      });

      test('returns false when start date is after end date', () {
        expect(
            DateRangeValidator.isValidDateRange(endDate, startDate), isFalse);
        expect(
            DateRangeValidator.isValidDateRange(laterDate, startDate), isFalse);
      });
    });

    group('getDateRangeDisplayText', () {
      test('returns choose_date text when both dates are null', () {
        final result = DateRangeValidator.getDateRangeDisplayText(null, null);
        expect(result, equals('choose_date'));
      });

      test('returns formatted range when both dates are provided', () {
        final result =
            DateRangeValidator.getDateRangeDisplayText(startDate, endDate);
        expect(result, contains('15/01/2024'));
        expect(result, contains('15/02/2024'));
        expect(result, contains('-'));
      });

      test('returns from text when only start date provided', () {
        final result =
            DateRangeValidator.getDateRangeDisplayText(startDate, null);
        expect(result, contains('from'));
        expect(result, contains('15/01/2024'));
      });

      test('returns until text when only end date provided', () {
        final result =
            DateRangeValidator.getDateRangeDisplayText(null, endDate);
        expect(result, contains('until'));
        expect(result, contains('15/02/2024'));
      });
    });

    group('edge cases', () {
      test('handles leap year dates correctly', () {
        final leapYearDate = DateTime(2024, 2, 29);
        final nextDay = DateTime(2024, 3, 1);

        final result =
            DateRangeValidator.createDateRange(leapYearDate, nextDay);
        expect(result, isNotNull);
        expect(result!.start, equals(leapYearDate));
        expect(result.end, equals(nextDay));
      });

      test('handles year boundaries correctly', () {
        final endOfYear = DateTime(2023, 12, 31);
        final startOfYear = DateTime(2024, 1, 1);

        final result =
            DateRangeValidator.createDateRange(endOfYear, startOfYear);
        expect(result, isNotNull);
        expect(result!.start, equals(endOfYear));
        expect(result.end, equals(startOfYear));
      });

      test('handles past dates correctly', () {
        final pastDate = DateTime(2020, 1, 1);
        final result = DateRangeValidator.createDateRange(null, pastDate);
        expect(result, isNotNull);
        expect(result!.end, equals(pastDate));
        expect(result.start.year, equals(2020));
        expect(result.start.month, equals(1));
        expect(result.start.day, equals(1));
      });
    });
  });
}
