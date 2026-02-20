import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/utils/api_serice.dart';

class VendorProvider with ChangeNotifier {
  List<VendorModel> _vendors = [];
  List<VendorModel> filteredVendors = [];
  bool _isLoading = false;

  List<VendorModel> get vendors => _vendors;

  bool get isLoading => _isLoading;

  Future<void> fetchVendors() async {
    _isLoading = true;
    notifyListeners();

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
      print(e);
      print(s);
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<VendorModel?> fetchVendorById(dynamic vendorId) async {
    _isLoading = true;
    // notifyListeners();

    try {
      final response =
          await ApiService().getRequest('/api/v1/vendor/$vendorId');
      if (response.statusCode == 200) {
        final vendor = VendorModel.fromJson(response.data['vendor']);
        return vendor;
      } else {
        // Handle error
      }
    } catch (e, s) {
      print(e);
      print(s);
      // Handle error
    } finally {
      _isLoading = false;
    }
    return null;
  }

  Future<void> addVendor(VendorModel vendor) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService().postRequest('/api/v1/vendor', vendor.toJson());
      fetchVendors();
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateVendor(VendorModel vendor) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService()
          .putRequest('/api/v1/vendor/${vendor.id}', vendor.toJson());
      fetchVendors();
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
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
}
