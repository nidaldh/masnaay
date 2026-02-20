import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/snack_bar.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  List<String> _categories = [];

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
    BuildContext? context, // Added context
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
      final response = await ApiClient.get('/api/v1/expenses', query: query);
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
        if (context != null)
          errorSnackBar(context, e.response?.data['message'] ?? e.message);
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
    BuildContext? context, // Added context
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

      paymentDetails['cash'] = paidAmount;
      data['paymentDetails'] = paymentDetails;
      data['payment_direction'] = PaymentDirection.pay.code;

      await ApiClient.post('/api/v1/expenses', data);
      await fetchExpenses();
    } catch (e,s) {
      if (e is DioException) {
        if (context != null)
          errorSnackBar(context, e.response?.data['message'] ?? e.message);
      }
    }
  }
}
