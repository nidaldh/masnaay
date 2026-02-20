import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:stocktaking/models/order_model.dart';
import 'package:stocktaking/utils/xlsx_util.dart';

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
        '${DateFormat('yyyy-MM-dd').format(startDate!)} - ${DateFormat('yyyy-MM-dd').format(endDate!)}';
  }

  void fetchSalesReport() async {
    isLoading = true;
    update();
    try {
      final authController = Get.find<AuthController>();
      QuerySnapshot querySnapshot = await authController.storeRef
          .collection('orders')
          .orderBy('date', descending: true)
          .get();
      orders = querySnapshot.docs
          .map((doc) => OrderModel.fromDocumentSnapshot(doc))
          .toList();
      filterOrdersByDateRange();
    } catch (e) {
      errorMessage = 'حدث خطأ أثناء جلب البيانات.';
    } finally {
      isLoading = false;
    }
    update();
  }

  void setDateRange(DateTimeRange dateRange) {
    startDate = dateRange.start;
    endDate = dateRange.end;
    dateRangeController.text =
        '${DateFormat('yyyy-MM-dd').format(startDate!)} - ${DateFormat('yyyy-MM-dd').format(endDate!)}';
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
      for (var product in order.products) {
        totalPrice += (product.price * product.quantity);
      }
    }
    return totalPrice;
  }

  num get totalCost {
    num totalCost = 0;
    for (var order in filteredOrders) {
      for (var product in order.products) {
        totalCost += (product.costPrice * product.quantity);
      }
    }
    return totalCost;
  }

  num get profitPercentage {
    if (totalProfit == 0) {
      return 0;
    }
    return (totalProfit / totalSales) * 100;
  }

  Future<void> exportSalesOrdersToExcel() async {
    // XlsxUtil().exportSalesOrdersToExcel(filteredOrders);
    // XlsxUtil().exportSalesOrdersTransactionToExcel(filteredOrders);
    XlsxUtil().exportSalesOrdersProductsToExcel(filteredOrders);
  }
}
