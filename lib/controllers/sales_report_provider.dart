import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/response/order/order_list_response.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/date_formatter.dart';

class SalesReportProvider extends ChangeNotifier {
  List<OrderModel> orders = [];
  List<OrderModel> filteredOrders = [];
  bool isLoading = false;
  String errorMessage = '';
  DateTime? startDate = DateTime.now();
  DateTime? endDate = DateTime.now();
  final dateRangeController = TextEditingController();

  // Add a flag to notify when filters change
  bool _filtersChanged = false;
  bool get filtersChanged => _filtersChanged;

  Future<void> fetchOrders() async {
    isLoading = true;
    notifyListeners();
    try {
      final queryParameters = <String, dynamic>{};
      if (startDate != null && endDate != null) {
        queryParameters['start_date'] = dateFormatter.format(startDate!);
        queryParameters['end_date'] = dateFormatter.format(endDate!);
      }
      final response =
          await ApiClient.get('/api/v1/orders', query: queryParameters);
      if (response.statusCode == 200) {
        final salesReportData = response.data['orders'] as List;
        OrderListResponse orderListResponse =
            OrderListResponse.fromJson({'orders': salesReportData});
        filteredOrders = orderListResponse.orders;
        errorMessage = '';
        // Reset filters changed flag after successful fetch
        _filtersChanged = false;
      } else {
        errorMessage = 'fetchSalesDataFailed'.tr();
        filteredOrders = [];
      }
    } catch (e, s) {
      errorMessage = 'fetchSalesDataError'.tr();
      filteredOrders = [];
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setDateRange(DateTimeRange dateRange) {
    startDate = dateRange.start;
    endDate = dateRange.end;
    _filtersChanged = true; // Mark that filters have changed
    notifyListeners();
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
    if (totalSales == 0) {
      return 0;
    }
    return (totalProfit / totalSales) * 100;
  }

  void clearDateRange() {
    startDate = null;
    endDate = null;
    _filtersChanged = true; // Mark that filters have changed
    notifyListeners();
  }

  // Method to reset the filters changed flag
  void resetFiltersChangedFlag() {
    _filtersChanged = false;
    notifyListeners();
  }
}
