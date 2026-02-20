import 'package:mahaly/const/enums.dart';
import 'package:mahaly/models/check_model.dart';

class ChecksUtils {
  /// Determines if a check needs action buttons (clear/bounce)
  static bool needsActionButton(CheckModel check) {
    return check.dueDate != null &&
        check.dueDate!.isBefore(DateTime.now().add(const Duration(days: 1))) &&
        check.status != CheckStatus.cleared;
  }

  /// Groups checks by month and year for display
  static Map<String, Map<String, dynamic>> groupChecksByMonthYear(
      List<CheckModel> checks) {
    final Map<String, Map<String, dynamic>> groupedChecks = {};
    for (var check in checks) {
      final monthYear =
          '${check.dueDate!.year}-${check.dueDate!.month.toString().padLeft(2, '0')}';
      if (groupedChecks.containsKey(monthYear)) {
        groupedChecks[monthYear]!['checks'].add(check);
        groupedChecks[monthYear]!['totalAmount'] += check.amount;
      } else {
        groupedChecks[monthYear] = {
          'checks': [check],
          'totalAmount': check.amount,
        };
      }
    }
    return groupedChecks;
  }

  /// Filters checks based on search query
  static List<CheckModel> filterChecksByQuery(
      List<CheckModel> checks, String query) {
    if (query.isEmpty) return checks;

    return checks.where((check) {
      final lowerQuery = query.toLowerCase();
      final checkNumber = check.checkNumber.toLowerCase();
      final issuer = check.issuerName?.toLowerCase() ?? '';
      final bank = check.bank?.nameAr.toLowerCase() ?? '';

      return checkNumber.contains(lowerQuery) ||
          issuer.contains(lowerQuery) ||
          bank.contains(lowerQuery) ||
          check.amount.toString().contains(lowerQuery);
    }).toList();
  }

  /// Gets the appropriate years in future for date editing based on check status
  static int getYearsInFutureForStatus(CheckStatus status) {
    switch (status) {
      case CheckStatus.pending:
        return 2; // Allow future dates for pending checks
      case CheckStatus.cleared:
      case CheckStatus.bounced:
        return 0; // Don't allow future dates for processed checks
      case CheckStatus.cancelled:
        return 0;
      default:
        return 0;
    }
  }

  /// Determines if a check can be edited based on its status
  static bool canEditForStatus(CheckStatus status) {
    switch (status) {
      case CheckStatus.pending:
        return true;
      case CheckStatus.cleared:
        return true; // Allow editing cleared checks
      case CheckStatus.bounced:
        return true; // Allow editing bounced checks
      case CheckStatus.cancelled:
        return false; // Don't allow editing cancelled checks
      default:
        return false;
    }
  }
}
