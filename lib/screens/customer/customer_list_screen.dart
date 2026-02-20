import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_provider.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen>
    with SingleTickerProviderStateMixin {
  final CustomerProvider customerProvider =
      Provider.of<CustomerProvider>(mainContext);
  final TextEditingController searchController = TextEditingController();

  late TabController _tabController;
  bool _sortAscending = true;
  int _sortColumnIndex = 0;
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _currentFilter = 'all';
              break;
            case 1:
              _currentFilter = 'debt';
              break;
            case 2:
              _currentFilter = 'no_debt';
              break;
          }
          _filterCustomers();
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      customerProvider.fetchCustomers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _filterCustomers() {
    final String searchText = searchController.text;
    customerProvider.filterCustomers(searchText, _currentFilter);
  }

  void _sort<T>(
      int columnIndex, bool ascending, List<CustomerModel> customers) {
    customers.sort((a, b) {
      final Comparable<T> aValue = _getValue<T>(a, columnIndex);
      final Comparable<T> bValue = _getValue<T>(b, columnIndex);
      return ascending
          ? aValue.compareTo(bValue as T)
          : bValue.compareTo(aValue as T);
    });
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  Comparable<T> _getValue<T>(CustomerModel customer, int columnIndex) {
    switch (columnIndex) {
      case 0:
        return customer.name as Comparable<T>;
      case 1:
        return customer.debt as Comparable<T>;
      default:
        return customer.name as Comparable<T>;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BaseScreen(
      title: 'الزبائن',
      actions: [],
      body: Column(
        children: [
          _buildSearchAndInfo(context),
          _buildTabBar(theme),

          // Main content
          Expanded(
            child: Consumer<CustomerProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return _buildLoadingState();
                }
                if (provider.filteredCustomers.isEmpty) {
                  return _buildEmptyState(colorScheme);
                }

                return _buildCustomersTable(theme, provider.filteredCustomers);
              },
            ),
          ),
        ],
      ),
      floatingActionButtons: [
        FloatingActionButton.extended(
          onPressed: () async {
            final added = await router.push('/customer-form');
            if (added == true) customerProvider.fetchCustomers();
          },
          backgroundColor: colorScheme.primary,
          label: Text(
            'إضافة زبون',
            style: TextStyle(color: colorScheme.onPrimary),
          ),
          icon: Icon(Icons.person_add, color: colorScheme.onPrimary),
        ),
      ],
    );
  }

  Widget _buildSearchAndInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          // Search bar with rounded corners and material design
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'ابحث عن زبون...',
              prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_30),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: theme.colorScheme.surface,
              contentPadding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_10,
                horizontal: Sizes.paddingAll_16,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon:
                          Icon(Icons.clear, color: theme.colorScheme.onSurface),
                      onPressed: () {
                        searchController.clear();
                        _filterCustomers();
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              _filterCustomers();
            },
          ),

          SizedBox(height: Sizes.height_16),

          // Stats row
          Consumer<CustomerProvider>(
            builder: (context, provider, child) {
              final totalCustomers = provider.customers.length;
              final customersWithDebt =
                  provider.customers.where((c) => c.debt > 0).length;
              final totalDebt = provider.customers.fold<double>(
                  0,
                  (sum, customer) =>
                      sum + (customer.debt > 0 ? customer.debt : 0));

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    Icons.person,
                    'مجموع الزبائن',
                    totalCustomers.toString(),
                    theme.colorScheme.primary,
                  ),
                  _buildStatItem(
                    context,
                    Icons.warning_amber_rounded,
                    'زبائن مع مديونية',
                    customersWithDebt.toString(),
                    Colors.orange,
                  ),
                  _buildStatItem(
                    context,
                    Icons.account_balance_wallet,
                    'مجموع المديونية',
                    totalDebt.toStringAsFixed(2),
                    Colors.red,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String label,
      String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: Sizes.iconSize_25),
        SizedBox(height: Sizes.height_5),
        Text(
          label,
          style: TextStyle(
              fontSize: Sizes.textSize_12, color: Colors.grey.shade600),
        ),
        SizedBox(height: Sizes.height_3),
        Text(
          value,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_30),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: TabBar(
        controller: _tabController,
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
    );
  }

  Widget _buildCustomersTable(ThemeData theme, List<CustomerModel> customers) {
    return RefreshIndicator(
      onRefresh: () => customerProvider.fetchCustomers(),
      child: Scrollbar(
        thumbVisibility: true,
        trackVisibility: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: Sizes.width_350,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                headingRowColor: WidgetStateColor.resolveWith(
                  (states) => theme.primaryColor.withOpacity(0.1),
                ),
                sortColumnIndex: _sortColumnIndex,
                sortAscending: _sortAscending,
                columnSpacing: Sizes.paddingAll_20,
                horizontalMargin: Sizes.paddingAll_16,
                dataRowHeight: Sizes.height_50,
                headingRowHeight: Sizes.height_50,
                columns: [
                  DataColumn(
                    label: Text(
                      'اسم الزبون',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onSort: (index, ascending) =>
                        _sort<String>(index, ascending, customers),
                  ),
                  DataColumn(
                    label: Text(
                      'المديونية',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                    onSort: (index, ascending) =>
                        _sort<num>(index, ascending, customers),
                  ),
                  DataColumn(
                    label: Text(
                      'الإجراءات',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: customers.map((customer) {
                  final hasDebt = customer.debt > 0;
                  final rowColor = hasDebt
                      ? WidgetStateProperty.resolveWith(
                          (states) => Colors.red.withAlpha(20),
                        )
                      : null;

                  return DataRow(
                    color: rowColor,
                    cells: [
                      DataCell(
                        Text(
                          customer.name,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          customer.debt.toString(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: hasDebt ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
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
                                size: Sizes.iconSize_20,
                                color: theme.primaryColor,
                              ),
                              onPressed: () =>
                                  router.push('/customer/${customer.id}'),
                              tooltip: 'عرض التفاصيل',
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
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: AnimationConfiguration.synchronized(
        duration: const Duration(milliseconds: 500),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_20),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_off_outlined,
                color: colorScheme.primary,
                size: Sizes.iconSize_90,
              ),
            ),
            SizedBox(height: Sizes.size_16),
            Text(
              'لم يتم العثور على زبائن',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              searchController.text.isNotEmpty
                  ? 'جرب البحث بكلمة مختلفة أو أضف زبائن جدد'
                  : 'أضف زبون جديد لبدء قائمة الزبائن',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Sizes.textSize_14,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            SizedBox(height: Sizes.height_25),
            ElevatedButton.icon(
              onPressed: () async {
                final added = await router.push('/customer-form');
                if (added == true) customerProvider.fetchCustomers();
              },
              icon: Icon(Icons.person_add),
              label: Text('إضافة زبون جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: Sizes.height_16),
          Text(
            'جاري تحميل الزبائن...',
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
