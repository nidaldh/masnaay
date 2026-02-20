// lib/models/payment_model.dart
import 'package:flutter/material.dart';

class PaymentModel {
  final dynamic id;
  final String? checkNumber;
  final String? issuerName;
  final double amount;
  final DateTime? dueDate;
  final String? status;
  final String? bank;
  final String type;
  final DateTime? createdAt;

  PaymentModel({
    required this.id,
    this.checkNumber,
    this.issuerName,
    required this.amount,
    this.dueDate,
    required this.status,
    this.bank,
    required this.type,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'],
      checkNumber: json['check_number'],
      issuerName: json['issuer_name'],
      amount: json['amount'].toDouble(),
      dueDate:
          json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      status: json['status'],
      bank: json['bank'],
      type: json['type'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
