import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';

abstract class BasePaymentProvider extends ChangeNotifier {
  bool isLoading = false;

  List<PaymentMethodOption> get paymentMethods => getDefaultPaymentMethods();

  TextEditingController cashAmountController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  // Payment date - defaults to today
  DateTime paymentDate = DateTime.now();

  List<CheckModel> checks = [];

  Map<dynamic, CheckModel> selectedChecks = {};

  ContactModel? selectedContact;

  List<CheckModel> availableChecks = [];
  String? errorMessages;
  PaymentDirection paymentDirection = PaymentDirection.receive;

  /// Amount entered in the cash field.
  num get getCashAmount {
    return num.tryParse(cashAmountController.text) ?? 0;
  }

  num get getChecksTotal {
    if (paymentDirection == PaymentDirection.pay) {
      return selectedChecksTotal +
          checks
              .where((c) => c.type == CheckType.payable)
              .fold(0.0, (sum, check) => sum + (check.amount));
    } else {
      return selectedChecksTotal +
          checks
              .where((c) => c.type == CheckType.receivable)
              .fold(0.0, (sum, check) => sum + (check.amount));
    }
  }

  num get selectedChecksTotal {
    return selectedChecks.values
        .fold(0.0, (sum, check) => sum + (check.amount));
  }

  num get paymentTotal {
    return getCashAmount + getChecksTotal + contactCredit;
  }

  /// The remaining amount due after applying the current payment.
  num get remainingAmount {
    final balance = selectedContact?.balance ?? 0;

    return selectedContact != null
        ? balance +
            ((paymentDirection == PaymentDirection.receive)
                ? -paymentTotal
                : paymentTotal)
        : 0;
  }

  num get unpaidAmount {
    if (selectedContact == null) {
      return 0;
    }

    return paymentDirection == PaymentDirection.receive
        ? selectedContact!.debitAmount
        : selectedContact!.creditAmount;
  }

  num get requiredAmount {
    if (selectedContact == null) {
      return 0;
    }

    return paymentDirection == PaymentDirection.receive
        ? selectedContact!.debitAmount
        : selectedContact!.creditAmount;
  }

  num get contactCredit {
    if (selectedContact == null) {
      return 0;
    }

    num creditAmount = 0;
    if (paymentDirection == PaymentDirection.pay) {
      creditAmount = selectedContact!.debitAmount;
    } else {
      creditAmount = selectedContact!.creditAmount;
    }

    if (unpaidAmount < creditAmount) {
      return unpaidAmount;
    }

    return creditAmount;
  }

  // Select an EXISTING receivable check (used in 'receive' direction)
  void selectCheck(CheckModel check) {
    // Only allow selecting if direction is receive and check is receivable

    selectedChecks[check.id!] = check; // Use check.id! safely
    notifyListeners();
    // Maybe add feedback if selection is disallowed?
  }

  // Unselect an EXISTING receivable check (used in 'receive' direction)
  void unSelectCheck(dynamic checkId) {
    selectedChecks.remove(checkId);
    notifyListeners();
  }

  // Add a NEW check (relevant in both directions, but type should match)
  void addCheck(CheckModel check) {
    checks.add(check);
    notifyListeners();
  }

  // Remove a NEWLY ADDED check from the 'checks' list
  void removeCheck(int index) {
    if (index >= 0 && index < checks.length) {
      checks.removeAt(index);
      notifyListeners();
    }
  }

  // Fetch available EXISTING receivable checks (used for 'receive' direction)
  Future<void> fetchAvailableChecks() async {
    errorMessages = null; // Clear previous errors
    try {
      // The endpoint implies receivable checks, which aligns.
      final response =
          await ApiClient.get('/api/v1/checks/receivable/available');
      final List<dynamic> data = response.data['available_checks'];
      availableChecks = data.map((json) => CheckModel.fromJson(json)).toList();
    } catch (e, s) {
      ApiClient.logError(e, s);
      errorMessages = 'حدث خطأ في جلب الشيكات المتاحة';
    } finally {
      // isLoading = false; // Need isLoading setter
      notifyListeners();
    }
  }

  Map<String, dynamic> preparePaymentDetails({required bool useCredit}) {
    Map<String, dynamic> paymentDetails = {};

    paymentDetails['cash'] = getCashAmount;
    paymentDetails['date'] = paymentDate.toIso8601String();
    if (noteController.text.isNotEmpty) {
      // Added note to payment details
      paymentDetails['note'] = noteController.text;
    }

    if (paymentDirection == PaymentDirection.pay) {
      if (selectedChecks.isNotEmpty) {
        paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();
      }
    }
    final newChecks = checks
        .where((c) => (paymentDirection == PaymentDirection.pay)
            ? c.type == CheckType.payable
            : c.type == CheckType.receivable)
        .toList();
    if (newChecks.isNotEmpty) {
      paymentDetails['new_checks'] = newChecks.map((e) => e.toJson()).toList();
    }

    if (useCredit) {
      if (contactCredit > 0) {
        paymentDetails['contact_credit'] = contactCredit;
      }
    }

    return paymentDetails;
  }

  Future<bool> addPayment({required BuildContext context});

  bool validatePayment();

  @override
  void dispose() {
    cashAmountController.dispose();
    noteController.dispose(); // Dispose note controller
    super.dispose();
  }
}
