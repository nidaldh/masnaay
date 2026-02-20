import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart'; // Import PaymentMethodOption

class ExpensePaymentProvider extends BasePaymentProvider {
  final ExpenseModel expense;

  ExpensePaymentProvider(
      {required this.expense, this.paymentDirection = PaymentDirection.pay});

  // State
  @override
  bool isLoading = false;

  @override
  num get unpaidAmount => expense.unpaidAmount ?? 0;

  @override
  TextEditingController cashAmountController = TextEditingController();

  @override
  List<CheckModel> checks = []; // For adding payable checks

  @override
  Map<dynamic, CheckModel> selectedChecks = {};

  @override
  ContactModel? get contact => null; // Not applicable for expenses

  // Calculated Getters
  @override
  num get getUnpaidAmount => unpaidAmount;
  List<PaymentEnum> _selectedPaymentMethods = []; // Prefixed with underscore

  @override
  num get paymentTotal => getCashAmount + checksTotal;

  @override
  num get remainingAmount => unpaidAmount - paymentTotal;

  @override
  num get getCashAmount => num.tryParse(cashAmountController.text) ?? 0;

  @override
  num get checksTotal =>
      selectedChecks.values.fold(0, (sum, check) => sum + (check.amount ?? 0));

  @override
  num get totalPaidAmount => paymentTotal;

  @override
  PaymentDirection paymentDirection;

  @override
  Future<bool> addPayment() async {
    if (!validatePayment()) {
      return false;
    }
    try {
      isLoading = true;
      notifyListeners();

      Map<String, dynamic> paymentDetails = {};
      if (selectedPaymentMethods.contains(PaymentEnum.cash)) {
        paymentDetails['cash'] = getCashAmount; // Use getter
      }

      if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
        paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();

        paymentDetails['payable_checks'] =
            checks.map((e) => e.toJson()).toList();
      }

      final response = await ApiClient.post(
          '/api/v1/expenses/${expense.id}/payment',
          {'paymentDetails': paymentDetails});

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
    if (selectedPaymentMethods.contains(PaymentEnum.checks) &&
        selectedChecks.isEmpty &&
        checks.isEmpty) {
      errorSnackBar('Please add or select at least one check.');
      return false;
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

  @override
  List<PaymentEnum> get selectedPaymentMethods => _selectedPaymentMethods;
}
