import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class PurchaseReportSearchAndFilters extends StatelessWidget {
  final String searchQuery;
  final Function(String) onSearchChanged;
  final VoidCallback onClearSearch;

  const PurchaseReportSearchAndFilters({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'searchPurchases'.tr(),
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: onClearSearch,
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_12,
                    vertical: Sizes.paddingAll_8,
                  ),
                ),
              ),
            ),
            SizedBox(width: Sizes.width_12),
            IconButton(
              icon: Icon(Icons.filter_list),
              onPressed: () {
                // TODO: Implement filter dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('filtersComingSoon'.tr())),
                );
              },
              tooltip: 'filters'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
