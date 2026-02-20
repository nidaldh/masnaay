import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/services/transformation_api_service.dart';

class ProductTransformationProvider with ChangeNotifier {
  final TransformationApiService _apiService = TransformationApiService();

  List<ProductTransformation> _transformations = [];
  bool _isLoading = false;
  String? _error;

  List<ProductTransformation> get transformations => _transformations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch all transformations
  Future<void> fetchTransformations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transformations = await _apiService.fetchTransformations();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create a new transformation
  Future<bool> createTransformation({
    required DateTime transformationDate,
    required String costAllocationMethod,
    String? notes,
    required List<Map<String, dynamic>> inputs,
    required List<Map<String, dynamic>> outputs,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newTransformation = await _apiService.createTransformation(
        transformationDate: transformationDate,
        costAllocationMethod: costAllocationMethod,
        notes: notes,
        inputs: inputs,
        outputs: outputs,
      );

      if (newTransformation != null) {
        // Optionally add to the list immediately or refetch
        // _transformations.insert(0, newTransformation); // Add to beginning
        await fetchTransformations(); // Refetch to ensure consistency
        _isLoading = false;
        notifyListeners();
        return true; // Indicate success
      } else {
        _error = 'Failed to create transformation (API returned null)';
        _isLoading = false;
        notifyListeners();
        return false; // Indicate failure
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false; // Indicate failure
    }
  }

  // Placeholder for fetching details - can be added later if needed for detail screen state
  // Future<void> fetchTransformationDetails(int id) async { ... }
}
