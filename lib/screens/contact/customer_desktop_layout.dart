import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/contact/customer_list_shared_widgets.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/transactions_table_widget.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

/// The desktop layout for the customer list screen.
/// Optimized for larger screens with a side-by-side design.
class CustomerDesktopLayout extends StatelessWidget {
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

  /// Caches the merged orders and purchases for customers
  static final Map<String, List<dynamic>> _mergedTransactionsCache = {};

  /// ScrollController for the data table scrollbar
  final ScrollController _scrollController = ScrollController();

  CustomerDesktopLayout({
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
    final size = MediaQuery.of(context).size;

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
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with title and filters
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'لوحة معلومات الزبائن',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    _buildCustomTabSelector(context, theme),
                  ],
                ),

                SizedBox(height: Sizes.height_20),

                // Stats cards in a row
                _buildStatsRow(context, theme),

                SizedBox(height: Sizes.height_20),

                // Enhanced search bar
                _buildEnhancedSearch(context, theme),
              ],
            ),
          ),

          SizedBox(height: Sizes.height_16),

          // Main content area - data table with improved styling
          Expanded(
            child: Consumer<ContactProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return CustomerListSharedWidgets.buildLoadingState();
                }
                if (provider.filteredContacts.isEmpty) {
                  return _buildEnhancedEmptyState(context, colorScheme);
                }

                return _buildEnhancedDataTable(
                    context, theme, provider.filteredContacts);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Fetches and merges orders with purchases for a specific customer
  Future<List<dynamic>> fetchAndMergeTransactions(
      BuildContext context, String contactId) async {
    // Check cache first
    if (_mergedTransactionsCache.containsKey(contactId)) {
      return _mergedTransactionsCache[contactId]!;
    }

    // Get the contact provider to access orders
    final contactProvider =
        Provider.of<ContactProvider>(context, listen: false);

    // Ensure orders are loaded
    if (contactProvider.orders.isEmpty) {
      await contactProvider.getContactOrders(contactId);
    }

    // Get orders from contact provider
    final orders = List<OrderModel>.from(contactProvider.orders);

    // Fetch purchases for this contact USING THE NEW METHOD THAT DOESN'T NOTIFY LISTENERS
    final purchases =
        await contactProvider.fetchPurchasesWithoutNotifying(contactId);

    // Create a combined list of transactions (both orders and purchases)
    final allTransactions = <dynamic>[...orders];

    // Add purchases to the transactions list
    if (purchases.isNotEmpty) {
      allTransactions.addAll(purchases);
    }

    // Sort all transactions by date (newest first)
    allTransactions.sort((a, b) {
      DateTime dateA;
      DateTime dateB;

      if (a is OrderModel) {
        dateA = a.date;
      } else if (a is PurchaseModel) {
        dateA = DateTime.parse(a.date);
      } else {
        return 0;
      }

      if (b is OrderModel) {
        dateB = b.date;
      } else if (b is PurchaseModel) {
        dateB = DateTime.parse(b.date);
      } else {
        return 0;
      }

      return dateB.compareTo(dateA); // Descending order (newest first)
    });

    // Cache the result
    _mergedTransactionsCache[contactId] = allTransactions;

    return allTransactions;
  }

  /// Builds the transactions table with enhanced styling for a specific customer
  Widget buildCustomerTransactionsTable(
      BuildContext context, String contactId) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return FutureBuilder<List<dynamic>>(
      future: fetchAndMergeTransactions(context, contactId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'حدث خطأ أثناء جلب البيانات',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return _buildEmptyTransactionsState(context);
        }

        return TransactionsTableWidget(
          transactions: transactions,
        );
      },
    );
  }

  /// Builds an empty state for transactions
  Widget _buildEmptyTransactionsState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_24),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long,
                size: Sizes.iconSize_60,
                color: colorScheme.primary.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_20),
            Text(
              'لا توجد معاملات لهذا الزبون',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_10),
            Text(
              'أضف معاملة جديدة لبدء التعاملات مع هذا الزبون',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a modern styled tab selector
  Widget _buildCustomTabSelector(BuildContext context, ThemeData theme) {
    return Container(
      height: 46,
      width: 300, // Setting explicit width to avoid layout issues
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(Sizes.radius_25),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(Sizes.radius_25),
          color: theme.colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.2),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: TextStyle(fontWeight: FontWeight.bold),
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        tabs: const [
          Tab(text: 'الكل'),
          Tab(text: 'مديونية'),
          Tab(text: 'بدون مديونية'),
        ],
      ),
    );
  }

  /// Builds beautiful stats cards in a row with animations
  Widget _buildStatsRow(BuildContext context, ThemeData theme) {
    final contactProvider =
        Provider.of<ContactProvider>(mainContext, listen: true);
    final totalContacts = contactProvider.customerContacts.length;
    final contactsWithDebt =
        contactProvider.customerContacts.where((c) => c.hasDebit).length;
    final totalDebt = contactProvider.customerContacts.fold<double>(0,
        (sum, contact) => sum + (contact.hasDebit ? contact.debitAmount : 0));

    // Calculate some meaningful percentages
    final debtPercentage = totalContacts > 0
        ? (contactsWithDebt / totalContacts * 100).toStringAsFixed(0)
        : '0';

    return Row(
      children: [
        _buildStatCard(
          context,
          title: 'مجموع الزبائن',
          value: totalContacts.toString(),
          icon: Icons.people,
          color: theme.colorScheme.primary,
          subtitle: 'الزبائن المسجلين',
        ),
        SizedBox(width: Sizes.width_16),
        _buildStatCard(
          context,
          title: 'زبائن مع مديونية',
          value: contactsWithDebt.toString(),
          subtitle: '$debtPercentage% من مجموع الزبائن',
          icon: Icons.warning_amber_rounded,
          color: Colors.orange,
        ),
        SizedBox(width: Sizes.width_16),
        _buildStatCard(
          context,
          title: 'مجموع المديونية',
          value: numberFormatter.format(totalDebt),
          subtitle: 'إجمالي المبالغ المستحقة',
          icon: Icons.account_balance_wallet,
          color: Colors.red,
        ),
      ],
    );
  }

  /// Builds an individual stat card with improved styling
  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(Sizes.radius_12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              child: Icon(icon, color: color, size: Sizes.iconSize_28),
            ),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Add this to fix column sizing
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis, // Handle text overflow
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds an enhanced search bar with filters
  Widget _buildEnhancedSearch(BuildContext context, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_8),
      child: Row(
        children: [
          Icon(
            Icons.search,
            color: theme.colorScheme.primary,
            size: Sizes.iconSize_24,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن زبون بالاسم...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              style: theme.textTheme.bodyLarge,
              onChanged: (value) {
                onFilterChanged();
              },
            ),
          ),
          if (searchController.text.isNotEmpty)
            IconButton(
              icon:
                  Icon(Icons.clear, color: theme.colorScheme.onSurfaceVariant),
              onPressed: () {
                searchController.clear();
                onFilterChanged();
              },
              tooltip: 'مسح البحث',
              splashRadius: 20,
            ),
          VerticalDivider(color: theme.colorScheme.outline.withOpacity(0.2)),
          _buildSortButton(context, theme),
        ],
      ),
    );
  }

  /// Builds a sort dropdown button
  Widget _buildSortButton(BuildContext context, ThemeData theme) {
    return PopupMenuButton<String>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sort,
            color: theme.colorScheme.primary,
            size: Sizes.iconSize_20,
          ),
          SizedBox(width: 4),
          Text(
            'ترتيب',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      offset: Offset(0, 40),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'name_asc',
          child: Row(
            children: [
              Icon(Icons.arrow_upward, size: 18),
              SizedBox(width: 8),
              Text('الاسم (أ-ي)'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'name_desc',
          child: Row(
            children: [
              Icon(Icons.arrow_downward, size: 18),
              SizedBox(width: 8),
              Text('الاسم (ي-أ)'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'balance_asc',
          child: Row(
            children: [
              Icon(Icons.arrow_upward, size: 18),
              SizedBox(width: 8),
              Text('المديونية (تصاعدي)'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'balance_desc',
          child: Row(
            children: [
              Icon(Icons.arrow_downward, size: 18),
              SizedBox(width: 8),
              Text('المديونية (تنازلي)'),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        final ContactProvider provider =
            Provider.of<ContactProvider>(context, listen: false);
        final contacts = provider.filteredContacts;

        switch (value) {
          case 'name_asc':
            onSort<String>(0, true, contacts);
            break;
          case 'name_desc':
            onSort<String>(0, false, contacts);
            break;
          case 'balance_asc':
            onSort<num>(1, true, contacts);
            break;
          case 'balance_desc':
            onSort<num>(1, false, contacts);
            break;
        }
      },
    );
  }

  /// Enhanced data table with better styling
  Widget _buildEnhancedDataTable(
      BuildContext context, ThemeData theme, List<ContactModel> contacts) {
    final contactProvider = Provider.of<ContactProvider>(mainContext);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Table header with title and count
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'قائمة الزبائن',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${contacts.length}',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Spacer(),
                TextButton.icon(
                  onPressed: () => contactProvider.fetchContacts(),
                  icon: Icon(Icons.refresh),
                  label: Text('تحديث'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          // Updated data table with enhanced styling
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => contactProvider.fetchContacts(),
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                trackVisibility: true,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width -
                          50, // Ensure minimum width
                    ),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        theme.colorScheme.surfaceContainerHighest
                            .withOpacity(0.2),
                      ),
                      dataRowColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return theme.colorScheme.primary.withOpacity(0.08);
                        }
                        return null;
                      }),
                      sortColumnIndex: sortColumnIndex,
                      sortAscending: sortAscending,
                      columnSpacing: Sizes.paddingAll_30,
                      horizontalMargin: Sizes.paddingAll_20,
                      dataRowHeight: Sizes.height_70,
                      headingRowHeight: Sizes.height_56,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                      columns: [
                        DataColumn(
                          label: Text(
                            'اسم جهة الاتصال',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Sizes.textSize_15,
                            ),
                          ),
                          onSort: (index, ascending) =>
                              onSort<String>(index, ascending, contacts),
                        ),
                        DataColumn(
                          label: Text(
                            'المديونية',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Sizes.textSize_15,
                            ),
                          ),
                          numeric: true,
                          onSort: (index, ascending) =>
                              onSort<num>(index, ascending, contacts),
                        ),
                        DataColumn(
                          label: Text(
                            'الإجراءات',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Sizes.textSize_15,
                            ),
                          ),
                        ),
                      ],
                      rows: _buildEnhancedDataRows(theme, contacts),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Enhanced data rows with better styling and interactions
  List<DataRow> _buildEnhancedDataRows(
      ThemeData theme, List<ContactModel> contacts) {
    return contacts.map((contact) {
      final hasDebt = contact.hasDebit;

      return DataRow(
        color: hasDebt
            ? WidgetStateProperty.resolveWith(
                (states) => Colors.red.withAlpha(10),
              )
            : null,
        cells: [
          DataCell(
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: hasDebt
                      ? Colors.red.withOpacity(0.1)
                      : theme.colorScheme.primary.withOpacity(0.1),
                  child: Text(
                    contact.name[0],
                    style: TextStyle(
                      color: hasDebt ? Colors.red : theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        contact.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (contact.phone.isNotEmpty)
                        Text(
                          contact.phone,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          DataCell(
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: hasDebt
                    ? Colors.red.withOpacity(0.1)
                    : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                numberFormatter.format(contact.balance.abs()),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: hasDebt ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.visibility,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: () => router.push('/contact/${contact.id}'),
                  tooltip: 'عرض التفاصيل',
                  splashRadius: 24,
                ),
              ],
            ),
          ),
        ],
      );
    }).toList();
  }

  /// Enhanced empty state
  Widget _buildEnhancedEmptyState(
      BuildContext context, ColorScheme colorScheme) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_28),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_off_outlined,
              color: colorScheme.primary,
              size: Sizes.iconSize_80,
            ),
          ),
          SizedBox(height: Sizes.size_20),
          Text(
            'لا يوجد زبائن',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            searchController.text.isNotEmpty
                ? 'لم نتمكن من العثور على زبائن مطابقين لبحثك. حاول تغيير معايير البحث أو إضافة زبون جديد.'
                : 'لم يتم إضافة أي زبائن بعد. أضف الزبون الأول لبدء إدارة العملاء.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          SizedBox(height: Sizes.height_30),
          ElevatedButton.icon(
            onPressed: () async {
              final added = await router.push('/contact-form');
              if (added == true) {
                Provider.of<ContactProvider>(context, listen: false)
                    .fetchContacts();
              }
            },
            icon: Icon(Icons.person_add),
            label: Text('إضافة زبون جديد'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_24,
                vertical: Sizes.paddingAll_16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
