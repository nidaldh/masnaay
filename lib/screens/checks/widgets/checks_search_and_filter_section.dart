import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/screens/checks/widgets/checks_filter_chips.dart';
import 'package:mahaly/screens/checks/widgets/checks_search_field.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/enums.dart';

class ChecksSearchAndFilterSection extends StatelessWidget {
  final TextEditingController searchController;
  final String searchQuery;
  final CheckStatus? selectedStatus;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onSearchClear;
  final void Function(dynamic) onStatusChanged;

  const ChecksSearchAndFilterSection({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedStatus,
    required this.onSearchChanged,
    this.onSearchClear,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filters = [
      {'status': null, 'label': 'all'.tr()},
      {'status': CheckStatus.pending, 'label': 'filterPending'.tr()},
      {'status': CheckStatus.cleared, 'label': 'filterCleared'.tr()},
      {'status': CheckStatus.bounced, 'label': 'filterBounced'.tr()},
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: ChecksSearchField(
              controller: searchController,
              hintText: 'searchHintText'.tr(),
              onChanged: onSearchChanged,
              onClear: onSearchClear,
            ),
          ),
          SizedBox(height: Sizes.height_10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: ChecksFilterChips(
              filters: filters,
              selectedStatus: selectedStatus,
              onSelected: onStatusChanged,
            ),
          ),
        ],
      ),
    );
  }
}
