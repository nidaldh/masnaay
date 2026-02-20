import 'package:flutter/material.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/models/check_request_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/services/checks_service.dart';
import 'package:mahaly/services/payment_method_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/widgets/common/payment_widgets.dart';

abstract class BasePaymentProvider extends ChangeNotifier {
  bool isLoading = false;
  bool _disposed = false;

  List<PaymentMethodOption> get paymentMethods => getDefaultPaymentMethods();

  TextEditingController cashAmountController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  DateTime paymentDate = DateTime.now();

  List<CheckModel> checks = [];

  Map<dynamic, CheckModel> selectedChecks = {};

  ContactModel? selectedContact;

  List<CheckModel> availableChecks = [];
  String? errorMessages;
  PaymentDirection paymentDirection = PaymentDirection.receive;

  // Payment method state management
  List<PaymentMethodModel> availablePaymentMethods = [];
  Map<int, num> paymentMethodAmounts = {};
  Map<int, String?> paymentMethodReferences = {};
  int? selectedPaymentMethodId;
  bool isLoadingPaymentMethods = false;

  /// Get cash amount - tries payment method amounts first, then falls back to controller
  num get getCashAmount {
    // Try to get from payment method amounts first
    final cashMethod =
        PaymentMethodService.getCashMethod(availablePaymentMethods);
    if (cashMethod != null && paymentMethodAmounts.containsKey(cashMethod.id)) {
      return paymentMethodAmounts[cashMethod.id] ?? 0;
    }
    // Fallback to controller - check if disposed first
    if (_disposed) {
      return 0;
    }
    try {
      final amount = num.tryParse(cashAmountController.text) ?? 0;
      return amount;
    } catch (e) {
      // Controller may have been disposed
      return 0;
    }
  }

  /// Amount required for the transaction (overridden in specific providers like SalesProvider)
  num get requiredAmount => 0;

  num get newBalance;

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

  /// Total from all payment methods
  num get getPaymentMethodsTotal {
    return paymentMethodAmounts.values.fold(0.0, (sum, amount) => sum + amount);
  }

  /// Whether the "Checks" payment method is currently selected/active in the transaction
  bool get isChecksMethodSelected {
    final checksMethod =
        PaymentMethodService.getChecksMethod(availablePaymentMethods);
    return checksMethod != null &&
        paymentMethodAmounts.containsKey(checksMethod.id);
  }

  num get paymentTotal {
    num total = getPaymentMethodsTotal + contactCredit;

    // Ensure getChecksTotal is included if the "Checks" method is not in the map
    // This handles cases where checks are added but the method hasn't been explicitly selected in the multi-payment UI
    final checksMethod =
        PaymentMethodService.getChecksMethod(availablePaymentMethods);
    if (checksMethod == null ||
        !paymentMethodAmounts.containsKey(checksMethod.id)) {
      total += getChecksTotal;
    }

    return total;
  }

  num get netTotal {
    return 0;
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

    if (netTotal < creditAmount) {
      return netTotal;
    }

    return creditAmount;
  }

  // Select an EXISTING receivable check (used in 'receive' direction)
  void selectCheck(CheckModel check) {
    // Only allow selecting if direction is receive and check is receivable

    selectedChecks[check.id!] = check; // Use check.id! safely
    _syncChecksTotalToPaymentMap();
    if (!_disposed) notifyListeners();
    // Maybe add feedback if selection is disallowed?
  }

  // Unselect an EXISTING receivable check (used in 'receive' direction)
  void unSelectCheck(dynamic checkId) {
    selectedChecks.remove(checkId);
    _syncChecksTotalToPaymentMap();
    if (!_disposed) notifyListeners();
  }

  // Add a NEW check (relevant in both directions, but type should match)
  void addCheck(CheckModel check) {
    checks.add(check);
    _syncChecksTotalToPaymentMap();
    if (!_disposed) notifyListeners();
  }

