import 'package:flutter/material.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/services/payment_method_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/services/connectivity_service.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/database_helper.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:easy_localization/easy_localization.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  List<String> _categories = [];

  // Payment methods cache
  List<PaymentMethodModel> _availablePaymentMethods = [];
  bool _paymentMethodsLoaded = false;

  // Offline services
  final ConnectivityService _connectivityService = ConnectivityService();
  final OfflineService _offlineService = OfflineService();
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Current filter state
  DateTimeRange? _currentDateRange;
  String? _currentCategory;
  bool? _currentIsPaid;

  List<ExpenseModel> get expenses => _expenses;
  List<String> get categories => _categories;

  // Getters for current filter state
  DateTimeRange? get currentDateRange => _currentDateRange;
  String? get currentCategory => _currentCategory;
  bool? get currentIsPaid => _currentIsPaid;

  num totalAmount = 0.0;
  num unpaidAmount = 0.0;
  bool isLoading = false;

  // Offline status
  bool get isOffline => !_connectivityService.isConnected;

  ExpenseProvider() {
    _initializeProvider();
  }

  Future<void> _initializeProvider() async {
    await fetchExpenses();
    await fetchCategories();
    await _loadPaymentMethods();
  }

  /// Load payment methods from API (cached)
  Future<void> _loadPaymentMethods() async {
    if (_paymentMethodsLoaded) return;

    try {
      final result = await PaymentMethodService.getAvailablePaymentMethods();
      if (result.data != null) {
        _availablePaymentMethods = result.data!;
        _paymentMethodsLoaded = true;
      }
    } catch (e) {
      Logger.error('Error loading payment methods in ExpenseProvider', 'expense', e, null);
      // Continue with legacy structure if loading fails
    }
  }

  void _changeLoadingState() {
    isLoading = !isLoading;
    notifyListeners();
  }

  Future<void> fetchExpenses({
    BuildContext? context,
    DateTimeRange? dateRange,
    String? category,
    bool? isPaid,
  }) async {
    _changeLoadingState();

    // Store current filter state
    _currentDateRange = dateRange;
    _currentCategory = category;
    _currentIsPaid = isPaid;

    try {
      // Check if offline features are enabled and determine operation mode
      final isConnected = _connectivityService.isConnected;
      final shouldUseOffline =
          OfflineFeatureHelper.shouldUseOffline('expenses') && !isConnected;

      if (shouldUseOffline) {
        // Offline mode: Load from local database
        await _loadExpensesFromLocal(dateRange: dateRange, category: category);
        if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
          Logger.offline('Expenses loaded from offline database');
        }
      } else {
        // Online mode: Fetch from API
        await _fetchExpensesFromAPI(
          context: context,
          dateRange: dateRange,
          category: category,
          isPaid: isPaid,
        );

        // Cache to database if offline features are enabled
        if (OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
          await _cacheExpensesLocally();
        }
      }
    } catch (e) {
      // Fallback to offline if API fails and offline is supported
      if (OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
        try {
          await _loadExpensesFromLocal(
              dateRange: dateRange, category: category);
          if (context != null && context.mounted) {
            errorSnackBar(
                context, 'Working offline - some data may be outdated');
          }
          if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
            Logger.warning(
                'API failed, falling back to offline data', 'expense');
          }
        } catch (dbError) {
          OfflineFeatureHelper.logOfflineOperation(
              'expenses', 'fallback_failed', dbError.toString());
          if (context != null && context.mounted) {
            errorSnackBar(context, 'Failed to load expenses: ${e.toString()}');
          }
        }
      } else {
        // If offline not supported, show network error
        if (context != null && context.mounted) {
          errorSnackBar(context,
              'Unable to load expenses. Please check your internet connection.');
        }
        OfflineFeatureHelper.debugLog(
            'expenses', 'API failed and offline not supported: $e');
      }
    }
    _changeLoadingState();
  }

  /// Fetch expenses from API
  Future<void> _fetchExpensesFromAPI({
    BuildContext? context,
    DateTimeRange? dateRange,
    String? category,
    bool? isPaid,
  }) async {
    Map<String, dynamic>? query = {};
    if (dateRange != null) {
      query = {
        'start_date': dateRange.start.toIso8601String(),
        'end_date': dateRange.end.toIso8601String(),
      };
    }
    if (category != null) {
      query = {...query, 'category': category};
    }
    if (isPaid != null) {
      query = {...query, 'paid': isPaid.toString()};
    }

    final response = await ApiClient.get('/api/v1/expenses', query: query);
    if (response.statusCode == 200) {
      final data = response.data['expenses'] as List;
      _expenses = data.map((e) => ExpenseModel.fromJson(e)).toList();
      totalAmount = response.data['total'];
      unpaidAmount = response.data['unpaid'];
      notifyListeners();
    } else {
      throw Exception('Failed to load expenses from API');
    }
  }

  Future<void> _loadExpensesFromLocal({
    DateTimeRange? dateRange,
    String? category,
  }) async {
    List<Map<String, dynamic>> expenseData;

    if (dateRange != null) {
      expenseData = await _databaseHelper.getExpensesByDateRange(
        dateRange.start.toIso8601String().split('T')[0],
        dateRange.end.toIso8601String().split('T')[0],
      );
    } else if (category != null) {
      expenseData = await _databaseHelper.getExpensesByCategory(category);
    } else {
      expenseData = await _databaseHelper.getAllExpenses();
    }

    _expenses = expenseData.map((e) => ExpenseModel.fromSqliteMap(e)).toList();

    // Calculate totals from local data
    totalAmount = _expenses.fold(0, (sum, expense) => sum + expense.total);
    unpaidAmount = _expenses.fold(
        0,
        (sum, expense) =>
            sum +
            (expense.unpaidAmount ?? (expense.total - expense.paidAmount)));

    notifyListeners();
  }

  Future<void> _cacheExpensesLocally() async {
    // Cache current expenses to local database
    for (final expense in _expenses) {
      await _databaseHelper.insertOrUpdateExpense(expense.toSqliteMap());
    }
  }

  Future<void> fetchCategories() async {
    // if (isOffline) {
    //   // Load categories from local database if offline
    //   return;
    // }
    try {
      final response = await ApiClient.get('/api/v1/expenses/categories');
      if (response.statusCode == 200) {
        _categories = List<String>.from(response.data['categories']);
        notifyListeners();
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      // Handle error
    }
  }

  Future<void> addExpense(
    BuildContext? context,
    String name,
    String category,
    String date,
    num total,
    num paidAmount,
  ) async {
    try {
      // Create expense data
      Map<String, dynamic> data = {
        'name': name,
        'category': category,
        'date': date,
        'total': total,
      };

      Map<String, dynamic> paymentDetails = {};
      // Get Cash method and use new structure
      final cashMethod = PaymentMethodService.getCashMethod(_availablePaymentMethods);
      if (cashMethod != null && paidAmount > 0) {
        paymentDetails['payments'] = [
          {
            'payment_method_id': cashMethod.id,
            'amount': paidAmount,
          }
        ];
      } else {
        // Fallback to legacy structure
        paymentDetails['cash'] = paidAmount;
      }
      data['paymentDetails'] = paymentDetails;
      data['payment_direction'] = PaymentDirection.pay.code;
      data['paid_amount'] = paidAmount;

      // Determine operation mode based on feature flags and connectivity
      final isConnected = _connectivityService.isConnected;
      final shouldUseOffline =
          OfflineFeatureHelper.shouldUseOffline('expenses') && !isConnected;

      if (shouldUseOffline) {
        // Offline mode: Save expense offline only
        await _addExpenseOffline(data, context);
        OfflineFeatureHelper.logOfflineOperation(
            'expenses', 'created_offline', 'Expense queued for sync');
      } else {
        // Online mode: Try API first
        try {
          await _addExpenseOnline(data);
          OfflineFeatureHelper.logOfflineOperation(
              'expenses', 'created_online', 'Expense created via API');
        } catch (e) {
          // API failed - check if offline fallback is supported
          if (OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
            await _addExpenseOffline(data, context);
            OfflineFeatureHelper.logOfflineOperation(
                'expenses', 'fallback_offline', 'API failed, saved offline');
          } else {
            // No offline support, show error
            if (context != null && context.mounted) {
              errorSnackBar(
                  context,
                  OfflineFeatureHelper.getOfflineDisabledMessage('add expense',
                      module: 'expenses'));
            }
            rethrow;
          }
        }
      }

      // Refresh expenses list
      await fetchExpenses(context: context);
    } catch (e) {
      if (context != null && context.mounted) {
        errorSnackBar(context, 'Failed to add expense: ${e.toString()}');
      }
    }
  }

  Future<void> _addExpenseOnline(Map<String, dynamic> data) async {
    final response = await ApiClient.post('/api/v1/expenses', data);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add expense online');
    }
  }

  Future<void> _addExpenseOffline(
      Map<String, dynamic> data, BuildContext? context) async {
    // Check if offline expenses are supportedy
    if (!OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
      throw Exception(OfflineFeatureHelper.getOfflineDisabledMessage(
          'add expense',
          module: 'expenses'));
    }

    // Create offline expense model
    final offlineExpense = ExpenseModel.createOffline(
      name: data['name'],
      category: data['category'],
      date: data['date'],
      total: data['total'],
      paidAmount: data['paid_amount'] ?? 0,
    );

    // Save to local database
    await _databaseHelper.insertOrUpdateExpense(offlineExpense.toSqliteMap());

    // Add to sync queue with complete data including paymentDetails and payment_direction
    await _offlineService.addToQueue(
      OperationType.create,
      'expense',
      data, // Use the complete data with paymentDetails and payment_direction
      priority: 1,
    );

    if (context != null && context.mounted) {
      final isConnected = _connectivityService.isConnected;
      final message = !isConnected
          ? 'Expense saved offline - will sync when online'
          : 'Expense saved offline (online save failed)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> editExpense(
    BuildContext? context,
    dynamic expenseId,
    String name,
    String category,
    String date,
    num total,
    num paidAmount,
  ) async {
    try {
      Map<String, dynamic> data = {
        'name': name,
        'category': category,
        'date': date,
        'total': total,
      };
      Map<String, dynamic> paymentDetails = {};
      // Get Cash method and use new structure
      final cashMethod = PaymentMethodService.getCashMethod(_availablePaymentMethods);
      if (cashMethod != null && paidAmount > 0) {
        paymentDetails['payments'] = [
          {
            'payment_method_id': cashMethod.id,
            'amount': paidAmount,
          }
        ];
      } else {
        // Fallback to legacy structure
        paymentDetails['cash'] = paidAmount;
      }
      data['paymentDetails'] = paymentDetails;
      data['payment_direction'] = PaymentDirection.pay.code;
      data['paid_amount'] = paidAmount;

      final isConnected = _connectivityService.isConnected;
      final shouldUseOffline =
          OfflineFeatureHelper.shouldUseOffline('expenses') && !isConnected;

      if (shouldUseOffline) {
        // Offline mode: Save expense update offline only
        await _editExpenseOffline(expenseId, data, context);
        OfflineFeatureHelper.logOfflineOperation(
            'expenses', 'updated_offline', 'Expense update queued for sync');
      } else {
        // Online mode: Try API first
        try {
          await _editExpenseOnline(expenseId, data);
          OfflineFeatureHelper.logOfflineOperation(
              'expenses', 'updated_online', 'Expense updated via API');
        } catch (e) {
          // API failed - check if offline fallback is supported
          if (OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
            await _editExpenseOffline(expenseId, data, context);
            OfflineFeatureHelper.logOfflineOperation('expenses',
                'fallback_offline', 'API failed, update saved offline');
          } else {
            if (context != null && context.mounted) {
              errorSnackBar(
                  context,
                  OfflineFeatureHelper.getOfflineDisabledMessage('edit expense',
                      module: 'expenses'));
            }
            rethrow;
          }
        }
      }

      // Refresh expenses list
      await fetchExpenses(context: context);
      if (context != null && context.mounted) {
        successSnackBar(context, 'expenseUpdatedSuccessfully'.tr());
      }
    } catch (e) {
      if (context != null && context.mounted) {
        errorSnackBar(context, 'failedToUpdateExpense'.tr());
      }
    }
  }

  Future<void> _editExpenseOnline(
      dynamic expenseId, Map<String, dynamic> data) async {
    final response = await ApiClient.put('/api/v1/expenses/$expenseId', data);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to update expense online');
    }
  }

  Future<void> _editExpenseOffline(dynamic expenseId, Map<String, dynamic> data,
      BuildContext? context) async {
    if (!OfflineFeatureHelper.isModuleOfflineSupported('expenses')) {
      throw Exception(OfflineFeatureHelper.getOfflineDisabledMessage(
          'edit expense',
          module: 'expenses'));
    }

    // Update offline expense model
    final offlineExpense = ExpenseModel.createOffline(
      name: data['name'],
      category: data['category'],
      date: data['date'],
      total: data['total'],
      paidAmount: data['paid_amount'] ?? 0,
    );
    // Save to local database
    await _databaseHelper.insertOrUpdateExpense(offlineExpense.toSqliteMap());
    // Add to sync queue with complete data
    await _offlineService.addToQueue(
      OperationType.update,
      'expense',
      {...data, 'id': expenseId},
      priority: 1,
    );
    if (context != null && context.mounted) {
      final isConnected = _connectivityService.isConnected;
      final message = !isConnected
          ? 'Expense update saved offline - will sync when online'
          : 'Expense update saved offline (online update failed)';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}
