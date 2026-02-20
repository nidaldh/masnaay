import 'package:flutter/widgets.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/providers/payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/snack_bar.dart';

class VendorPaymentProvider extends PaymentProvider {
  VendorModel? vendor;

  VendorPaymentProvider({
    this.vendor,
    super.unpaidAmount = 0,
  });

  num get paidAmount {
    return getCashAmount + checksTotal;
  }

  @override
  Future<bool> addPayment() async {
    try {
      if (!validatePayment()) {
        return false;
      }
      Map<String, dynamic> paymentDetails = {};

      if (selectedPaymentMethods.contains(PaymentEnum
          .cash)) {
        paymentDetails['cash'] = cashAmountController.text;
      }

      if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
        paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();
        paymentDetails['payable_checks'] =
            checks.map((e) => e.toJson()).toList();
      }

      final response = await ApiClient.post(
          '/api/v1/vendor/${vendor!.id}/payment',
          {'paymentDetails': paymentDetails});

      if (response.statusCode == 200) {
        cashAmountController.clear();
        selectedChecks.clear();
        return true;
      }
      return false;
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  @override
  bool validatePayment() {
    if (selectedPaymentMethods.isEmpty) {
      errorSnackBar("الرجاء اختيار طريقة دفع");
      return false;
    } else if (selectedPaymentMethods.contains(PaymentEnum.cash) &&
        cashAmountController.text.isEmpty) {
      errorSnackBar("الرجاء ادخال المبلغ");
      return false;
    } else if (selectedPaymentMethods.contains(PaymentEnum.checks) &&
        selectedChecks.isEmpty &&
        checks.isEmpty) {
      errorSnackBar("الرجاء اختيار شيك واحد على الاقل");
      return false;
    }
    // else if (paidAmount > unpaidAmount) {
    //   errorSnackBar("المبلغ المدفوع اقل من المبلغ المطلوب");
    //   return false;
    // }

    return true;
  }
}
