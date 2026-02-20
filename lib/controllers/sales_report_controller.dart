import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/order/order_list_response.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';

class SalesReportController extends GetxController {
  List<OrderModel> orders = [];
  List<OrderModel> filteredOrders = [];
  bool isLoading = false;
  String errorMessage = '';
  DateTime? startDate;
  DateTime? endDate;
  final dateRangeController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
  }

  void setDefaultDateRange() {
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, now.day);
    endDate = DateTime(now.year, now.month, now.day + 1);
    dateRangeController.text =
        '${dateFormatter.format(startDate!)} - ${dateFormatter.format(endDate!)}';
  }

  void fetchOrders() async {
    isLoading = true;
    update();
    try {
      final queryParameters = <String, dynamic>{};
      if (startDate != null && endDate != null) {
        queryParameters['start_date'] = dateFormatter.format(startDate!);
        queryParameters['end_date'] = dateFormatter.format(endDate!);
      }
      final response = await ApiService()
          .getRequest('/api/v1/orders', query: queryParameters);
      if (response.statusCode == 200) {
        final salesReportData = response.data['orders'] as List;
        OrderListResponse orderListResponse =
            OrderListResponse.fromJson({'orders': salesReportData});
        filteredOrders = orderListResponse.orders;
      } else {
        errorMessage =
            'Failed to fetch sales report: ${response.data['message']}';
      }
    } catch (e, s) {
      ApiService().logError(e, s);
    } finally {
      isLoading = false;
    }
    update();
  }

  void setDateRange(DateTimeRange dateRange) {
    startDate = dateRange.start;
    endDate = dateRange.end;
    dateRangeController.text =
        '${dateFormatter.format(startDate!)} - ${dateFormatter.format(endDate!)}';
  }

  num get totalProfit {
    return totalSales - totalCost;
  }

  num get totalSales {
    num totalPrice = 0;
    for (var order in filteredOrders) {
      totalPrice += order.totalPrice;
    }
    return totalPrice;
  }

  num get totalCost {
    num totalCost = 0;
    for (var order in filteredOrders) {
      totalCost += order.totalCost;
    }
    return totalCost;
  }

  num get profitPercentage {
    if (totalProfit == 0) {
      return 0;
    }
    return (totalProfit / totalSales) * 100;
  }
}
