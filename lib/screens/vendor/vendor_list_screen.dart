import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/vendor_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class VendorListScreen extends StatefulWidget {
  const VendorListScreen({super.key});

  @override
  _VendorListScreenState createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _sortAscending = true;
  int _sortColumnIndex = 0;

  @override
  void initState() {
    super.initState();
    // Fetch vendors as soon as the screen is loaded
    Future.microtask(() => context.read<VendorProvider>().fetchVendors());
  }

  void _sort<T>(int columnIndex, bool ascending, List<VendorModel> vendors) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });

    vendors.sort((a, b) {
      final Comparable<T> aValue = _getValue<T>(a, columnIndex);
      final Comparable<T> bValue = _getValue<T>(b, columnIndex);
      return ascending
          ? aValue.compareTo(bValue as T)
          : bValue.compareTo(aValue as T);
    });
  }

  Comparable<T> _getValue<T>(VendorModel vendor, int columnIndex) {
    switch (columnIndex) {
      case 0: // Sort by name
        return vendor.name as Comparable<T>;
      case 1: // Sort by debt
        return vendor.debt as Comparable<T>;
      default:
        return vendor.name as Comparable<T>;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vendorProvider = Provider.of<VendorProvider>(context);

    return BaseScreen(
      title: 'قائمة الموردين',
      body: RefreshIndicator(
        onRefresh: () => vendorProvider.fetchVendors(),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'ابحث عن مورد...',
                  prefixIcon: Icon(Icons.search, color: colors.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: colors.onSurface),
                          onPressed: () {
                            _searchController.clear();
                            vendorProvider.filterVendors('');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => vendorProvider.filterVendors(value),
              ),
            ),

            // Main Content
            Expanded(
              child: vendorProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : vendorProvider.filteredVendors.isEmpty
                      ? _buildEmptyState(theme)
                      : _buildVendorsTable(
                          theme,
                          vendorProvider.filteredVendors,
                        ),
            ),
          ],
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton(
          shape: const CircleBorder(),
          onPressed: () async {
            final added = await router.push('/vendor-form');
            if (added == true) context.read<VendorProvider>().fetchVendors();
          },
          backgroundColor: theme.primaryColor,
          child: Icon(Icons.add, color: colors.onPrimary),
        ),
      ],
    );
  }

  /// Builds a scrollable DataTable with a fixed width.
  Widget _buildVendorsTable(ThemeData theme, List<VendorModel> vendors) {
    return Scrollbar(
      thumbVisibility: true, // Show the scrollbar thumb for easier scrolling
      trackVisibility: true, // Optionally show the scrollbar track
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: Sizes.width_350, // << Set your desired static width here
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
                  label: const Text('اسم المورد'),
                  onSort: (index, ascending) =>
                      _sort<String>(index, ascending, vendors),
                ),
                DataColumn(
                  label: const Text('المديونية'),
                  numeric: true,
                  onSort: (index, ascending) =>
                      _sort<num>(index, ascending, vendors),
                ),
                const DataColumn(label: Text('الإجراءات')),
              ],
              rows: vendors.map((vendor) {
                final rowColor = vendor.debt > 0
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
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        numberFormatter.format(vendor.debt),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: vendor.debt > 0 ? Colors.red : Colors.green,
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
                        onPressed: () => router.pushNamed(
                          'vendor-info',
                          pathParameters: {'vendorId': vendor.id.toString()},
                        ),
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

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.group_off,
              size: Sizes.iconSize_60, color: theme.disabledColor),
          SizedBox(height: Sizes.height_16),
          Text(
            'لا يوجد موردين مسجلين',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      ),
    );
  }
}
