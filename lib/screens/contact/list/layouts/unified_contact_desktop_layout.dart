import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/contact/detail/contact_balance_badge.dart';
import 'package:mahaly/screens/contact/list/widgets/contact_type_selector.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// The desktop layout for the unified contact list screen.
/// Optimized for larger screens with a side-by-side design.
class UnifiedContactDesktopLayout extends StatelessWidget {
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
      int columnIndex, bool ascending, List<ContactModel> contacts) onSort;

  /// The currently selected contact type
  final ContactType selectedContactType;

  /// Callback when contact type changes
  final Function(ContactType) onContactTypeChanged;

  /// Whether customers feature is enabled in the store
  final bool customersEnabled;

  /// Whether vendors feature is enabled in the store
  final bool vendorsEnabled;

  /// ScrollController for the data table scrollbar
  final ScrollController _scrollController = ScrollController();

  UnifiedContactDesktopLayout({
    super.key,
    required this.searchController,
    required this.tabController,
    required this.onFilterChanged,
    required this.sortAscending,
    required this.sortColumnIndex,
    required this.onSort,
    required this.selectedContactType,
    required this.onContactTypeChanged,
    required this.customersEnabled,
    required this.vendorsEnabled,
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
          // Contact type selector
          ContactTypeSelector(
            selectedType: selectedContactType,
            onTypeChanged: onContactTypeChanged,
            customersEnabled: customersEnabled,
            vendorsEnabled: vendorsEnabled,
          ),

          SizedBox(height: Sizes.height_16),

          // Top section with dashboard-style layout
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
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
                      hintText: _getSearchHint(),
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
                        children: _buildStatsCards(context, provider),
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
                  Border.all(color: theme.colorScheme.primary.withAlpha(20)),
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
                Tab(text: 'hasDebt'.tr()),
                Tab(text: 'hasCredit'.tr()),
              ],
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Main data table (expanded to fill remaining space)
          Expanded(
            child: Consumer<ContactProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final contacts = _getFilteredContacts(provider);
                if (contacts.isEmpty) {
                  return _buildEmptyState(
                      colorScheme, searchController, context);
                }
                return _buildContactsTable(theme, contacts);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getSearchHint() {
    return selectedContactType == ContactType.customer
        ? 'searchContactHint'.tr()
        : 'searchVendor'.tr();
  }

  List<ContactModel> _getFilteredContacts(ContactProvider provider) {
    return selectedContactType == ContactType.customer
        ? provider.filteredContacts
        : provider.filteredVendorContacts;
  }

  List<Widget> _buildStatsCards(
      BuildContext context, ContactProvider provider) {
    final contacts = selectedContactType == ContactType.customer
        ? provider.customerContacts
        : provider.vendorContacts;

    final totalCount = contacts.length;
    final withDebt = contacts.where((contact) => contact.hasDebit).length;
    final withCredit = contacts
        .where((contact) => !contact.hasDebit && contact.balance != 0)
        .length;

    return [
      _buildStatCard(
        context,
        selectedContactType == ContactType.customer
            ? 'customers'.tr()
            : 'vendorCount'.tr(),
        '$totalCount',
        Icons.group,
        Theme.of(context).primaryColor,
      ),
      _buildStatCard(
        context,
        'hasDebt'.tr(),
        '$withDebt',
        Icons.account_balance_wallet,
        Colors.red,
      ),
      _buildStatCard(
        context,
        'hasCredit'.tr(),
        '$withCredit',
        Icons.payments_outlined,
        Colors.green,
      ),
    ];
  }

  /// Builds a detailed data table with enhanced styling for desktop view
  Widget _buildContactsTable(ThemeData theme, List<ContactModel> contacts) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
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
                    selectedContactType == ContactType.customer
                        ? 'contactName'.tr()
                        : 'vendorName'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                  onSort: (index, ascending) =>
                      onSort<String>(index, ascending, contacts),
                ),
                DataColumn(
                  label: Text(
                    'phoneNumber'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                  onSort: (index, ascending) =>
                      onSort<String>(index, ascending, contacts),
                ),
                DataColumn(
                  label: Text(
                    'debt'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                  numeric: true,
                  onSort: (index, ascending) =>
                      onSort<num>(index, ascending, contacts),
                ),
                DataColumn(
                  label: Text(
                    'actions'.tr(),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
              rows: contacts.map((contact) {
                final rowColor = contact.hasDebit
                    ? WidgetStateProperty.resolveWith(
                        (states) => Colors.red.withAlpha(5),
                      )
                    : null;

                return DataRow(
                  color: rowColor,
                  cells: [
                    DataCell(
                      Text(
                        contact.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        contact.phone.isNotEmpty ? contact.phone : '-',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: contact.phone.isNotEmpty
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface.withAlpha(50),
                        ),
                      ),
                    ),
                    DataCell(ContactBalanceBadge(contact: contact)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.info_outline_rounded,
                              color: theme.primaryColor,
                              size: 20,
                            ),
                            tooltip: selectedContactType == ContactType.customer
                                ? 'details'.tr()
                                : 'viewVendorDetails'.tr(),
                            onPressed: () => navigateTo(
                              selectedContactType == ContactType.customer
                                  ? '/contact/${contact.id}'
                                  : '/vendors/${contact.id}',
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
        color: color.withAlpha(10),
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
    final isCustomer = selectedContactType == ContactType.customer;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_off, size: 80, color: Colors.grey.shade400),
          SizedBox(height: Sizes.height_20),
          Text(
            searchController.text.isNotEmpty
                ? (isCustomer
                    ? 'noMatchingVendors'.tr()
                    : 'noMatchingVendors'.tr())
                : (isCustomer
                    ? 'contactsEmpty'.tr()
                    : 'noRegisteredVendors'.tr()),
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
                'clearSearch'.tr(),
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
