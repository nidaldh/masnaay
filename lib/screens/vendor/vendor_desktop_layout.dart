import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/contact/detail/contact_balance_badge.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// The desktop layout for the vendor list screen.
/// Optimized for larger screens with a side-by-side design.
class VendorDesktopLayout extends StatelessWidget {
  /// The search controller to manage search input
  final TextEditingController searchController;

  /// The tab controller to manage tab selections
  final TabController tabController;

  /// Callback when filter changes (search or tab selection)
  final VoidCallback onFilterChanged;

  /// Whether to sort in ascending order
  final bool sortAscending;

  /// The column index being sorted
  final int sortColumnIndex;

  /// Callback when sorting is requested
  final void Function<T>(
      int columnIndex, bool ascending, List<ContactModel> vendors) onSort;

  /// ScrollController for the data table scrollbar
  final ScrollController _scrollController = ScrollController();

  VendorDesktopLayout({
    super.key,
    required this.searchController,
    required this.tabController,
    required this.onFilterChanged,
    required this.sortAscending,
    required this.sortColumnIndex,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top section with dashboard-style layout
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, Sizes.offset_2),
                ),
              ],
            ),
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Row(
              children: [
                // Search field (expanded to take available width)
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'search_vendor'.tr(),
                      prefixIcon: Icon(Icons.search, color: theme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Sizes.radius_10),
                      ),
                      filled: true,
                      fillColor: colorScheme.surface,
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear,
                                  color: colorScheme.onSurface),
                              onPressed: () {
                                searchController.clear();
                                onFilterChanged();
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) => onFilterChanged(),
                  ),
                ),

                // Stats cards (with horizontal layout on desktop)
                SizedBox(width: Sizes.width_20),

                Expanded(
                  flex: 4,
                  child: Consumer<ContactProvider>(
                    builder: (context, provider, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatCard(
                            context,
                            'vendor_count'.tr(),
                            '${provider.vendorContacts.length}',
                            Icons.group,
                            theme.primaryColor,
                          ),
                          _buildStatCard(
                            context,
                            'has_debt'.tr(),
                            '${provider.vendorContacts.where((vendor) => vendor.hasDebit).length}',
                            Icons.account_balance_wallet,
                            Colors.red,
                          ),
                          _buildStatCard(
                            context,
                            'has_credit'.tr(),
                            '${provider.vendorContacts.where((vendor) => !vendor.hasDebit && vendor.balance != 0).length}',
                            Icons.payments_outlined,
                            Colors.green,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Tab bar for filter selection
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_30),
              border:
                  Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
            ),
            child: TabBar(
              controller: tabController,
              labelColor: theme.colorScheme.onPrimary,
              unselectedLabelColor: theme.colorScheme.onSurface,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(Sizes.radius_30),
                color: theme.colorScheme.primary,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: [
                Tab(text: 'all'.tr()),
                Tab(text: 'has_debt'.tr()),
                Tab(text: 'has_credit'.tr()),
              ],
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Main data table (expanded to fill remaining space)
          Expanded(
            child: Consumer<ContactProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingVendors) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.filteredVendorContacts.isEmpty) {
                  return _buildEmptyState(
                      colorScheme, searchController, context);
                }
                return _buildVendorsTable(
                    theme, provider.filteredVendorContacts);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a detailed data table with enhanced styling for desktop view
  Widget _buildVendorsTable(ThemeData theme, List<ContactModel> vendors) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          trackVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: DataTable(
              headingRowColor: WidgetStateProperty.resolveWith(
                (states) => theme.colorScheme.surfaceContainerHighest,
              ),
              dataRowMinHeight: 60,
              dataRowMaxHeight: 60,
              sortColumnIndex: sortColumnIndex,
              sortAscending: sortAscending,
              columnSpacing: Sizes.paddingAll_30,
              horizontalMargin: Sizes.paddingAll_20,
              columns: [
                DataColumn(
                  label: Text(
                    'vendor_name'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                  onSort: (index, ascending) =>
                      onSort<String>(index, ascending, vendors),
                ),
                DataColumn(
                  label: Text(
                    'debt'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                  numeric: true,
                  onSort: (index, ascending) =>
                      onSort<num>(index, ascending, vendors),
                ),
                DataColumn(
                  label: Text(
                    'actions'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
              rows: vendors.map((vendor) {
                final rowColor = vendor.hasDebit
                    ? WidgetStateProperty.resolveWith(
                        (states) => Colors.red.withAlpha(5),
                      )
                    : null;

                return DataRow(
                  color: rowColor,
                  cells: [
                    DataCell(
                      Text(
                        vendor.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(ContactBalanceBadge(contact: vendor)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.info_outline_rounded,
                              color: theme.primaryColor,
                              size: Sizes.iconSize_20,
                            ),
                            tooltip: 'view_vendor_details'.tr(),
                            onPressed: () => router.pushNamed(
                              'vendor-info',
                              pathParameters: {
                                'vendorId': vendor.id.toString()
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a stat card with consistent styling
  Widget _buildStatCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    final theme = Theme.of(context);

    return Container(
      width: 150,
      padding: EdgeInsets.symmetric(
        vertical: Sizes.paddingAll_12,
        horizontal: Sizes.paddingAll_16,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: Sizes.height_8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the empty state message
  Widget _buildEmptyState(ColorScheme colorScheme,
      TextEditingController searchController, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_off,
              size: Sizes.iconSize_80, color: Colors.grey.shade400),
          SizedBox(height: Sizes.height_20),
          Text(
            searchController.text.isNotEmpty
                ? 'no_matching_vendors'.tr()
                : 'no_registered_vendors'.tr(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (searchController.text.isNotEmpty) ...[
            SizedBox(height: Sizes.height_20),
            ElevatedButton.icon(
              onPressed: () {
                searchController.clear();
                onFilterChanged();
              },
              icon: Icon(Icons.clear),
              label: Text(
                'clear_search'.tr(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimary,
                    ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_20,
                  vertical: Sizes.paddingAll_12,
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
