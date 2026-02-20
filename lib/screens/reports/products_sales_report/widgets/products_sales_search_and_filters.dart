import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/utils/sizes.dart';

class ProductsSalesSearchAndFilters extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final Set<String> selectedProductIds;
  final VoidCallback onCopySelectedData;
  final VoidCallback onClearSelection;

  const ProductsSalesSearchAndFilters({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    required this.selectedProductIds,
    required this.onCopySelectedData,
    required this.onClearSelection,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildSearchField(context),
            ),
            SizedBox(width: Sizes.width_16),
            if (selectedProductIds.isNotEmpty)
              Expanded(
                child: _buildBulkActions(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: searchController,
      focusNode: searchFocusNode,
      decoration: InputDecoration(
        hintText: 'Search products...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  // Trigger rebuild by calling setState in parent
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
      ),
      onChanged: (value) {
        // Trigger rebuild by calling setState in parent
      },
    );
  }

  Widget _buildBulkActions(BuildContext context) {
    return Row(
      children: [
        Text(
          '${selectedProductIds.length} selected',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        SizedBox(width: Sizes.width_8),
        ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact();
            onCopySelectedData();
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copy'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
          ),
        ),
        SizedBox(width: Sizes.width_8),
        ElevatedButton.icon(
          onPressed: () {
            HapticFeedback.lightImpact();
            onClearSelection();
          },
          icon: const Icon(Icons.clear),
          label: const Text('Clear'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[600],
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
