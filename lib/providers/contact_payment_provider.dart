import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';

enum PaymentDirection { receive, pay }

class ContactPaymentProvider extends BasePaymentProvider {
  @override
  bool isLoading = false;
  @override
  final ContactModel contact;
  @override
  num unpaidAmount = 0;
  @override
  final List<CheckModel> checks = []; // Used for payable checks
  @override
  final TextEditingController cashAmountController = TextEditingController();
  @override
  List<PaymentEnum> selectedPaymentMethods = [];
  @override
  Map<dynamic, CheckModel> selectedChecks = {}; // Used for receivable checks
  @override
  List<CheckModel> availableChecks = [];
  @override
  PaymentDirection paymentDirection;

  ContactPaymentProvider({
    required this.contact,
    required this.paymentDirection,
    this.unpaidAmount = 0,
  }) {
    if (paymentMethods.length == 1) {
      selectedPaymentMethods.add(paymentMethods.first.type);
    }
  }

  @override
  void addPaymentMethod(PaymentEnum method) {
    if (!selectedPaymentMethods.contains(method)) {
      selectedPaymentMethods.add(method);
      notifyListeners();
    }
  }

  @override
  double get getCashAmount {
    return double.tryParse(cashAmountController.text) ?? 0;
  }

  @override
  void removePaymentMethod(PaymentEnum method) {
    if (selectedPaymentMethods.contains(method)) {
      selectedPaymentMethods.remove(method);
      notifyListeners();
    }
  }

  @override
  void selectCheck(CheckModel check) {
    if (paymentDirection == PaymentDirection.pay) {
      // Cannot select receivable checks when paying
      return;
    }
    selectedChecks.putIfAbsent(check.id!, () => check);
    notifyListeners();
  }

  @override
  void unSelectCheck(dynamic checkId) {
    if (paymentDirection == PaymentDirection.pay) {
      // Cannot unselect receivable checks when paying
      return;
    }
    selectedChecks.remove(checkId);
    notifyListeners();
  }

  @override
  void addCheck(CheckModel check) {
    if (paymentDirection == PaymentDirection.receive) {
      // Cannot add payable checks when receiving
      return;
    }
    checks.add(check);
    notifyListeners();
  }

  @override
  void removeCheck(int index) {
    if (paymentDirection == PaymentDirection.receive) {
      // Cannot remove payable checks when receiving
      return;
    }
    checks.removeAt(index);
    notifyListeners();
  }

  @override
  num get checksTotal {
    if (paymentDirection == PaymentDirection.receive) {
      return selectedChecks.values
          .fold(0.0, (prev, element) => prev + element.amount);
    } else {
      // PaymentDirection.pay
      return checks.fold(0.0, (prev, element) => prev + element.amount);
    }
  }

  @override
  num get paymentTotal {
    return checksTotal + getCashAmount;
  }

  @override
  num get remainingAmount {
    return getUnpaidAmount - paymentTotal;
  }

  @override
  num get getUnpaidAmount {
    return paymentDirection == PaymentDirection.receive
        ? contact.debitAmount
        : contact.creditAmount;
  }

  @override
  Future<bool> addPayment() async {
    try {
      isLoading = true;
      notifyListeners();
      if (!validatePayment()) {
        return false;
      }
      Map<String, dynamic> paymentDetails = {};

      if (selectedPaymentMethods.contains(PaymentEnum.cash)) {
        paymentDetails['cash'] = getCashAmount;
      }

      if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
        if (paymentDirection == PaymentDirection.receive) {
          paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();
        } else {
          // PaymentDirection.pay
          paymentDetails['payable_checks'] =
              checks.map((e) => e.toJson()).toList();
        }
      }
      final response = await ApiClient.post(
          '/api/v1/contacts/${contact.id}/payments', {
        'paymentDetails': paymentDetails,
        'payment_direction': paymentDirection.name
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        cashAmountController.clear();
        selectedChecks.clear(); // Clear selected receivable checks
        checks.clear(); // Clear added payable checks
        successSnackBar('تمت إضافة الدفعة بنجاح');
        return true;
      } else {
        final errorResponse = FailedResponseModel.fromJson(response.data);
        errorSnackBar(
            'فشل إضافة الدفعة: ${errorResponse.message ?? 'خطأ غير معروف'}');
      }
      return false;
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      if (e is DioException && e.response != null) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        errorSnackBar('حدث خطأ: ${errorResponse.message ?? 'خطأ غير معروف'}');
      } else {
        errorSnackBar('حدث خطأ: ${e.toString()}');
        ApiClient.logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  @override
  bool validatePayment() {
    if (selectedPaymentMethods.isEmpty) {
      errorSnackBar(paymentDirection == PaymentDirection.receive
          ? 'يجب اختيار طريقة دفع واحدة على الأقل'
          : "الرجاء اختيار طريقة دفع");
      return false;
    }

    if (selectedPaymentMethods.contains(PaymentEnum.cash) &&
        getCashAmount <= 0) {
      errorSnackBar(paymentDirection == PaymentDirection.receive
          ? 'يجب إدخال مبلغ نقدي صحيح'
          : "الرجاء ادخال مبلغ صحيح");
      return false;
    }
    if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
      if (paymentDirection == PaymentDirection.receive &&
          selectedChecks.isEmpty) {
        errorSnackBar('يجب إضافة شيك واحد على الأقل');
        return false;
      }
      if (paymentDirection == PaymentDirection.pay && checks.isEmpty) {
        errorSnackBar("الرجاء إضافة شيك واحد على الأقل للدفع");
        return false;
      }
    }

    // Validation for paidAmount vs unpaidAmount might differ or be common
    // if (paymentTotal > getUnpaidAmount) {
    //   errorSnackBar('المبلغ المدفوع أكبر من المبلغ المطلوب');
    //   return false;
    // }
    return true;
  }

  @override
  num get totalPaidAmount => paymentTotal;

  @override
  void toggleCheckSelection(CheckModel check) {
    if (selectedChecks.containsKey(check.id)) {
      unSelectCheck(check.id!);
    } else {
      selectCheck(check);
    }
  }

  @override
  void dispose() {
    cashAmountController.dispose();
  }
}
