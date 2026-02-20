import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';

/// Component for product search functionality
/// This widget's functionality has been moved to ProductListSection.
class ProductSearchSection extends StatelessWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final SalesProvider provider;

  const ProductSearchSection({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    // Functionality moved to ProductListSection.
    // This widget can be removed or kept empty.
    return SizedBox.shrink();
  }
}

// Content cleared as functionality moved to ProductListSection
