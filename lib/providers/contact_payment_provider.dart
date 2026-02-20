import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ContactPaymentProvider extends BasePaymentProvider {
  ContactPaymentProvider({
    required contact,
    required paymentDirection,
    // Removed default value assignment for unpaidAmount as it's now a getter
  }) {
    selectedContact = contact;
    this.paymentDirection = paymentDirection;
  }

  // NOTE: Removed overrides for getCashAmount, addCheck, removeCheck, checksTotal,
  // paymentTotal, remainingAmount, getUnpaidAmount, totalPaidAmount
  // as they should now be correctly inherited from BasePaymentProvider.
  // Subclasses only need to override `unpaidAmount` getter based on context.

  @override
  Future<bool> addPayment(
      {BuildContext? context, bool fullyPaid = false}) async {
    // Added context and fullyPaid to match base
    if (context == null) {
      print("ContactPaymentProvider.addPayment: BuildContext is null.");
      return false;
    }
    try {
      isLoading = true;
      notifyListeners();
      if (!validatePayment(context: context)) {
        // Pass context
        return false;
      }

      await ApiClient.post('/api/v1/contacts/${selectedContact!.id}/payments', {
        'paymentDetails': preparePaymentDetails(useCredit: false),
        'payment_direction': paymentDirection.code,
        'date': paymentDate.toIso8601String(),
        "notes": noteController.text
      });

      cashAmountController.clear();
      selectedChecks.clear();
      checks.clear();
      successSnackBar(
          context, 'paymentAddedSuccessfully'.tr()); // Pass context
      return true;
    } catch (e, s) {
      print(s);
      if (e is DioException) {
        errorSnackBar(
            context,
            e.response?.data['message'] ??
                e.message ??
                'Error'); // Pass context
      } else {
        debugPrint(e.toString());
        debugPrint(s.toString());
        errorSnackBar(context, 'An unexpected error occurred.'); // Pass context
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  @override
  bool validatePayment(
      {BuildContext? context,
      bool validateProductOnly = false,
      bool isEdit = false}) {
    // Added context and other params to match base
    if (context == null) {
      print("ContactPaymentProvider.validatePayment: BuildContext is null.");
      // Decide how to handle this. Returning false might be safest.
      return false;
    }
    if (selectedContact == null) {
      errorSnackBar(context, 'pleaseSelectContact'.tr()); // Pass context
      return false;
    }

    if (paymentTotal == 0) {
      errorSnackBar(
          context, 'pleaseEnterPaymentDetails'.tr()); // Pass context
      return false;
    }

    // Validation for paidAmount vs unpaidAmount might differ or be common
    // if (paymentTotal > getUnpaidAmount) {
    //   errorSnackBar('المبلغ المدفوع أكبر من المبلغ المطلوب');
    //   return false;
    // }
    return true;
  }

  // No need to override totalPaidAmount, inherited from base.

  @override
  void dispose() {
    super.dispose();
    cashAmountController.dispose();
  }
}
