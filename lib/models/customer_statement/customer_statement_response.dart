import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/customer_statement/statement_summary.dart';
import 'package:mahaly/models/customer_statement/transaction_models.dart';

class CustomerStatementResponse {
  final ContactModel customer;
  final List<TransactionBase> transactions;
  final StatementSummary summary;

  CustomerStatementResponse({
    required this.customer,
    required this.transactions,
    required this.summary,
  });

  factory CustomerStatementResponse.fromJson(Map<String, dynamic> json) {
    return CustomerStatementResponse(
      customer: ContactModel.fromJson(json['contact']),
      transactions: (json['transactions'] as List)
          .map((tx) => TransactionBase.fromJson(tx))
          .toList(),
      summary: StatementSummary.fromJson(json['summary']),
    );
  }
}
