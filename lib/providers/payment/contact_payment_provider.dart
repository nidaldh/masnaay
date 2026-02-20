import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/providers/payment/base_payment_provider.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ContactPaymentProvider extends BasePaymentProvider {
  ContactPaymentProvider({
    required ContactModel? contact,
    required PaymentDirection paymentDirection,
  }) {
    selectedContact = contact;
    this.paymentDirection = paymentDirection;
  }

  @override
  num get newBalance {
    if (selectedContact == null) {
      return 0;
    }
    if (paymentDirection == PaymentDirection.receive) {
      return selectedContact!.balance - paymentTotal;
    }
    return selectedContact!.balance + paymentTotal;
  }

  @override
  Future<bool> addPayment(
      {BuildContext? context, bool fullyPaid = false}) async {
    // Added context and fullyPaid to match base
    if (context == null) {
      Logger.warning("ContactPaymentProvider.addPayment: BuildContext is null.",
          'payment');
      return false;
    }
    try {
      isLoading = true;
      notifyListeners();
      if (!validatePayment(context: context)) {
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
      selectedContact = null;
      noteController.clear();
      paymentDate = DateTime.now();
      if (context.mounted) {
        successSnackBar(
            context, 'paymentAddedSuccessfully'.tr()); // Pass context
      }
      return true;
    } catch (e, s) {
      Logger.error('Error in addPayment', 'payment', e, s);
      if (e is DioException) {
        if (context.mounted) {
          errorSnackBar(
              context,
              e.response?.data['message'] ??
                  e.message ??
                  'Error'); // Pass context
        }
      } else {
        debugPrint(e.toString());
        debugPrint(s.toString());
        if (context.mounted) {
          errorSnackBar(
              context, 'An unexpected error occurred.'); // Pass context
        }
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
      Logger.warning(
          "ContactPaymentProvider.validatePayment: BuildContext is null.",
          'payment');
      // Decide how to handle this. Returning false might be safest.
      return false;
    }
    if (selectedContact == null) {
      errorSnackBar(context, 'pleaseSelectContact'.tr()); // Pass context
      return false;
    }

    if (paymentTotal == 0) {
      errorSnackBar(context, 'pleaseEnterPaymentDetails'.tr()); // Pass context
      return false;
    }

    return true;
  }

  // No need to override totalPaidAmount, inherited from base.

  @override
  void dispose() {
    super.dispose();
    cashAmountController.dispose();
  }
}
