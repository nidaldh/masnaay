abstract class TransactionBase {
  final int id;
  final DateTime date;
  final String type;
  final String reference;
  final double balanceEffect;
  final double balance;
  final String? notes;

  TransactionBase({
    required this.id,
    required this.date,
    required this.type,
    required this.reference,
    required this.balanceEffect,
    required this.balance,
    this.notes,
  });

  factory TransactionBase.fromJson(Map<String, dynamic> json) {
    final type = json['type'];

    switch (type) {
      case 'order':
        return OrderTransaction.fromJson(json);
      case 'purchase':
        return PurchaseTransaction.fromJson(json);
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
  OrderTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    super.notes,
  }) : super(type: 'order');

  factory OrderTransaction.fromJson(Map<String, dynamic> json) {
    return OrderTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      notes: json['notes'],
    );
  }
}

class PurchaseTransaction extends TransactionBase {
  PurchaseTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    super.notes,
  }) : super(type: 'purchase');

  factory PurchaseTransaction.fromJson(Map<String, dynamic> json) {
    return PurchaseTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      notes: json['notes'],
    );
  }
}

class PaymentTransaction extends TransactionBase {
  PaymentTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    super.notes,
  }) : super(type: 'payment');

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      notes: json['notes'],
    );
  }
}

class CheckTransaction extends TransactionBase {
  final String status;

  CheckTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    required this.status,
    super.notes,
  }) : super(type: 'check');

  factory CheckTransaction.fromJson(Map<String, dynamic> json) {
    return CheckTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: json['balance_effect'].toDouble(),
      balance: json['balance'].toDouble(),
      status: json['status'],
      notes: json['notes'],
    );
  }
}