  // Remove a NEWLY ADDED check from the 'checks' list
  void removeCheck(int index) {
    if (index >= 0 && index < checks.length) {
      checks.removeAt(index);
      _syncChecksTotalToPaymentMap();
      if (!_disposed) notifyListeners();
    }
  }

  /// Keep the "Checks" payment method amount in sync with the actual checks total
  void _syncChecksTotalToPaymentMap() {
    final checksMethod =
        PaymentMethodService.getChecksMethod(availablePaymentMethods);
    if (checksMethod != null) {
      if (getChecksTotal > 0) {
        // If there are checks, ensure the method is in the map and synced
        paymentMethodAmounts[checksMethod.id] = getChecksTotal;
      } else if (paymentMethodAmounts.containsKey(checksMethod.id)) {
        // If checks total is 0, update the map value to 0
        paymentMethodAmounts[checksMethod.id] = 0;
      }
    }
  }

  // Fetch available EXISTING receivable checks (used for 'receive' direction)
  Future<void> fetchAvailableChecks() async {
    errorMessages = null; // Clear previous errors
    try {
      final checksService = ChecksService.receivable();
      final result = await checksService.getAll(status: CheckStatus.pending);

      if (result.error != null) {
        errorMessages =
            result.error!.message ?? 'حدث خطأ في جلب الشيكات المتاحة';
      } else if (result.data != null) {
        availableChecks = result.data!.checks;
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      errorMessages = 'حدث خطأ في جلب الشيكات المتاحة';
    } finally {
      if (!_disposed) notifyListeners();
    }
  }

  Map<String, dynamic> preparePaymentDetails({required bool useCredit}) {
    Map<String, dynamic> paymentDetails = {};

    // Build payments array
    List<Map<String, dynamic>> payments = [];

    // Process each payment method with amount
    for (var entry in paymentMethodAmounts.entries) {
      final methodId = entry.key;
      final amount = entry.value;
      final method = getPaymentMethodById(methodId);

      if (method == null || amount <= 0) continue;

      Map<String, dynamic> payment = {
        'payment_method_id': methodId,
        'amount': amount,
      };

      // Add reference if provided
      if (paymentMethodReferences.containsKey(methodId)) {
        payment['transaction_reference'] = paymentMethodReferences[methodId];
      }

      // Handle Checks method specially
      if (method.isChecks()) {
        // Add checks data if available
        if (paymentDirection == PaymentDirection.pay &&
            selectedChecks.isNotEmpty) {
          payment['receivable_check_ids'] = selectedChecks.keys.toList();
        }

        final newChecks = checks
            .where((c) => (paymentDirection == PaymentDirection.pay)
                ? c.type == CheckType.payable
                : c.type == CheckType.receivable)
            .toList();
        if (newChecks.isNotEmpty) {
          payment['new_checks'] = newChecks
              .map((check) => CheckRequestModel.fromCheckModel(check))
              .toList();
        }
      }

      payments.add(payment);
    }

    // Legacy support: If no new structure, fall back to legacy
    if (payments.isEmpty) {
      // Legacy structure for backward compatibility
      paymentDetails['cash'] = getCashAmount;

      if (paymentDirection == PaymentDirection.pay &&
          selectedChecks.isNotEmpty) {
        paymentDetails['receivable_check_ids'] = selectedChecks.keys.toList();
      }

      final newChecks = checks
          .where((c) => (paymentDirection == PaymentDirection.pay)
              ? c.type == CheckType.payable
              : c.type == CheckType.receivable)
          .toList();
      if (newChecks.isNotEmpty) {
        paymentDetails['new_checks'] = newChecks
            .map((check) => CheckRequestModel.fromCheckModel(check))
            .toList();
      }
    } else {
      // New structure
      paymentDetails['payments'] = payments;
    }

    // Common fields
    paymentDetails['date'] = paymentDate.toIso8601String();
    if (!_disposed) {
      try {
        if (noteController.text.isNotEmpty) {
          paymentDetails['note'] = noteController.text;
        }
      } catch (e) {
        // Controller may have been disposed
      }
    }

    if (useCredit && contactCredit > 0) {
      paymentDetails['contact_credit'] = contactCredit;
    }

    return paymentDetails;
  }

  Future<bool> addPayment({required BuildContext context});

  bool validatePayment();

  @override
  void dispose() {
    _disposed = true;
    cashAmountController.dispose();
    noteController.dispose(); // Dispose note controller
    super.dispose();
  }

  void updateCashAmount(String? value) {
    if (_disposed) {
      return;
    }
    try {
      cashAmountController.text = value.toString();
      if (!_disposed) notifyListeners();
    } catch (e) {
      // Controller may have been disposed
    }
  }

  void updatePaymentDate(DateTime date) {
    paymentDate = date;
    if (!_disposed) notifyListeners();
  }

  // Payment method management methods

  /// Load payment methods from API
  Future<void> loadPaymentMethods() async {
    isLoadingPaymentMethods = true;
    if (!_disposed) notifyListeners();

    try {
      final result = await PaymentMethodService.getAvailablePaymentMethods();
      if (result.data != null) {
        availablePaymentMethods = result.data!;

        // Auto-select or auto-add logic
        if (availablePaymentMethods.length == 1) {
          final method = availablePaymentMethods.first;
          selectedPaymentMethodId = method.id;

          // Auto-add it to the transaction if none are added yet
          if (paymentMethodAmounts.isEmpty) {
            setPaymentMethodAmount(method.id, requiredAmount);
          }
        } else {
          // Auto-select Cash method if available
          final cashMethod =
              PaymentMethodService.getCashMethod(availablePaymentMethods);
          if (cashMethod != null) {
            selectedPaymentMethodId = cashMethod.id;
          }
        }
      } else if (result.error != null) {
        // Log error but don't block UI - fallback to default methods
        debugPrint('Error loading payment methods: ${result.error?.message}');
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      debugPrint('Exception loading payment methods: $e');
    } finally {
      isLoadingPaymentMethods = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Select a payment method
  void selectPaymentMethod(int methodId) {
    selectedPaymentMethodId = methodId;
    if (!_disposed) notifyListeners();
  }

  /// Set amount for a payment method
  void setPaymentMethodAmount(int methodId, num amount) {
    final method = getPaymentMethodById(methodId);
    if (method != null && method.isChecks()) {
      // For checks, the amount is always derived from the checks list
      paymentMethodAmounts[methodId] = getChecksTotal;
    } else if (amount >= 0) {
      paymentMethodAmounts[methodId] = amount;
    } else {
      paymentMethodAmounts.remove(methodId);
      paymentMethodReferences.remove(methodId);
    }
    if (!_disposed) notifyListeners();
  }

  /// Set reference for a payment method
  void setPaymentMethodReference(int methodId, String? reference) {
    if (reference != null && reference.isNotEmpty) {
      paymentMethodReferences[methodId] = reference;
    } else {
      paymentMethodReferences.remove(methodId);
    }
    if (!_disposed) notifyListeners();
  }

  /// Remove a payment method from the transaction
  void removePaymentMethod(int methodId) {
    paymentMethodAmounts.remove(methodId);
    paymentMethodReferences.remove(methodId);
    if (selectedPaymentMethodId == methodId) {
      selectedPaymentMethodId = null;
    }
    if (!_disposed) notifyListeners();
  }

  /// Clear all payment state to defaults
  void clearPaymentState() {
    paymentMethodAmounts.clear();
    paymentMethodReferences.clear();
    if (!_disposed) {
      try {
        cashAmountController.clear();
      } catch (e) {
        // Controller may have been disposed
      }
      try {
        noteController.clear();
      } catch (e) {
        // Controller may have been disposed
      }
    }
    checks.clear();
    selectedChecks.clear();
    paymentDate = DateTime.now();
    errorMessages = null;
    if (!_disposed) notifyListeners();
  }

  /// Get payment method by ID
  PaymentMethodModel? getPaymentMethodById(int id) {
    try {
      return availablePaymentMethods.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }
}
