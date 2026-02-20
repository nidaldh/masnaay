import 'package:mahaly/models/expense_model.dart';

/// Enum to define the sortable columns in the expense table
enum ExpenseSortColumn {
  name,
  category,
  date,
  total,
  unpaid,
}

/// Manages the state and logic for expense table operations
class ExpenseTableState {
  final List<ExpenseModel> expenses;
  final ExpenseSortColumn sortColumn;
  final bool sortAscending;
  final int currentPage;
  final int itemsPerPage;

  const ExpenseTableState({
    required this.expenses,
    required this.sortColumn,
    required this.sortAscending,
    required this.currentPage,
    required this.itemsPerPage,
  });

  ExpenseTableState copyWith({
    List<ExpenseModel>? expenses,
    ExpenseSortColumn? sortColumn,
    bool? sortAscending,
    int? currentPage,
    int? itemsPerPage,
  }) {
    return ExpenseTableState(
      expenses: expenses ?? this.expenses,
      sortColumn: sortColumn ?? this.sortColumn,
      sortAscending: sortAscending ?? this.sortAscending,
      currentPage: currentPage ?? this.currentPage,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
    );
  }

  int get totalPages => (expenses.length / itemsPerPage).ceil();

  bool get canGoToNextPage => currentPage < totalPages;
  bool get canGoToPreviousPage => currentPage > 1;

  List<ExpenseModel> get paginatedExpenses {
    if (expenses.isEmpty) return [];

    final startIndex = (currentPage - 1) * itemsPerPage;
    final endIndex = startIndex + itemsPerPage > expenses.length
        ? expenses.length
        : startIndex + itemsPerPage;

    return expenses.sublist(startIndex, endIndex);
  }
}
