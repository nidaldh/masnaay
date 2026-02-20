import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';

abstract class BasePaymentProvider extends ChangeNotifier {
  // State
  bool get isLoading;

  num get unpaidAmount;

  List<PaymentEnum> get selectedPaymentMethods;

  TextEditingController get cashAmountController;

  List<CheckModel> get checks; // For adding payable checks
  Map<dynamic, CheckModel>
      get selectedChecks; // For selecting receivable checks
  ContactModel? get contact; // Optional: Only if BaseScreen needs direct access
  List<CheckModel> availableChecks = []; // Add availableChecks getter

  // Calculated Getters (implement in concrete classes)
  num get getUnpaidAmount; // Add getUnpaidAmount
  num get remainingAmount; // Add remainingAmount
  num get getCashAmount;

  String? errorMessages;

  num get checksTotal;

  num get totalPaidAmount;

  num get paymentTotal;

  PaymentDirection paymentDirection = PaymentDirection.receive;

  List<PaymentMethodOption> get paymentMethods => getDefaultPaymentMethods();

  // Common Methods
  void togglePaymentMethod(PaymentEnum method) {
    if (selectedPaymentMethods.contains(method)) {
      selectedPaymentMethods.remove(method);
    } else {
      selectedPaymentMethods.add(method);
    }
    notifyListeners();
  }

  // Common logic for selecting a receivable check
  void selectCheck(CheckModel check) {
    if (check.id != null) {
      selectedChecks[check.id] = check;
      notifyListeners();
    }
  }

  // Common logic for unselecting a receivable check
  void unSelectCheck(dynamic checkId) {
    selectedChecks.remove(checkId);
    notifyListeners();
  }

  // Common logic for toggling receivable check selection
  void toggleCheckSelection(CheckModel check) {
    if (selectedChecks.containsKey(check.id)) {
      unSelectCheck(check.id!); // Calls the concrete method above
    } else {
      selectCheck(check); // Calls the concrete method above
    }
    // notifyListeners() is called within select/unSelect
  }

  // Common logic for adding a payable check
  void addCheck(CheckModel check) {
    checks.add(check);
    notifyListeners();
  }

  // Common logic for removing a payable check
  void removeCheck(int index) {
    if (index >= 0 && index < checks.length) {
      checks.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> fetchAvailableChecks() async {
    if (paymentDirection == PaymentDirection.receive) {
      return;
    }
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

  Future<bool> addPayment();

  bool validatePayment();

  @override
  void dispose() {
    // Subclasses should call super.dispose()
    super.dispose();
  }
}
