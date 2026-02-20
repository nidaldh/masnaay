class ExpenseModel {
  final int id;
  final String name;
  final String category;
  final String date;
  final num total;
  final num paidAmount;
  final int storeId;
  final String createdAt;
  final String updatedAt;
  final List<ExpenseTransaction> transactions;

  ExpenseModel({
    required this.id,
    required this.name,
    required this.category,
    required this.date,
    required this.total,
    required this.paidAmount,
    required this.storeId,
    required this.createdAt,
    required this.updatedAt,
    required this.transactions,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      date: json['date'],
      total: json['total'],
      paidAmount: json['paid_amount'],
      storeId: json['store_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      transactions: (json['transactions'] as List)
          .map((i) => ExpenseTransaction.fromJson(i))
          .toList(),
    );
  }
}

class ExpenseTransaction {
  final int id;
  final dynamic expenseId;
  final num amount;
  final String date;
  final String description;

  ExpenseTransaction({
    required this.id,
    required this.expenseId,
    required this.amount,
    required this.date,
    required this.description,
  });

  factory ExpenseTransaction.fromJson(Map<String, dynamic> json) {
    return ExpenseTransaction(
      id: json['id'],
      expenseId: json['expense_id'],
      amount: json['amount'],
      date: json['date'],
      description: json['description'] ?? '',
    );
  }
}
