import 'package:dio/dio.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpensePaymentProvider extends BasePaymentProvider {
  final ExpenseModel expense;

  ExpensePaymentProvider({required this.expense}) {
    // Expenses are always 'pay' direction
    paymentDirection = PaymentDirection.pay;
  }

  @override
  num get unpaidAmount => expense.unpaidAmount ?? 0;

  // Use the inherited selectedPaymentMethods list directly
  @override
  List<PaymentEnum> selectedPaymentMethods = [];

  @override
  Future<bool> addPayment() async {
    if (!validatePayment()) {
      return false;
    }
    try {
      isLoading = true;
      notifyListeners();

      final response =
          await ApiClient.post('/api/v1/expenses/${expense.id}/payment', {
        'paymentDetails': preparePaymentDetails(),
        'payment_direction': paymentDirection.code,
      });

      if (response.statusCode == 200) {
        cashAmountController.clear();
        checks.clear();
        selectedChecks.clear(); // Clear selected checks as well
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
        errorSnackBar(errorResponse.message ?? 'حدث خطأ ما');
      } else {
        ApiClient.logError(e, s);
      }
    }
    return false;
  }

  @override
  bool validatePayment() {
    if (selectedPaymentMethods.isEmpty) {
      errorSnackBar('Please select at least one payment method.');
      return false;
    }
    if (selectedPaymentMethods.contains(PaymentEnum.cash) &&
        getCashAmount <= 0) {
      errorSnackBar('Cash amount must be greater than zero.');
      return false;
    }
    if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
      // Check if there's at least one existing receivable check selected OR one new payable check added
      bool hasPayableCheck = checks.any((c) => c.type == CheckType.payable);
      if (selectedChecks.isEmpty && !hasPayableCheck) {
        errorSnackBar('الرجاء اختيار شيك وارد للدفع به أو إضافة شيك صادر جديد');
        return false;
      }
    }
    if (paymentTotal > unpaidAmount) {
      errorSnackBar('Total payment amount exceeds the unpaid amount.');
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    cashAmountController.dispose();
    super.dispose();
  }

// Removed getter override for selectedPaymentMethods
}
