import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/screens/expenses/models/expense_table_state.dart';
import 'package:mahaly/utils/date_parser.dart';

/// Utility class for sorting expense lists
class ExpenseTableSorter {
  /// Sorts a list of expenses based on the given column and direction
  static List<ExpenseModel> sortExpenses(
    List<ExpenseModel> expenses,
    ExpenseSortColumn sortColumn,
    bool sortAscending,
  ) {
    final sortedExpenses = List<ExpenseModel>.from(expenses);

    sortedExpenses.sort((a, b) {
      int comparison = _compareExpenses(a, b, sortColumn);
      return sortAscending ? comparison : -comparison;
    });

    return sortedExpenses;
  }

  /// Compares two expenses based on the specified column
  static int _compareExpenses(
    ExpenseModel a,
    ExpenseModel b,
    ExpenseSortColumn sortColumn,
  ) {
    switch (sortColumn) {
      case ExpenseSortColumn.name:
        return a.name.compareTo(b.name);
      case ExpenseSortColumn.category:
        return a.category.compareTo(b.category);
      case ExpenseSortColumn.date:
        return DateParser.compareDateStrings(a.date, b.date);
      case ExpenseSortColumn.total:
        return a.total.compareTo(b.total);
      case ExpenseSortColumn.unpaid:
        final aUnpaid = a.unpaidAmount ?? 0;
        final bUnpaid = b.unpaidAmount ?? 0;
        return aUnpaid.compareTo(bUnpaid);
    }
  }
}
