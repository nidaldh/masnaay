import 'package:flutter/material.dart';
import 'package:mahaly/models/dashboard_model.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:easy_localization/easy_localization.dart';

class DashboardProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isError = false;
  String _errorMessage = '';
  DashboardModel? _dashboardData;

  bool get isLoading => _isLoading;
  bool get isError => _isError;
  String get errorMessage => _errorMessage;
  DashboardModel? get dashboardData => _dashboardData;

  Future<void> loadDashboard() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiClient.get('/api/v1/dashboard');

      if (response.statusCode == 200) {
        _dashboardData = DashboardModel.fromJson(response.data);
        _setLoading(false);
      } else {
        throw Exception(
            'Failed to load dashboard data: ${response.statusCode}');
      }
    } catch (e, s) {
      _setError('dashboard.loadFailed'.tr());
      debugPrint('Dashboard Error: $e\n$s');
    }
  }

  Future<void> refresh() async {
    await loadDashboard();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _isError = true;
    _errorMessage = message;
    _isLoading = false;
    notifyListeners();
  }

  void _clearError() {
    _isError = false;
    _errorMessage = '';
    notifyListeners();
  }
}
