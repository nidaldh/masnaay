import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

/// Enum for different cash transaction types
enum CashTransactionType {
  salePayment,
  withdrawal,
  expense,
  deposit,
  payableCheck,
  receivableCheck,
  other,
}

/// Shared model for cash transactions
class CashTransaction {
  final dynamic id;
  final num amount;
  final DateTime createdAt;
  final String? expenseCategory;
  final String? contactName;
  final dynamic orderId;
  final dynamic contactId;
  final dynamic expenseId;
  final dynamic payableCheck;
  final dynamic receivableCheck;

  CashTransaction({
    required this.id,
    required this.amount,
    required this.createdAt,
    this.expenseCategory,
    this.contactName,
    this.orderId,
    this.contactId,
    this.expenseId,
    this.payableCheck,
    this.receivableCheck,
  });

  /// Gets the transaction type based on the transaction data
  CashTransactionType get type {
    if (expenseCategory != null) {
      return CashTransactionType.expense;
    } else if (payableCheck != null) {
      return CashTransactionType.payableCheck;
    } else if (receivableCheck != null) {
      return CashTransactionType.receivableCheck;
    } else if (orderId != null) {
      return CashTransactionType.salePayment;
    } else if (contactName != null && amount < 0) {
      return CashTransactionType.withdrawal;
    } else if (contactName != null && amount > 0) {
      return CashTransactionType.deposit;
    } else if (amount < 0) {
      return CashTransactionType.withdrawal;
    } else {
      return CashTransactionType.other;
    }
  }

  /// Gets the contact for this transaction
  Contact? get contact {
    if (contactName != null && contactId != null) {
      return Contact(id: contactId, name: contactName!);
    }
    return null;
  }

  factory CashTransaction.fromJson(Map<String, dynamic> json) {
    return CashTransaction(
      id: json['id'],
      amount: NumExt.fromString(json['amount']),
      createdAt: DateTime.parse(json['created_at'] as String),
      expenseCategory: json['expense_category'] as String?,
      contactName: json['contact_name'] as String?,
      orderId: json['order_id'],
      contactId: json['contact_id'],
      expenseId: json['expense_id'],
      payableCheck: json['check_payable'],
      receivableCheck: json['check_receivable'],
    );
  }
}

/// Simple contact model for cash transactions
class Contact {
  final dynamic id;
  final String name;

  Contact({required this.id, required this.name});
}

/// Creates a styled dropdown form field
DropdownButtonFormField<T> buildDropdown<T>({
  required String label,
  required List<T> items,
  required T? value,
  required void Function(T?) onChanged,
  required String? Function(T?) validator,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Sizes.radius_10),
    borderSide: const BorderSide(color: Colors.blue, width: 1.0),
  );

  final errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Sizes.radius_10),
    borderSide: const BorderSide(color: Colors.red, width: 1.0),
  );

  return DropdownButtonFormField<T>(
    decoration: InputDecoration(
      labelText: label,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: Colors.blue, width: 2.0),
      ),
      errorBorder: errorBorder,
      focusedErrorBorder: errorBorder.copyWith(
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(item.toString()),
          ),
        )
        .toList(),
    initialValue: value,
    onChanged: onChanged,
    validator: validator,
  );
}

/// Helper function to generate a list of years
List<int> generateYears(int startYear, int endYear) {
  return List.generate(
    (endYear - startYear + 1),
    (index) => endYear - index,
  );
}

/// Builds transaction detail string
String buildTransactionDetail(CashTransaction transaction) {
  if (transaction.expenseCategory != null) {
    return 'cashDetailExpense'.tr(args: [transaction.expenseCategory!]);
  } else if (transaction.contactName != null) {
    if (transaction.amount > 0) {
      return 'cashDetailFromContact'.tr(args: [transaction.contactName!]);
    }
    return 'cashDetailToContact'.tr(args: [transaction.contactName!]);
  } else if (transaction.orderId != null) {
    return 'cashDetailFromOrder'.tr(args: [transaction.orderId.toString()]);
  } else if (transaction.payableCheck != null) {
    return 'cashDetailPayableCheck'
        .tr(args: [transaction.payableCheck.toString()]);
  } else if (transaction.receivableCheck != null) {
    return 'cashDetailReceivableCheck'
        .tr(args: [transaction.receivableCheck.toString()]);
  } else {
    return 'cashDetailGeneral'.tr();
  }
}

/// Gets transaction type as a string
String getTransactionType(CashTransaction transaction) {
  if (transaction.expenseCategory != null) {
    return 'cashTypeExpense'.tr();
  } else if (transaction.contactName != null) {
    return transaction.amount > 0
        ? 'cashTypeIncoming'.tr()
        : 'cashTypeOutgoing'.tr();
  } else if (transaction.orderId != null) {
    return 'cashTypeSales'.tr();
  } else if (transaction.payableCheck != null ||
      transaction.receivableCheck != null) {
    return 'cashTypeCheck'.tr();
  } else {
    return 'cashTypeCash'.tr();
  }
}

/// Gets the color for a transaction type
Color getTransactionTypeColor(CashTransaction transaction) {
  if (transaction.amount > 0) {
    return Colors.green;
  } else {
    return Colors.red;
  }
}
