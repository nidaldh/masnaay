import 'package:flutter/widgets.dart';
import 'package:mahaly/models/report/income_statement_model.dart';
import 'package:mahaly/utils/api_client.dart';

class ReportProvider with ChangeNotifier {
  Future<IncomeStatementModel?> fetchIncomeStatement(
      String startDate, String endDate) async {
    try {
      final response = await ApiClient.get(
        '/api/v1/statement/income-statement-details',
        query: {
          'start_date': startDate,
          'end_date': endDate,
        },
        isAuth: true,
      );
      return IncomeStatementModel.fromJson(response.data);
    } catch (e) {
      ApiClient.logError(e, StackTrace.current);
      rethrow;
    }
  }
}
