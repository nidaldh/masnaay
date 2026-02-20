import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ContactPaymentProvider extends BasePaymentProvider {
  @override
  bool isLoading = false;

  @override
  final TextEditingController cashAmountController = TextEditingController();
  @override
  List<PaymentEnum> selectedPaymentMethods = [];
  @override
  Map<dynamic, CheckModel> selectedChecks = {};

  ContactPaymentProvider({
    required contact,
    required paymentDirection,
    // Removed default value assignment for unpaidAmount as it's now a getter
  }) {
    selectedContact = contact;
    this.paymentDirection = paymentDirection;
    // Initialize unpaidAmount if needed, maybe fetch initial value?
    // Or rely on the getter override.
    if (paymentMethods.length == 1) {
      selectedPaymentMethods.add(paymentMethods.first.type);
    }
  }

  // NOTE: Removed overrides for getCashAmount, addCheck, removeCheck, checksTotal,
  // paymentTotal, remainingAmount, getUnpaidAmount, totalPaidAmount
  // as they should now be correctly inherited from BasePaymentProvider.
  // Subclasses only need to override `unpaidAmount` getter based on context.

  @override
  Future<bool> addPayment() async {
    try {
      isLoading = true;
      notifyListeners();
      if (!validatePayment()) {
        return false;
      }

      await ApiClient.post('/api/v1/contacts/${selectedContact!.id}/payments', {
        'paymentDetails': preparePaymentDetails(useCredit: false),
        'payment_direction': paymentDirection.name
      });

      cashAmountController.clear();
      selectedChecks.clear();
      checks.clear();
      successSnackBar('تمت إضافة الدفعة بنجاح');
      return true;
    } catch (e, s) {
      print(s);
      if (e is DioException) {
        errorSnackBar(e.response?.data['message'] ?? e.message);
      } else {
        debugPrint(e.toString());
        debugPrint(s.toString());
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  @override
  bool validatePayment() {
    if (selectedContact == null) {
      errorSnackBar('الرجاء اختيار الشهص ');
      return false;
    }

    if (paymentTotal == 0) {
      errorSnackBar('يجب ادخال تفاصيل الدفعة');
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
