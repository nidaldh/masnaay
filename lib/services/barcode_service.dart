enum BarcodeType {
  code128,
  ean13,
  ean8,
  code39,
}

class BarcodeService {
  /// Auto-detect barcode format based on barcode string
  static BarcodeType detectBarcodeType(String barcode) {
    // Remove any whitespace
    final cleaned = barcode.trim();

    // EAN-13: exactly 13 digits
    if (RegExp(r'^\d{13}$').hasMatch(cleaned)) {
      return BarcodeType.ean13;
    }

    // EAN-8: exactly 8 digits
    if (RegExp(r'^\d{8}$').hasMatch(cleaned)) {
      return BarcodeType.ean8;
    }

    // Code 39: alphanumeric, starts and ends with *
    if (cleaned.startsWith('*') && cleaned.endsWith('*')) {
      return BarcodeType.code39;
    }

    // Default to Code 128 (supports alphanumeric and variable length)
    return BarcodeType.code128;
  }

  /// Get barcode type string for ESC/POS
  static String getBarcodeTypeString(BarcodeType type) {
    switch (type) {
      case BarcodeType.ean13:
        return 'EAN13';
      case BarcodeType.ean8:
        return 'EAN8';
      case BarcodeType.code39:
        return 'CODE39';
      case BarcodeType.code128:
        return 'CODE128';
    }
  }
}
