import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

/// The mobile layout for the customer list screen.
/// Optimized for smaller screens with a vertical flow layout.
class CustomerMobileLayout extends StatefulWidget {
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

  const CustomerMobileLayout({
    super.key,
    required this.searchController,
    required this.tabController,
    required this.onFilterChanged,
    required this.sortAscending,
    required this.sortColumnIndex,
    required this.onSort,
  });

  @override
  State<CustomerMobileLayout> createState() => _CustomerMobileLayoutState();
}

class _CustomerMobileLayoutState extends State<CustomerMobileLayout> {
  /// Horizontal scroll controller for the Scrollbar
  final ScrollController _horizontalScrollController = ScrollController();

  /// Vertical scroll controller for the vertical ScrollView
  final ScrollController _verticalScrollController = ScrollController();

  /// Controls whether stats cards are visible
  bool _showStatsCards = true;

  /// Tracks the last scroll position to determine direction
  double _lastScrollPosition = 0;

  @override
  void initState() {
    super.initState();
    // Add scroll listener to hide/show stats cards when scrolling
    _verticalScrollController.addListener(_scrollListener);
  }

  /// Listen to scroll events and hide/show stats cards based on scroll direction
  void _scrollListener() {
    // Get current scroll position
    final currentPosition = _verticalScrollController.position.pixels;

    // Determine scroll direction (down = hide cards, up at top = show cards)
    if (currentPosition > _lastScrollPosition && currentPosition > 10) {
      // Scrolling down - hide stats cards
      if (_showStatsCards) {
        setState(() {
          _showStatsCards = false;
        });
      }
    } else if (currentPosition < 10) {
      // At the top - show stats cards
      if (!_showStatsCards) {
        setState(() {
          _showStatsCards = true;
        });
      }
    }

    // Update last position
    _lastScrollPosition = currentPosition;
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        // Enhanced search field with more prominent design
        _buildEnhancedSearchField(context),

        // Information cards with collapse/expand indicator
        Column(
          children: [
            // Arrow indicator that shows whether stats are expanded or collapsed
            GestureDetector(
              onTap: () {
                setState(() {
                  _showStatsCards = !_showStatsCards;
                });
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _showStatsCards
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: theme.colorScheme.primary.withOpacity(0.7),
                      size: Sizes.iconSize_24,
                    ),
                    SizedBox(width: Sizes.width_4),
                    Text(
                      _showStatsCards ? 'إخفاء الإحصائيات' : 'عرض الإحصائيات',
                      style: TextStyle(
                        fontSize: Sizes.textSize_12,
                        color: theme.colorScheme.primary.withOpacity(0.7),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Information cards with animation for smooth transitions
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: _showStatsCards
                  ? _buildStatsCards(context)
                  : const SizedBox(height: 0),
            ),
          ],
        ),

        // Tab bar with improved styling
        Container(
          margin: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            border:
                Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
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
            tabs: const [
              Tab(text: 'الكل'),
              Tab(text: 'مديونية'),
              Tab(text: 'بدون مديونية'),
            ],
          ),
        ),

        // Main content area
        Expanded(
          child: Consumer<ContactProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return _buildEnhancedLoadingState(theme);
              }
              if (provider.filteredContacts.isEmpty) {
                return _buildEnhancedEmptyState(
                    theme.colorScheme, widget.searchController);
              }

              // Always use enhanced list view for mobile
              return _buildEnhancedContactsList(theme,
                  provider.filteredContacts, () => provider.fetchContacts());
            },
          ),
        ),
      ],
    );
  }

  /// Builds an enhanced search field with better visual design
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
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: widget.searchController,
        decoration: InputDecoration(
          hintText: 'ابحث عن زبون...',
          hintStyle:
              TextStyle(color: theme.hintColor, fontWeight: FontWeight.w400),
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            borderSide:
                BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_30),
            borderSide:
                BorderSide(color: theme.colorScheme.primary.withOpacity(0.3)),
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

  /// Builds enhanced stats cards in a more mobile-friendly layout
  Widget _buildStatsCards(BuildContext context) {
    final theme = Theme.of(context);
    final contactProvider =
        Provider.of<ContactProvider>(mainContext, listen: true);

    // Calculate percentages for visualization
    final totalCustomers = contactProvider.customerContacts.length;
    final customersWithDebt =
        contactProvider.customerContacts.where((c) => c.hasDebit).length;
    final debtPercentage =
        totalCustomers > 0 ? (customersWithDebt / totalCustomers) * 100 : 0.0;
    final totalDebt = contactProvider.customerContacts.fold<double>(0,
        (sum, contact) => sum + (contact.hasDebit ? contact.debitAmount : 0));

    return Container(
      margin: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Total customers card
          _buildStatCard(
            context,
            Icons.people_alt_rounded,
            'مجموع زبائن',
            totalCustomers.toString(),
            theme.colorScheme.primary,
            LinearGradient(
              colors: [
                theme.colorScheme.primary.withOpacity(0.2),
                theme.colorScheme.primary.withOpacity(0.05)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            null,
          ),

          Divider(
              height: 1,
              thickness: 0.5,
              color: theme.dividerColor.withOpacity(0.3)),

          // Two cards in a row
          IntrinsicHeight(
            child: Row(
              children: [
                // Customers with debt card
                Expanded(
                  child: _buildStatCard(
                    context,
                    Icons.warning_amber_rounded,
                    'زبائن مع مديونية',
                    customersWithDebt.toString(),
                    Colors.orange,
                    LinearGradient(
                      colors: [
                        Colors.orange.withOpacity(0.2),
                        Colors.orange.withOpacity(0.05)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    debtPercentage,
                  ),
                ),

                VerticalDivider(
                    width: 1,
                    thickness: 0.5,
                    color: theme.dividerColor.withOpacity(0.3)),

                // Total debt card
                Expanded(
                  child: _buildStatCard(
                    context,
                    Icons.account_balance_wallet,
                    'مجموع المديونية',
                    totalDebt.toStringAsFixed(2),
                    Colors.red,
                    LinearGradient(
                      colors: [
                        Colors.red.withOpacity(0.2),
                        Colors.red.withOpacity(0.05)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an enhanced stat card with gradient background and optional percentage indicator
  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
    Gradient gradient,
    double? percentage,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_16),
      decoration: BoxDecoration(
        gradient: gradient,
      ),
      child: Row(
        children: [
          // Icon with background
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            child: Icon(icon, color: color, size: Sizes.iconSize_24),
          ),
          SizedBox(width: Sizes.width_12),
          // Text information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: Sizes.textSize_12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: Sizes.height_4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: Sizes.textSize_18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Optional percentage indicator
          if (percentage != null) ...[
            Column(
              children: [
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_4),
                Container(
                  width: Sizes.width_40,
                  height: Sizes.height_4.toDouble(),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(Sizes.radius_2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(Sizes.radius_2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Builds an enhanced contacts list with swipe actions and better visuals
  Widget _buildEnhancedContactsList(ThemeData theme,
      List<ContactModel> contacts, Future<void> Function() onRefresh) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: _verticalScrollController, // Use the scroll controller here
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final contact = contacts[index];
          final hasDebt = contact.hasDebit;

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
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
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ],
                border: hasDebt
                    ? Border.all(color: Colors.red.withOpacity(0.3), width: 1)
                    : Border.all(
                        color: Colors.green.withOpacity(0.1), width: 1),
              ),
              child: InkWell(
                onTap: () => router.push('/contact/${contact.id}'),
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
                          color: hasDebt ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(Sizes.radius_2),
                        ),
                      ),
                      SizedBox(width: Sizes.width_12),
                      // Customer information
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
                                      ? Icons.trending_down
                                      : Icons.trending_up,
                                  size: Sizes.iconSize_16,
                                  color: hasDebt ? Colors.red : Colors.green,
                                ),
                                SizedBox(width: Sizes.width_4),
                                Text(
                                  hasDebt
                                      ? 'عليهم: ${numberFormatter.format(contact.balance.abs())}'
                                      : contact.hasCredit
                                          ? 'لهم: ${numberFormatter.format(contact.balance.abs())}'
                                          : 'بدون مديونية',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: hasDebt ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Action button
                      Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.visibility,
                            color: theme.primaryColor,
                            size: Sizes.iconSize_20,
                          ),
                          onPressed: () =>
                              router.push('/contact/${contact.id}'),
                          tooltip: 'عرض التفاصيل',
                          constraints: BoxConstraints(
                            minWidth: Sizes.width_36,
                            minHeight: Sizes.height_36,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Enhanced loading state with animation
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
                    color: theme.colorScheme.primary.withOpacity(0.1),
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
            'جاري تحميل زبائن...',
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'الرجاء الإنتظار',
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  /// Enhanced empty state with better visual design
  Widget _buildEnhancedEmptyState(
      ColorScheme colorScheme, TextEditingController searchController) {
    return Center(
      child: AnimationConfiguration.synchronized(
        duration: const Duration(milliseconds: 600),
        child: FadeInAnimation(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SlideAnimation(
                verticalOffset: 50.0,
                child: Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_24),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_off_outlined,
                    color: colorScheme.primary,
                    size: Sizes.iconSize_70,
                  ),
                ),
              ),
              SizedBox(height: Sizes.height_24),
              SlideAnimation(
                verticalOffset: 30.0,
                child: Text(
                  'لم يتم العثور على زبائن',
                  style: TextStyle(
                    fontSize: Sizes.textSize_20,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ),
              SizedBox(height: Sizes.height_16),
              SlideAnimation(
                verticalOffset: 20.0,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: Sizes.paddingAll_32),
                  child: Text(
                    searchController.text.isNotEmpty
                        ? 'جرب البحث بكلمة مختلفة أو أضف زبائن جديدة'
                        : 'أضف زبون جديدة لبدء القائمة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
              SizedBox(height: Sizes.height_32),
              SlideAnimation(
                verticalOffset: 10.0,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final added = await router.push('/contact-form');
                    if (added == true) {
                      // Would need a callback method if we want to refresh here
                    }
                  },
                  icon: Icon(Icons.person_add),
                  label: Text('إضافة زبون جديدة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_20,
                      vertical: Sizes.paddingAll_14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
