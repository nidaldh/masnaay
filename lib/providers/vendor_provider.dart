import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/utils/api_serice.dart';

class VendorProvider with ChangeNotifier {
  List<VendorModel> _vendors = [];
  List<VendorModel> filteredVendors = [];
  bool _isLoading = false;

  List<VendorModel> get vendors => _vendors;

  bool get isLoading => _isLoading;

  List<PurchaseModel> purchases = [];

  VendorModel? vendor;

  Future<void> fetchVendors() async {
    _changeLoading();

    try {
      final response = await ApiService().getRequest('/api/v1/vendor');
      if (response.statusCode == 200) {
        _vendors = (response.data['vendors'] as List)
            .map((json) => VendorModel.fromJson(json))
            .toList();
        filteredVendors = _vendors;
      } else {
        // Handle error
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
      // Handle error
    } finally {
      _changeLoading(value: false);
    }
  }

  Future<void> fetchVendorById(dynamic vendorId) async {
    try {
      final response =
          await ApiService().getRequest('/api/v1/vendor/$vendorId');
      if (response.statusCode == 200) {
        vendor = VendorModel.fromJson(response.data['vendor']);
      }
    } catch (e, s) {
      debugPrint(e.toString());
      debugPrint(s.toString());
    } finally {
      _changeLoading(value: false);
    }
  }

  Future<void> addVendor(VendorModel vendor) async {
    _changeLoading();

    try {
      await ApiService().postRequest('/api/v1/vendor', vendor.toJson());
      fetchVendors();
    } catch (e) {
      // Handle error
    } finally {
      _changeLoading(value: false);
    }
  }

  Future<void> updateVendor(VendorModel vendor) async {
    _changeLoading();
    try {
      await ApiService()
          .putRequest('/api/v1/vendor/${vendor.id}', vendor.toJson());
      fetchVendors();
    } catch (e) {
      // Handle error
    } finally {
      _changeLoading(value: false);
    }
  }

  void filterVendors(String query) {
    filteredVendors = vendors.where((vendor) {
      final nameLower = vendor.name.toLowerCase();
      final searchLower = query.toLowerCase();
      return nameLower.contains(searchLower);
    }).toList();
    notifyListeners();
  }

  Future<void> fetchPurchases(dynamic vendorId) async {
    try {
      final response =
          await ApiService().getRequest('/api/v1/vendor/$vendorId/purchase');
      if (response.statusCode == 200) {
        purchases = (response.data['purchases'] as List)
            .map((json) => PurchaseModel.fromJson(json))
            .toList();
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
    } finally {
      _changeLoading(value: false);
    }
  }

  void clearVendor() {
    vendor = null;
  }

  void clearPurchases() {
    purchases = [];
  }

  void _changeLoading({bool? value}) {
    _isLoading = value ?? !_isLoading;
    notifyListeners();
  }
}
