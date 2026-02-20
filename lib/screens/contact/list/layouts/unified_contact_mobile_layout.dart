import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/contact/list/widgets/contact_type_selector.dart';
import 'package:mahaly/widgets/contact/detail/contact_balance_badge.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// The mobile layout for the unified contact list screen.
/// Optimized for smaller screens with a vertical flow layout.
class UnifiedContactMobileLayout extends StatefulWidget {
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

  const UnifiedContactMobileLayout({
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
  State<UnifiedContactMobileLayout> createState() =>
      _UnifiedContactMobileLayoutState();
}

class _UnifiedContactMobileLayoutState
    extends State<UnifiedContactMobileLayout> {
  /// Vertical scroll controller for the vertical ScrollView

  @override
  void initState() {
    super.initState();
  }

  /// Listen to scroll events and hide/show stats cards based on scroll direction

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          // Contact type selector
          ContactTypeSelector(
            selectedType: widget.selectedContactType,
            onTypeChanged: widget.onContactTypeChanged,
            customersEnabled: widget.customersEnabled,
            vendorsEnabled: widget.vendorsEnabled,
          ),

          SizedBox(height: Sizes.height_16),

          // Enhanced search field with better visual design
          _buildEnhancedSearchField(context),

          // Tab bar with improved styling
          Container(
            margin: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_30),
              border:
                  Border.all(color: theme.colorScheme.primary.withAlpha(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: widget.tabController,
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

          // Main content area
          Consumer<ContactProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return _buildEnhancedLoadingState(theme);
              }

              final contacts = _getFilteredContacts(provider);
              if (contacts.isEmpty) {
                return _buildEnhancedEmptyState(
                    theme.colorScheme, widget.searchController);
              }

              // Always use enhanced list view for mobile
              return _buildEnhancedContactsList(
                theme,
                contacts,
                () => provider.fetchContacts(),
              );
            },
          ),
        ],
      ),
    );
  }

  List<ContactModel> _getFilteredContacts(ContactProvider provider) {
    return widget.selectedContactType == ContactType.customer
        ? provider.filteredContacts
        : provider.filteredVendorContacts;
  }

  /// Builds the enhanced search field with better visual design
  Widget _buildEnhancedSearchField(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_12),
      margin: EdgeInsets.fromLTRB(Sizes.paddingAll_16, Sizes.paddingAll_16,
          Sizes.paddingAll_16, Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: widget.searchController,
        decoration: InputDecoration(
          hintText: _getSearchHint(),
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: theme.hintColor,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            borderSide:
                BorderSide(color: theme.colorScheme.primary.withAlpha(30)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            borderSide:
                BorderSide(color: theme.colorScheme.primary.withAlpha(30)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            borderSide:
                BorderSide(color: theme.colorScheme.primary, width: 1.5),
          ),
          filled: true,
          fillColor: theme.colorScheme.surface,
          contentPadding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12,
            horizontal: Sizes.paddingAll_16,
          ),
          suffixIcon: widget.searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: theme.colorScheme.onSurface),
                  onPressed: () {
                    widget.searchController.clear();
                    widget.onFilterChanged();
                  },
                )
              : null,
        ),
        onChanged: (value) {
          widget.onFilterChanged();
        },
      ),
    );
  }

  String _getSearchHint() {
    return widget.selectedContactType == ContactType.customer
        ? 'searchContactHint'.tr()
        : 'searchVendor'.tr();
  }

  /// Builds an enhanced contacts list with swipe actions and better visuals
  Widget _buildEnhancedContactsList(ThemeData theme,
      List<ContactModel> contacts, Future<void> Function() onRefresh) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final hasDebt = contact.hasDebit;
        final hasBalance = contact.balance != 0;

        return AnimationConfiguration.staggeredList(
          position: index,
          child: Container(
            margin: EdgeInsets.symmetric(
              vertical: Sizes.paddingAll_4,
              horizontal: Sizes.paddingAll_8,
            ),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
              border: hasDebt
                  ? Border.all(color: Colors.red.withAlpha(30), width: 1)
                  : hasBalance
                      ? Border.all(color: Colors.green.withAlpha(30), width: 1)
                      : Border.all(
                          color: theme.dividerColor.withAlpha(20), width: 1),
            ),
            child: InkWell(
              onTap: () => navigateTo(
                widget.selectedContactType == ContactType.customer
                    ? '/contact/${contact.id}'
                    : '/vendors/${contact.id}',
              ),
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                child: Row(
                  children: [
                    // Status indicator
                    Container(
                      width: Sizes.width_4,
                      height: Sizes.height_50,
                      decoration: BoxDecoration(
                        color: hasDebt
                            ? Colors.red
                            : hasBalance
                                ? Colors.green
                                : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(Sizes.radius_2),
                      ),
                    ),
                    SizedBox(width: Sizes.width_12),
                    // Contact information
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: Sizes.height_4),
                          Row(
                            children: [
                              Icon(
                                hasDebt
                                    ? Icons.trending_up
                                    : hasBalance
                                        ? Icons.trending_down
                                        : Icons.horizontal_rule,
                                size: Sizes.iconSize_16,
                                color: hasDebt
                                    ? Colors.red
                                    : hasBalance
                                        ? Colors.green
                                        : Colors.grey,
                              ),
                              ContactBalanceBadge(contact: contact),
                            ],
                          ),
                          if (contact.phone.isNotEmpty) ...[
                            SizedBox(height: Sizes.height_4),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone,
                                  size: Sizes.iconSize_14,
                                  color: Colors.grey.shade600,
                                ),
                                SizedBox(width: Sizes.width_4),
                                Text(
                                  contact.phone,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Action buttons
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withAlpha(10),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.visibility,
                              color: theme.primaryColor,
                              size: Sizes.iconSize_20,
                            ),
                            onPressed: () => navigateTo(
                              widget.selectedContactType == ContactType.customer
                                  ? '/contact/${contact.id}'
                                  : '/vendors/${contact.id}',
                            ),
                            tooltip: 'details'.tr(),
                            constraints: BoxConstraints(
                              minWidth: Sizes.width_36,
                              minHeight: Sizes.height_36,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds enhanced loading state with animation
  Widget _buildEnhancedLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pulsating loading indicator
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.8, end: 1.2),
            duration: const Duration(milliseconds: 1000),
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(10),
                    shape: BoxShape.circle,
                  ),
                  child: CircularProgressIndicator(
                    color: theme.colorScheme.primary,
                    strokeWidth: 3,
                  ),
                ),
              );
            },
            onEnd: () {
              setState(() {}); // Restart the animation
            },
          ),
          SizedBox(height: Sizes.height_24),
          Text(
            widget.selectedContactType == ContactType.customer
                ? 'loadingData'.tr()
                : 'loadingVendors'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface.withAlpha(70),
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'pleaseWait'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(50),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the enhanced empty state with better visual design and animations
  Widget _buildEnhancedEmptyState(
      ColorScheme colorScheme, TextEditingController searchController) {
    final isCustomer = widget.selectedContactType == ContactType.customer;

    return Center(
      child: AnimationConfiguration.synchronized(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              isCustomer ? 'noDataToDisplay'.tr() : 'noVendorsFound'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface.withAlpha(8),
                  ),
            ),
            SizedBox(height: Sizes.height_16),
            Container(
              padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_32),
              child: Text(
                searchController.text.isNotEmpty
                    ? (isCustomer
                        ? 'tryDifferentSearchOrAddVendors'.tr()
                        : 'tryDifferentSearchOrAddVendors'.tr())
                    : (isCustomer
                        ? 'addNewVendorToStart'.tr()
                        : 'addNewVendorToStart'.tr()),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withAlpha(50),
                    ),
              ),
            ),
            if (searchController.text.isNotEmpty) ...[
              SizedBox(height: Sizes.height_16),
              SlideAnimation(
                verticalOffset: 5.0,
                child: TextButton.icon(
                  onPressed: () {
                    searchController.clear();
                    widget.onFilterChanged();
                  },
                  icon: Icon(Icons.clear),
                  label: Text('clearSearch'.tr()),
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
