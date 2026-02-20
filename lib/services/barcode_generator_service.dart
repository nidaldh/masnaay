import 'dart:math';
import 'package:mahaly/models/product/product_model.dart';

class BarcodeGeneratorService {
  /// Generate EAN-13 barcode (13 digits with check digit)
  /// EAN-13 format: 12 digits + 1 check digit
  static String generateEAN13() {
    final random = Random();
    // Generate 12 random digits (first digit should be 0-9, but typically 0-2 for EAN-13)
    final firstDigit = random.nextInt(3); // 0, 1, or 2
    final digits = <int>[firstDigit];
    
    // Generate remaining 11 digits
    for (int i = 0; i < 11; i++) {
      digits.add(random.nextInt(10));
    }
    
    // Calculate check digit using modulo 10 algorithm
    final checkDigit = _calculateEAN13CheckDigit(digits);
    digits.add(checkDigit);
    
    return digits.join();
  }

  /// Calculate EAN-13 check digit
  /// Algorithm: 
  /// 1. Sum digits at odd positions (1-indexed) multiplied by 1
  /// 2. Sum digits at even positions (1-indexed) multiplied by 3
  /// 3. Sum both results
  /// 4. Check digit = (10 - (sum % 10)) % 10
  static int _calculateEAN13CheckDigit(List<int> digits) {
    if (digits.length != 12) {
      throw ArgumentError('EAN-13 requires 12 digits for check digit calculation');
    }
    
    int sum = 0;
    for (int i = 0; i < 12; i++) {
      // Positions are 1-indexed: odd positions (1,3,5...) use multiplier 1
      // even positions (2,4,6...) use multiplier 3
      final multiplier = (i % 2 == 0) ? 1 : 3;
      sum += digits[i] * multiplier;
    }
    
    final remainder = sum % 10;
    return (10 - remainder) % 10;
  }

  /// Generate unique barcode by checking against existing products
  /// Returns a unique EAN-13 barcode
  /// [excludeProductId] - Product ID to exclude from duplicate checking (when editing)
  static Future<String> generateUniqueBarcode({
    required List<ProductModel> allProducts,
    dynamic excludeProductId,
    int maxRetries = 10,
  }) async {
    Set<String> existingBarcodes = _getAllBarcodes(allProducts, excludeProductId);
    
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      final barcode = generateEAN13();
      
      if (!existingBarcodes.contains(barcode)) {
        return barcode;
      }
    }
    
    // If all attempts failed, try with timestamp-based approach
    return _generateTimestampBasedBarcode(existingBarcodes);
  }

  /// Get all existing barcodes from products
  static Set<String> _getAllBarcodes(
    List<ProductModel> products,
    dynamic excludeProductId,
  ) {
    final barcodes = <String>{};
    
    for (final product in products) {
      // Skip the product being edited
      if (excludeProductId != null && product.id == excludeProductId) {
        continue;
      }
      
      if (product.barcodes != null && product.barcodes!.isNotEmpty) {
        barcodes.addAll(product.barcodes!);
      }
    }
    
    return barcodes;
  }

  /// Generate barcode based on timestamp to ensure uniqueness
  static String _generateTimestampBasedBarcode(Set<String> existingBarcodes) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random();
    
    // Use last 8 digits of timestamp + random 4 digits
    final timestampStr = timestamp.toString();
    final last8Digits = timestampStr.length > 8 
        ? timestampStr.substring(timestampStr.length - 8)
        : timestampStr.padLeft(8, '0');
    
    // Generate 4 random digits
    final random4Digits = List.generate(4, (_) => random.nextInt(10)).join();
    
    // Combine to get 12 digits (first digit should be 0-2 for EAN-13)
    final firstDigit = random.nextInt(3);
    final digits12 = '$firstDigit${last8Digits.substring(1)}$random4Digits';
    
    // Ensure we have exactly 12 digits
    final digits = digits12.padRight(12, '0').substring(0, 12).split('').map(int.parse).toList();
    
    // Calculate check digit
    final checkDigit = _calculateEAN13CheckDigit(digits);
    
    return '${digits.join()}$checkDigit';
  }

  /// Check if a barcode already exists in the product list
  static bool isBarcodeDuplicate(
    String barcode,
    List<ProductModel> allProducts,
    dynamic excludeProductId,
  ) {
    final existingBarcodes = _getAllBarcodes(allProducts, excludeProductId);
    return existingBarcodes.contains(barcode);
  }

  /// Validate EAN-13 barcode format
  static bool isValidEAN13(String barcode) {
    // Must be exactly 13 digits
    if (barcode.length != 13) {
      return false;
    }
    
    // Must contain only digits
    if (!RegExp(r'^\d{13}$').hasMatch(barcode)) {
      return false;
    }
    
    // First digit should typically be 0-2 for EAN-13
    final firstDigit = int.parse(barcode[0]);
    if (firstDigit > 2) {
      return false;
    }
    
    // Validate check digit
    final digits = barcode.substring(0, 12).split('').map(int.parse).toList();
    final expectedCheckDigit = _calculateEAN13CheckDigit(digits);
    final actualCheckDigit = int.parse(barcode[12]);
    
    return expectedCheckDigit == actualCheckDigit;
  }
}

