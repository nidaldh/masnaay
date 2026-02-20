import 'package:flutter/material.dart';
import 'package:mahaly/models/purchase_order_model.dart';
import 'package:mahaly/models/response/purchase_order_list_response.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/date_formatter.dart';

class PurchaseReportProvider extends ChangeNotifier {
  List<PurchasesListItemModel> purchases = [];
  List<PurchasesListItemModel> filteredPurchases = [];
  bool isLoading = false;
  String errorMessage = '';
  DateTime? startDate;
  DateTime? endDate;
  final dateRangeController = TextEditingController();
  int _currentPage = 0;
  int _rowsPerPage = 20;

  int get currentPage => _currentPage;
  int get rowsPerPage => _rowsPerPage;
  int get totalPages => (filteredPurchases.length / _rowsPerPage).ceil();

  List<PurchasesListItemModel> get paginatedPurchases {
    final startIndex = _currentPage * _rowsPerPage;
    final endIndex = (startIndex + _rowsPerPage > filteredPurchases.length)
        ? filteredPurchases.length
        : startIndex + _rowsPerPage;
    return filteredPurchases.sublist(startIndex, endIndex);
  }

  PurchaseReportProvider() {
    setDefaultDateRange();
  }

  void setDefaultDateRange() {
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);
    dateRangeController.text =
        '${dateFormatter.format(startDate!)} - ${dateFormatter.format(endDate!)}';
  }

  Future<void> fetchPurchases() async {
    isLoading = true;
    notifyListeners();
    try {
      final queryParameters = <String, dynamic>{};
      if (startDate != null && endDate != null) {
        queryParameters['start_date'] = dateFormatter.format(startDate!);
        queryParameters['end_date'] = dateFormatter.format(endDate!);
      }
      final response =
          await ApiClient.get('/api/v1/purchases', query: queryParameters);
      if (response.statusCode == 200) {
        final purchaseReportData = response.data['purchases'] as List;
        PurchaseOrderListResponse purchaseListResponse =
            PurchaseOrderListResponse.fromJson(
                {'purchases': purchaseReportData});
        filteredPurchases = purchaseListResponse.purchases;
        errorMessage = '';
      } else {
        errorMessage =
            'Failed to fetch purchase report: ${response.data['message']}';
        filteredPurchases = [];
      }
    } catch (e, s) {
      errorMessage = 'Error fetching purchases: $e';
      filteredPurchases = [];
      ApiClient.logError(e, s);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setDateRange(DateTimeRange dateRange) {
    startDate = dateRange.start;
    endDate = dateRange.end;
    dateRangeController.text =
        '${dateFormatter.format(startDate!)} - ${dateFormatter.format(endDate!)}';
    notifyListeners();
  }

  num get totalPurchases {
    num total = 0;
    for (var purchase in filteredPurchases) {
      total += purchase.total;
    }
    return total;
  }

  void nextPage() {
    if (_currentPage < totalPages - 1) {
      _currentPage++;
      notifyListeners();
    }
  }

  void prevPage() {
    if (_currentPage > 0) {
      _currentPage--;
      notifyListeners();
    }
  }

  void setPage(int page) {
    if (page >= 0 && page < totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }

  void setRowsPerPage(int rows) {
    _rowsPerPage = rows;
    _currentPage = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    dateRangeController.dispose();
    super.dispose();
  }

  void clearDateRange() {
    startDate = null;
    endDate = null;
    dateRangeController.clear();
    notifyListeners();
  }
}
