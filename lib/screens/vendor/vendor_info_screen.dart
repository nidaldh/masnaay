import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/vendor_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class VendorInfoScreen extends StatefulWidget {
  final dynamic vendorId;

  const VendorInfoScreen({super.key, required this.vendorId});

  @override
  _VendorInfoScreenState createState() => _VendorInfoScreenState();
}

class _VendorInfoScreenState extends State<VendorInfoScreen> {
  late VendorProvider vendorProvider;
  bool _isInit = false;

  /// Track the current sorted column and sort direction
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void didChangeDependencies() {
    if (!_isInit) {
      vendorProvider = Provider.of<VendorProvider>(context, listen: false);
      _fetchVendorInfo();
      _fetchPurchases();
      _isInit = true;
    }
    super.didChangeDependencies();
  }

  Future<void> _fetchVendorInfo() async {
    await vendorProvider.fetchVendorById(widget.vendorId);
    setState(() {});
  }

  Future<void> _fetchPurchases() async {
    await vendorProvider.fetchPurchases(widget.vendorId);
    setState(() {});
  }

  @override
  void dispose() {
    vendorProvider.clearVendor();
    vendorProvider.clearPurchases();
    super.dispose();
  }

  /// Sorts the purchases list based on the given columnIndex and direction.
  void _sortPurchases(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });

    vendorProvider.purchases.sort((a, b) {
      int compareResult;
      switch (columnIndex) {
        case 0: // Sort by date
        // If your date is a simple lexicographical format (e.g. "2023-01-01"), direct compare is often fine.
        // Otherwise parse them into DateTime objects for a more accurate comparison.
          compareResult = a.date.compareTo(b.date);
          break;
        case 1: // Sort by total
          compareResult = a.total.compareTo(b.total);
          break;
        default:
          compareResult = 0;
      }
      return ascending ? compareResult : -compareResult;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'معلومات المورد',
      actions: [
        IconButton(
          onPressed: () async {
            if (vendorProvider.vendor != null) {
              final update = await router.push(
                '/vendor-form',
                extra: vendorProvider.vendor,
              );
              if (update == true) {
                _fetchVendorInfo();
              }
            }
          },
          icon: const Icon(Icons.edit),
        ),
      ],
      body: vendorProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildVendorHeader(theme, vendorProvider.vendor),
            SizedBox(height: Sizes.height_10),
            _buildActionButtons(theme, vendorProvider.vendor),
            SizedBox(height: Sizes.height_10),
            _buildUnpaidAmountCard(theme, vendorProvider.vendor),
            SizedBox(height: Sizes.height_10),
            _buildPurchasesList(theme, vendorProvider.purchases),
          ],
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () async {
            if (vendorProvider.vendor != null) {
              final added = await router.push(
                '/vendor/${vendorProvider.vendor!.id}/purchase',
              );
              if (added == true) {
                _fetchPurchases();
              }
            }
          },
          backgroundColor: theme.primaryColor,
          child: Icon(Icons.add, size: Sizes.iconSize_25),
        ),
      ],
    );
  }

  // ----------------------------------
  // VENDOR HEADER
  // ----------------------------------
  Widget _buildVendorHeader(ThemeData theme, VendorModel? vendor) {
    return Column(
      children: [
        Text(
          vendor?.name ?? '',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: Sizes.height_8),
        Text(
          vendor?.phone ?? '',
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  // ----------------------------------
  // ACTION BUTTONS
  // ----------------------------------
  Widget _buildActionButtons(ThemeData theme, VendorModel? vendor) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () async {
              if (vendor != null) {
                final update = await router.push(
                  '/vendor-payment',
                  extra: {'vendor': vendor},
                );
                if (update == true) {
                  _fetchVendorInfo();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
            ),
            child: const Text('إضافة دفعة'),
          ),
        ),
        SizedBox(width: Sizes.width_15),
        Expanded(
          child: ElevatedButton(
            onPressed: () async {
              if (vendor != null) {
                final update = await router.push(
                  '/vendor/${vendor.id}/payments',
                );
                if (update == true) {
                  _fetchVendorInfo();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
            ),
            child: const Text('الدفعات'),
          ),
        ),
      ],
    );
  }

  // ----------------------------------
  // UNPAID AMOUNT CARD
  // ----------------------------------
  Widget _buildUnpaidAmountCard(ThemeData theme, VendorModel? vendor) {
    final debt = vendor?.debt ?? 0.0;
    return Card(
      margin: EdgeInsets.symmetric(vertical: Sizes.height_8),
      child: ListTile(
        leading: Icon(Icons.money_off, color: theme.primaryColor),
        title: Text(
          'إجمالي المبلغ غير المدفوع:',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: Text(
          '$debt',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: debt > 0 ? Colors.redAccent : theme.primaryColorDark,
          ),
        ),
      ),
    );
  }

  // ----------------------------------
  // PURCHASES TABLE (sortable)
  // ----------------------------------
  Widget _buildPurchasesList(ThemeData theme, List<PurchaseModel> purchases) {
    if (purchases.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: Sizes.height_16),
        child: Center(
          child: Text(
            'لا توجد مشتريات.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المشتريات:',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: Sizes.height_16),
        Card(
          elevation: Sizes.elevation_1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              // Tie the sort state to your variables
              sortColumnIndex: _sortColumnIndex,
              sortAscending: _sortAscending,
              headingRowColor: MaterialStateColor.resolveWith(
                    (states) => theme.primaryColor.withOpacity(0.1),
              ),
              decoration: BoxDecoration(
                border: Border.all(color: theme.primaryColor),
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
              columnSpacing: Sizes.width_30,
              columns: [
                DataColumn(
                  label: const Text('التاريخ'),
                  onSort: (columnIndex, ascending) =>
                      _sortPurchases(columnIndex, ascending),
                ),
                DataColumn(
                  label: const Text('المجموع'),
                  numeric: true,
                  onSort: (columnIndex, ascending) =>
                      _sortPurchases(columnIndex, ascending),
                ),
                const DataColumn(label: Text('الإجراءات')),
              ],
              rows: purchases.map((purchase) {
                return DataRow(
                  cells: [
                    DataCell(Text(purchase.date)),
                    DataCell(Text('${purchase.total} ₪')),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.info,
                              color: theme.primaryColor,
                              size: Sizes.iconSize_20,
                            ),
                            onPressed: () async {
                              final update = await router.push(
                                '/vendor/${widget.vendorId}/purchase/${purchase.id}',
                              );
                              if (update == true) {
                                _fetchPurchases();
                              }
                            },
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
      ],
    );
  }
}