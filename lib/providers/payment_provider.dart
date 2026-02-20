import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';

class PaymentProvider with ChangeNotifier {
  bool isLoading = false;
  final CustomerModel? customer;
  num unpaidAmount = 0;
  final List<CheckModel> checks = [];
  final TextEditingController cashAmountController = TextEditingController();
  List<PaymentEnum> selectedPaymentMethods = [];
  Map<dynamic, CheckModel> selectedChecks = {};
  List<CheckModel> availableChecks = [];

  final List<PaymentMethodOption> paymentMethods = [
    PaymentMethodOption(
      type: PaymentEnum.cash,
      icon: Icons.money,
      label: 'نقداً',
      enabled: true,
    ),
    if (UserManager.store?.enableChecks ?? false)
      PaymentMethodOption(
        type: PaymentEnum.checks,
        icon: Icons.check,
        label: 'شيكات',
        enabled: UserManager.store?.enableChecks ?? false,
      ),
  ];

  PaymentProvider({
    this.customer,
    this.unpaidAmount = 0,
  }) {
    if (paymentMethods.length == 1) {
      selectedPaymentMethods.add(paymentMethods.first.type);
    }
  }

  void addPaymentMethod(PaymentEnum method) {
    if (!selectedPaymentMethods.contains(method)) {
      selectedPaymentMethods.add(method);
      notifyListeners();
    }
  }

  double get getCashAmount {
    return double.tryParse(cashAmountController.text) ?? 0;
  }

  void removePaymentMethod(PaymentEnum method) {
    if (selectedPaymentMethods.contains(method)) {
      selectedPaymentMethods.remove(method);
      notifyListeners();
    }
  }

  Future<void> fetchAvailableChecks() async {
    try {
      final response =
          await ApiClient.get('/api/v1/checks/receivable/available');
      final List<dynamic> data = response.data['available_checks'];
      availableChecks = data.map((json) => CheckModel.fromJson(json)).toList();
      notifyListeners();
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
    }
  }

  void selectCheck(CheckModel check) {
    selectedChecks.putIfAbsent(check.id, () => check);
    notifyListeners();
  }

  void unSelectCheck(checkId) {
    selectedChecks.remove(checkId);
    notifyListeners();
  }

  void addCheck(CheckModel check) {
    checks.add(check);
    notifyListeners();
  }

  void removeCheck(int index) {
    checks.removeAt(index);
    notifyListeners();
  }

  num get checksTotal {
    return checks.fold(0.0, (prev, element) => prev + element.amount) +
        selectedChecks.values
            .fold(0.0, (prev, element) => prev + element.amount);
  }

  num get paymentTotal {
    return checksTotal + getCashAmount;
  }

  num get remainingAmount {
    return getUnpaidAmount - paymentTotal;
  }

  num get getUnpaidAmount {
    return unpaidAmount;
  }

  Future<bool> addPayment() async {
    if (!validatePayment()) {
      return false;
    }
    try {
      Map<String, dynamic> paymentDetails = {};

      if (selectedPaymentMethods.contains(PaymentEnum.cash)) {
        paymentDetails['cash'] = getCashAmount;
      }

      if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
        paymentDetails['checks'] = checks.map((e) => e.toJson()).toList();
      }

      final response = await ApiClient.post(
          '/api/v1/customer/${customer!.id}/payment',
          {'paymentDetails': paymentDetails});

      if (response.statusCode == 200) {
        cashAmountController.clear();
        checks.clear();
        // Refresh products logic here
        // Get.find<ProductController>().refreshProducts();
        // Show success message
        return true;
      }
      final errorResponse = FailedResponseModel.fromJson(response.data);
      if (errorResponse.errors.containsKey('products')) {
        errorResponse.errors['products'].forEach((productId, errorMessage) {
          // validationMessages[product] = errorMessage;
        });
      }
      // Show error message
      return false;
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      if (e is DioException) {
        final errorResponse = FailedResponseModel.fromJson(e.response!.data);
        if (errorResponse.errors.containsKey('products')) {
          errorResponse.errors['products'].forEach((productId, errorMessage) {
            // validationMessages[product] = errorMessage;
          });
          errorSnackBar(errorResponse.message ?? 'حدث خطأ ما');
        }
      } else {
        ApiClient.logError(e, s);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return false;
  }

  bool validatePayment() {
    if (selectedPaymentMethods.isEmpty) {
      errorSnackBar('يجب اختيار طريقة دفع واحدة على الأقل');
      return false;
    }

    if (selectedPaymentMethods.contains(PaymentEnum.cash) &&
        getCashAmount <= 0) {
      errorSnackBar('يجب إدخال مبلغ نقدي صحيح');
      return false;
    }
    if (selectedPaymentMethods.contains(PaymentEnum.checks) &&
        selectedChecks.isEmpty &&
        checks.isEmpty) {
      errorSnackBar('يجب إضافة شيك واحد على الأقل');
      return false;
    }
    // if (paymentTotal > getUnpaidAmount) {
    //   errorSnackBar('المبلغ المدفوع أكبر من المبلغ المطلوب');
    //   return false;
    // }
    return true;
  }
}
