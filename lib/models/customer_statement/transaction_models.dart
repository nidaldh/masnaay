// transaction_models.dart
abstract class TransactionBase {
  final int id;
  final DateTime date;
  final String type;
  final String reference;
  final double balanceEffect;
  final double balance;

  TransactionBase({
    required this.id,
    required this.date,
    required this.type,
    required this.reference,
    required this.balanceEffect,
    required this.balance,
  });

  factory TransactionBase.fromJson(Map<String, dynamic> json) {
    final type = json['type'];

    switch (type) {
      case 'order':
        return OrderTransaction.fromJson(json);
      case 'payment':
        return PaymentTransaction.fromJson(json);
      case 'check':
        return CheckTransaction.fromJson(json);
      default:
        throw Exception('Unknown transaction type: $type');
    }
  }
}

class OrderTransaction extends TransactionBase {
  final double totalPrice;
  final double paidAmount;
  final double unpaidAmount;

  OrderTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    required this.totalPrice,
    required this.paidAmount,
    required this.unpaidAmount,
  }) : super(type: 'order');

  factory OrderTransaction.fromJson(Map<String, dynamic> json) {
    return OrderTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      totalPrice: json['totalPrice'].toDouble(),
      paidAmount: json['paidAmount'].toDouble(),
      unpaidAmount: json['unpaidAmount'].toDouble(),
    );
  }
}

class PaymentTransaction extends TransactionBase {
  final double amount;

  PaymentTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    required this.amount,
  }) : super(type: 'payment');

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      amount: json['amount'].toDouble(),
    );
  }
}

class CheckTransaction extends TransactionBase {
  final double amount;
  final String status;
  final String dueDate;

  CheckTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    required this.amount,
    required this.status,
    required this.dueDate,
  }) : super(type: 'check');

  factory CheckTransaction.fromJson(Map<String, dynamic> json) {
    return CheckTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      amount: json['amount'].toDouble(),
      status: json['status'],
      dueDate: json['due_date'],
    );
  }
}