import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/components/cash_analytics_components.dart';
import 'package:easy_localization/easy_localization.dart';

/// Model for filter state
class CashFilterState {
  String searchQuery;
  String? selectedType;
  String? selectedContact;

  CashFilterState({
    this.searchQuery = '',
    this.selectedType,
    this.selectedContact,
  });

  bool get hasActiveFilters {
    return searchQuery.isNotEmpty ||
        selectedType != null ||
        selectedContact != null;
  }

  void clear() {
    searchQuery = '';
    selectedType = null;
    selectedContact = null;
  }

  CashFilterState copyWith({
    String? searchQuery,
    String? selectedType,
    String? selectedContact,
  }) {
    return CashFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedType: selectedType ?? this.selectedType,
      selectedContact: selectedContact ?? this.selectedContact,
    );
  }
}

/// Widget for cash transaction filters
class CashFiltersWidget extends StatefulWidget {
  final List<CashTransaction> transactions;
  final CashFilterState filterState;
  final Function(CashFilterState) onFilterChanged;

  const CashFiltersWidget({
    super.key,
    required this.transactions,
    required this.filterState,
    required this.onFilterChanged,
  });

  @override
  State<CashFiltersWidget> createState() => _CashFiltersWidgetState();
}

class _CashFiltersWidgetState extends State<CashFiltersWidget> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.filterState.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CashFiltersWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterState.searchQuery != oldWidget.filterState.searchQuery) {
      _searchController.text = widget.filterState.searchQuery;
    }
  }

  List<String> get _uniqueTypes {
    return widget.transactions
        .map((t) => CashAnalyticsComponents.getTransactionTypeLabel(t))
        .toSet()
        .toList();
  }

  List<String> get _uniqueContacts {
    return widget.transactions
        .map((t) => CashAnalyticsComponents.getContactName(t))
        .where((name) => name != 'no_contact'.tr())
        .toSet()
        .toList();
  }

  void _updateFilter({
    String? searchQuery,
    String? selectedType,
    String? selectedContact,
    bool clearAll = false,
  }) {
    if (clearAll) {
      _searchController.clear();
      widget.onFilterChanged(CashFilterState());
      return;
    }

    final newState = widget.filterState.copyWith(
      searchQuery: searchQuery,
      selectedType: selectedType,
      selectedContact: selectedContact,
    );
    widget.onFilterChanged(newState);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          Sizes.paddingAll_24, 0, Sizes.paddingAll_24, Sizes.paddingAll_16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'search_transactions'.tr(),
                hintText: 'search_transactions'.tr(),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                suffixIcon: widget.filterState.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _updateFilter(searchQuery: ''),
                      )
                    : null,
              ),
              onChanged: (value) => _updateFilter(searchQuery: value),
            ),
          ),
          SizedBox(width: Sizes.width_16),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              value: widget.filterState.selectedType,
              decoration: InputDecoration(
                labelText: 'filter_by_type'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text('all'.tr()),
                ),
                ..._uniqueTypes.map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    )),
              ],
              onChanged: (value) => _updateFilter(selectedType: value),
            ),
          ),
          SizedBox(width: Sizes.width_16),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<String>(
              value: widget.filterState.selectedContact,
              decoration: InputDecoration(
                labelText: 'filter_by_contact'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text('all'.tr()),
                ),
                ..._uniqueContacts.map((contact) => DropdownMenuItem(
                      value: contact,
                      child: Text(contact),
                    )),
              ],
              onChanged: (value) => _updateFilter(selectedContact: value),
            ),
          ),
          SizedBox(width: Sizes.width_16),
          ElevatedButton.icon(
            icon: const Icon(Icons.clear),
            label: Text('clear_filters'.tr()),
            onPressed: widget.filterState.hasActiveFilters
                ? () => _updateFilter(clearAll: true)
                : null,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_16,
                vertical: Sizes.paddingAll_12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget to display filtered totals summary
class FilteredTotalsWidget extends StatelessWidget {
  final List<CashTransaction> filteredTransactions;
  final int totalTransactionsCount;
  final VoidCallback onClearFilters;

  const FilteredTotalsWidget({
    super.key,
    required this.filteredTransactions,
    required this.totalTransactionsCount,
    required this.onClearFilters,
  });

  Map<String, double> get _filteredTotals {
    double totalIncome = 0;
    double totalOutcome = 0;
    double totalBalance = 0;

    for (final transaction in filteredTransactions) {
      totalBalance += transaction.amount;
      if (transaction.amount > 0) {
        totalIncome += transaction.amount;
      } else {
        totalOutcome += transaction.amount.abs();
      }
    }

    return {
      'income': totalIncome,
      'outcome': totalOutcome,
      'balance': totalBalance,
      'count': filteredTransactions.length.toDouble(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = _filteredTotals;
    final filteredCount = totals['count']!.toInt();

    return Container(
      margin: EdgeInsets.fromLTRB(
        Sizes.paddingAll_24,
        Sizes.paddingAll_8,
        Sizes.paddingAll_24,
        Sizes.paddingAll_16,
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_list,
                color: theme.colorScheme.primary,
                size: Sizes.iconSize_20,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                'showing_filtered_results'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.clear),
                label: Text('clear_filters'.tr()),
                onPressed: onClearFilters,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              Expanded(
                child: _FilteredTotalCard(
                  context: context,
                  title: 'total_received'.tr(),
                  value: totals['income']!,
                  icon: Icons.trending_up,
                  color: Colors.green,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: _FilteredTotalCard(
                  context: context,
                  title: 'total_paid'.tr(),
                  value: totals['outcome']!,
                  icon: Icons.trending_down,
                  color: Colors.red,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: _FilteredTotalCard(
                  context: context,
                  title: 'balance'.tr(),
                  value: totals['balance']!,
                  icon: Icons.account_balance,
                  color: totals['balance']! >= 0 ? Colors.green : Colors.red,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: _FilteredTotalCard(
                  context: context,
                  title: 'total_transactions'.tr(),
                  value: totals['count']!,
                  icon: Icons.receipt,
                  color: theme.colorScheme.primary,
                  isCount: true,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'showing_transactions_count'
                .tr()
                .replaceFirst('{}', filteredCount.toString())
                .replaceFirst('{}', totalTransactionsCount.toString()),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Private widget for filtered total cards
class _FilteredTotalCard extends StatelessWidget {
  final BuildContext context;
  final String title;
  final double value;
  final IconData icon;
  final Color color;
  final bool isCount;

  const _FilteredTotalCard({
    required this.context,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.isCount = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: color,
                size: Sizes.iconSize_16,
              ),
              SizedBox(width: Sizes.width_4),
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_4),
          Text(
            isCount
                ? value.toInt().toString()
                : CashAnalyticsComponents.formatAmount(value),
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Utility class for filtering transactions
class CashTransactionFilter {
  static List<CashTransaction> applyFilters(
    List<CashTransaction> transactions,
    CashFilterState filterState,
  ) {
    return transactions.where((transaction) {
      // Search filter
      if (filterState.searchQuery.isNotEmpty) {
        final detail = buildTransactionDetail(transaction).toLowerCase();
        final contactName =
            CashAnalyticsComponents.getContactName(transaction).toLowerCase();
        final searchLower = filterState.searchQuery.toLowerCase();

        if (!detail.contains(searchLower) &&
            !contactName.contains(searchLower)) {
          return false;
        }
      }

      // Type filter
      if (filterState.selectedType != null) {
        final type =
            CashAnalyticsComponents.getTransactionTypeLabel(transaction);
        if (type != filterState.selectedType) {
          return false;
        }
      }

      // Contact filter
      if (filterState.selectedContact != null) {
        final contactName = CashAnalyticsComponents.getContactName(transaction);
        if (contactName != filterState.selectedContact) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
