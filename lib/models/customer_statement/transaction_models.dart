import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/number_formatter.dart';

enum TransactionType {
  openingBalance('opening_balance'),
  order('order'),
  purchase('purchase'),
  payment('payment'),
  returnProducts('return'),
  check('check');

  final String code;

  const TransactionType(this.code);

  static TransactionType fromCode(String code) {
    return TransactionType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => openingBalance,
    );
  }
}

abstract class TransactionBase {
  final dynamic id;
  final DateTime date;
  final TransactionType type;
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
      case 'return':
        return ReturnTransaction.fromJson(json);
      default:
        return OpeningBalanceTransaction.fromJson(json);
    }
  }
}

class OpeningBalanceTransaction extends TransactionBase {
  OpeningBalanceTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    super.notes,
  }) : super(type: TransactionType.openingBalance);

  factory OpeningBalanceTransaction.fromJson(Map<String, dynamic> json) {
    return OpeningBalanceTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
      notes: json['notes'],
    );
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
  }) : super(type: TransactionType.order);

  factory OrderTransaction.fromJson(Map<String, dynamic> json) {
    return OrderTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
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
  }) : super(type: TransactionType.purchase);

  factory PurchaseTransaction.fromJson(Map<String, dynamic> json) {
    return PurchaseTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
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
  }) : super(type: TransactionType.payment);

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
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
  }) : super(type: TransactionType.check);

  factory CheckTransaction.fromJson(Map<String, dynamic> json) {
    return CheckTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
      status: json['status'],
      notes: json['notes'],
    );
  }
}

class ReturnTransaction extends TransactionBase {
  final ReturnType returnType;

  ReturnTransaction({
    required super.id,
    required super.date,
    required super.reference,
    required super.balanceEffect,
    required super.balance,
    required this.returnType,
    super.notes,
  }) : super(type: TransactionType.returnProducts);

  factory ReturnTransaction.fromJson(Map<String, dynamic> json) {
    return ReturnTransaction(
      id: json['id'],
      date: DateTime.parse(json['date']),
      reference: json['reference'],
      balanceEffect: NumExt.fromString(json['balance_effect']).toDouble(),
      balance: NumExt.fromString(json['balance']).toDouble(),
      returnType: ReturnType.values.firstWhere(
        (type) => type.name == json['return_type'],
        orElse: () => ReturnType.customer,
      ),
      notes: json['notes'],
    );
  }
}
