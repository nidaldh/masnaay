import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/snack_bar.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  List<String> _categories = [];
  final ApiService _apiService = ApiService();

  List<ExpenseModel> get expenses => _expenses;

  List<String> get categories => _categories;
  num totalAmount = 0.0;
  num unpaidAmount = 0.0;
  bool isLoading = false;

  ExpenseProvider() {
    fetchExpenses();
    fetchCategories();
  }

  _changeLoadingState() {
    isLoading = !isLoading;
    notifyListeners();
  }

  Future<void> fetchExpenses({
    DateTimeRange? dateRange,
    String? category,
    bool? isPaid,
  }) async {
    _changeLoadingState();
    try {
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
      final response =
          await _apiService.getRequest('/api/v1/expenses', query: query);
      if (response.statusCode == 200) {
        final data = response.data['expenses'] as List;
        _expenses = data.map((e) => ExpenseModel.fromJson(e)).toList();
        totalAmount = response.data['total'];
        unpaidAmount = response.data['unpaid'];
        notifyListeners();
      } else {
        throw Exception('Failed to load expenses');
      }
    } catch (e, s) {
      if (e is DioException) {
        errorSnackBar(e.response?.data['message'] ?? e.message);
      } else {
        debugPrint(e.toString());
        debugPrint(s.toString());
      }
      // Handle error
    }
    _changeLoadingState();
  }

  Future<void> fetchCategories() async {
    try {
      final response =
          await _apiService.getRequest('/api/v1/expenses/categories');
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
        // 'paid_amount': paidAmount,
      };

      Map<String, dynamic> paymentDetails = {};

      // if (selectedPaymentMethods.contains(PaymentEnum.cash)) {
      paymentDetails['cash'] = paidAmount;
      // }

      // if (selectedPaymentMethods.contains(PaymentEnum.checks)) {
      //   paymentDetails['checks'] = checks.map((e) => e.toJson()).toList();
      // }

      data['paymentDetails'] = paymentDetails;

      final response = await _apiService.postRequest('/api/v1/expenses', data);
      if (response.statusCode == 201) {
        await fetchExpenses();
      } else {
        throw Exception('Failed to add expense');
      }
    } catch (e) {
      if (e is DioException) {
        // Handle error
        errorSnackBar(e.response?.data['message'] ?? e.message);
      }
    }
  }
}
