class TransformationOutput {
  final String productId;
  final String productName;
  final double quantity;
  final double costPrice;

  TransformationOutput({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.costPrice,
  });

  factory TransformationOutput.fromJson(Map<String, dynamic> json) {
    return TransformationOutput(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      quantity: parseDouble(json['quantity']), // Use helper for robust parsing
      costPrice:
          parseDouble(json['cost_price']), // Use helper for robust parsing
    );
  }

  // Helper function to handle potential String or num types from JSON
  static double parseDouble(dynamic value) {
    if (value is double) {
      return value;
    } else if (value is int) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value) ?? 0.0;
    } else {
      return 0.0; // Default value or throw error
    }
  }

  // Optional: Add toJson if needed for sending data (e.g., in POST request)
  // Map<String, dynamic> toJson() => {
  //   'product_id': productId,
  //   'quantity': quantity,
  // };
}
