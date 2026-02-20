import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class CustomerListScreen extends StatefulWidget {
  CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final CustomerController customerController = Get.put(CustomerController());

  final TextEditingController searchController = TextEditingController();

  bool _sortAscending = true;

  int _sortColumnIndex = 0;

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
      case 0: // Sort by name
        return customer.name as Comparable<T>;
      case 1: // Sort by debt
        return customer.debt as Comparable<T>;
      default:
        return customer.name as Comparable<T>;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'الزبائن',
      body: RefreshIndicator(
        onRefresh: () => customerController.fetchCustomers(),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: TextField(
                controller: searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث عن زبون...',
                  prefixIcon: Icon(Icons.search, color: colorScheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  filled: true,
                  fillColor: colorScheme.surface,
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: colorScheme.onSurface),
                          onPressed: () {
                            searchController.clear();
                            customerController.filterCustomers('');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => customerController.filterCustomers(value),
              ),
            ),

            // Main Content
            Expanded(
              child: GetBuilder<CustomerController>(
                id: 'customers_list',
                builder: (controller) {
                  if (controller.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.filteredCustomers.isEmpty) {
                    return _buildEmptyState(colorScheme);
                  }
                  return _buildCustomersTable(
                    Theme.of(context),
                    controller.filteredCustomers,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton(
          shape: const CircleBorder(),
          onPressed: () async {
            final added = await router.push('/customer-form');
            if (added == true) customerController.fetchCustomers();
          },
          backgroundColor: colorScheme.primary,
          child: Icon(Icons.add, color: colorScheme.onPrimary),
        ),
      ],
    );
  }

  Widget _buildCustomersTable(ThemeData theme, List<CustomerModel> customers) {
    return Scrollbar(
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: Sizes.width_350,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowColor: MaterialStateColor.resolveWith(
                (states) => theme.primaryColor.withOpacity(0.1),
              ),
              sortColumnIndex: _sortColumnIndex,
              sortAscending: _sortAscending,
              columnSpacing: Sizes.paddingAll_20,
              horizontalMargin: Sizes.paddingAll_16,
              columns: [
                DataColumn(
                  label: const Text('اسم الزبون'),
                  onSort: (index, ascending) =>
                      _sort<String>(index, ascending, customers),
                ),
                DataColumn(
                  label: const Text('المديونية'),
                  numeric: true,
                  onSort: (index, ascending) =>
                      _sort<num>(index, ascending, customers),
                ),
                const DataColumn(label: Text('الإجراءات')),
              ],
              rows: customers.map((customer) {
                final rowColor = customer.debt > 0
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
                          color: customer.debt > 0 ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      IconButton(
                          icon: Icon(
                            Icons.info_outline_rounded,
                            size: Sizes.iconSize_20,
                            color: theme.primaryColor,
                          ),
                          onPressed: () =>
                              router.push('/customer', extra: customer)),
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

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined,
              color: colorScheme.primary, size: Sizes.iconSize_90),
          SizedBox(height: Sizes.size_16),
          Text(
            'لم يتم العثور على زبائن',
            style: TextStyle(
              fontSize: Sizes.textSize_20,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
