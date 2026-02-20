import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpensePaymentProvider extends BasePaymentProvider {
  final ExpenseModel expense;

  ExpensePaymentProvider({required this.expense}) {
    // Expenses are always 'pay' direction
    paymentDirection = PaymentDirection.pay;
    // Load payment methods asynchronously
    loadPaymentMethods();
  }

  @override
  num get newBalance {
    return (expense.unpaidAmount ?? 0) - paymentTotal;
  }

  @override
  Future<bool> addPayment(
      {BuildContext? context, bool fullyPaid = false}) async {
    // Added context and fullyPaid
    if (!validatePayment(context: context)) {
      // Pass context
      return false;
    }
    try {
      isLoading = true;
      notifyListeners();

      String notes = '';
      try {
        notes = noteController.text;
      } catch (e) {
        // Controller may have been disposed
      }

      final response =
          await ApiClient.post('/api/v1/expenses/${expense.id}/payment', {
        'paymentDetails': preparePaymentDetails(useCredit: false),
        'payment_direction': paymentDirection.code,
        'date': paymentDate.toIso8601String(),
        "notes": notes
      });

      if (response.statusCode == 200) {
        clearPaymentState();
        isLoading = false;
        notifyListeners();
        return true;
      }
      // Show error message
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e, s) {
      isLoading = false;
      notifyListeners();
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        if (context != null && context.mounted) {
          errorSnackBar(
              context, errorResponse.message ?? 'somethingWentWrong'.tr());
        }
      } else {
        ApiClient.logError(e, s);
      }
    }
    return false;
  }

  @override
  bool validatePayment(
      {BuildContext? context,
      bool validateProductOnly = false,
      bool isEdit = false}) {
    // Added context and other params
    if (paymentTotal > (expense.unpaidAmount ?? 0)) {
      if (context != null) {
        errorSnackBar(context, 'paidAmountExceedsRemaining'.tr());
      }
      return false;
    }
    return true;
  }

}
