import 'package:get/get.dart';
import 'package:intl/intl.dart';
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
    setDefaultDateRange();
    fetchSalesReport();
  }

  void setDefaultDateRange() {
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, now.day);
    endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
    dateRangeController.text =
        '${dateFormatter.format(startDate!)} - ${dateFormatter.format(endDate!)}';
  }

  // void fetchSalesReport() async {
  //   isLoading = true;
  //   update();
  //   try {
  //     final authController = Get.find<AuthController>();
  //     QuerySnapshot querySnapshot = await authController.storeRef
  //         .collection('orders')
  //         .orderBy('date', descending: true)
  //         .get();
  //     orders = querySnapshot.docs
  //         .map((doc) => OrderModel.fromDocumentSnapshot(doc))
  //         .toList();
  //     filterOrdersByDateRange();
  //   } catch (e) {
  //     errorMessage = 'حدث خطأ أثناء جلب البيانات.';
  //   } finally {
  //     isLoading = false;
  //   }
  //   update();
  // }

  void fetchSalesReport() async {
    isLoading = true;
    update();
    try {
      final response = await ApiService().getRequest('/api/v1/orders');
      if (response.statusCode == 200) {
        final salesReportData = response.data['orders'] as List;
        OrderListResponse orderListResponse =
            OrderListResponse.fromJson({'orders': salesReportData});
        orders = orderListResponse.orders;
        filterOrdersByDateRange();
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

  void filterOrdersByDateRange() {
    if (startDate != null || endDate != null) {
      filteredOrders = orders.where((order) {
        final orderDate = order.date;

        if (startDate != null && endDate != null) {
          final tmpStartDate = startDate;
          final tmpEndDate = endDate?.add(const Duration(days: 1));
          return orderDate.isAfter(tmpStartDate!) &&
              orderDate.isBefore(tmpEndDate!);
        } else if (startDate != null) {
          final tmpStartDate = startDate;
          return orderDate.isAfter(tmpStartDate!);
        } else if (endDate != null) {
          final tmpEndDate = endDate?.add(const Duration(days: 1));
          return orderDate.isBefore(tmpEndDate!);
        }
        return true;
      }).toList();
    } else {
      filteredOrders = orders;
    }
    update();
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
