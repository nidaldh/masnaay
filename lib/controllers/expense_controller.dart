import 'package:dio/dio.dart';
import 'package:flutter/src/material/date.dart';
import 'package:get/get.dart';
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_serice.dart';

class ExpenseController extends GetxController {
  List<ExpenseModel> expenses = [];
  List<String> categories = [];
  final ApiService _apiService = ApiService();
  double totalAmount = 0.0;
  double unpaidAmount = 0.0;

  @override
  void onInit() {
    super.onInit();
    fetchExpenses();
    fetchCategories();
  }

  Future<void> fetchExpenses(
      {DateTimeRange? dateRange, String? category, bool? isPaid}) async {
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
      final response = await _apiService.getRequest(
        '/api/expenses',
        query: query,
      );
      if (response.statusCode == 200) {
        final data = response.data['expenses'] as List;
        expenses = data.map((e) => ExpenseModel.fromJson(e)).toList();
        calculateAmounts();
      } else {
        throw Exception('Failed to load expenses');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    } finally {
      update();
    }
  }

  Future<void> fetchCategories() async {
    try {
      final response = await _apiService.getRequest('/api/expenses/categories');
      if (response.statusCode == 200) {
        categories = List<String>.from(response.data['categories']);
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    } finally {
      update();
    }
  }

  void calculateAmounts() {
    totalAmount = expenses.fold(0.0, (sum, expense) => sum + expense.total);
    unpaidAmount = expenses.fold(0.0, (sum, expense) {
      double paidAmount = expense.transactions
          .fold(0.0, (sum, transaction) => sum + transaction.amount);
      return sum + (expense.total - paidAmount);
    });
  }

  Future<void> addExpense(
    String name,
    String category,
    String date,
    num total,
    num paidAmount,
  ) async {
    try {
      final response = await _apiService.postRequest('/api/expenses', {
        'name': name,
        'category': category,
        'date': date,
        'total': total,
        'paid_amount': paidAmount,
      });
      if (response.statusCode == 201) {
        fetchExpenses();
      } else {
        throw Exception('Failed to add expense');
      }
    } catch (e) {
      if (e is DioException) {
        throw FailedResponseModel.fromJson(e.response!.data);
      }
    }
  }
}
