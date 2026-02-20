import 'package:dio/dio.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpensePaymentProvider extends PaymentProvider {
  final ExpenseModel expense;

  ExpensePaymentProvider({required this.expense, super.unpaidAmount});

  @override
  Future<bool> addPayment() async {
    if (!validatePayment()) {
      return false;
    }
    try {
      Map<String, dynamic> paymentDetails = {};
      if (selectedPaymentMethods.contains(PaymentEnum.cash)) {
        paymentDetails['cash'] = cashAmountController.text;
      }

      if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
        paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();

        paymentDetails['payable_checks'] =
            checks.map((e) => e.toJson()).toList();
      }

      final response = await ApiService().postRequest(
          '/api/v1/expenses/${expense.id}/payment',
          {'paymentDetails': paymentDetails});

      if (response.statusCode == 200) {
        cashAmountController.clear();
        checks.clear();
        return true;
      }
      // Show error message
      return false;
    } catch (e, s) {
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        errorSnackBar(errorResponse.message ?? 'حدث خطأ ما');
      } else {
        ApiService().logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
