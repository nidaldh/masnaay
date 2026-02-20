import 'package:flutter/material.dart';
import 'package:mahaly/utils/api_serice.dart';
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
  bool isLoading = true;
  VendorModel? vendor;
  List<PurchaseModel> purchases = [];

  @override
  void initState() {
    super.initState();
    _fetchVendorInfo();
    _fetchPurchases();
  }

  Future<void> _fetchVendorInfo() async {
    try {
      final vendorProvider =
          Provider.of<VendorProvider>(context, listen: false);
      vendor = await vendorProvider.fetchVendorById(widget.vendorId);
    } catch (e, s) {
      debugPrint('$e\n$s');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchPurchases() async {
    try {
      final response = await ApiService()
          .getRequest('/api/v1/vendor/${widget.vendorId}/purchase');
      if (response.statusCode == 200) {
        setState(() {
          purchases = (response.data['purchases'] as List)
              .map((json) => PurchaseModel.fromJson(json))
              .toList();
        });
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
        title: 'معلومات المورد',
        actions: [
          IconButton(
            onPressed: () async {
              if (vendor != null) {
                final update = await router.push('/vendor-form', extra: vendor);
                if (update == true) {
                  _fetchVendorInfo();
                }
              }
            },
            icon: Icon(Icons.edit),
          ),
        ],
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildVendorHeader(theme),
                    SizedBox(height: Sizes.height_16),
                    _buildActionButtons(theme),
                    SizedBox(height: Sizes.height_16),
                    _buildUnpaidAmountCard(theme),
                    SizedBox(height: Sizes.height_16),
                    _buildPurchasesList(theme),
                  ],
                ),
              ),
        floatingActionButtons: [
          FloatingActionButton(
            onPressed: () async {
              if (vendor != null) {
                final added =
                    await router.push('/vendor/${vendor!.id}/purchase');
                if (added == true) {
                  _fetchPurchases();
                }
              }
            },
            backgroundColor: theme.primaryColor,
            child: Icon(Icons.add, size: Sizes.iconSize_25),
          ),
        ]);
  }

  Widget _buildVendorHeader(ThemeData theme) {
    return Center(
      child: Column(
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
      ),
    );
  }

  Widget _buildActionButtons(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () async {
              if (vendor != null) {
                final update = await router.push('/vendor-payment', extra: {
                  'vendor': vendor,
                });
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
                final update = router.push('/vendor/${vendor!.id}/payments');
                if (update == true) {
                  _fetchVendorInfo();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
            ),
            child: const Text('الدفعات'),
          ),
        ),
      ],
    );
  }

  Widget _buildUnpaidAmountCard(ThemeData theme) {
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
          '${vendor?.debt ?? 0}',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: (vendor?.debt ?? 0) > 0
                ? Colors.redAccent
                : theme.primaryColorDark,
          ),
        ),
      ),
    );
  }

  Widget _buildPurchasesList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المشتريات:',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: Sizes.height_8),
        purchases.isEmpty
            ? Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
                  child: Text(
                    'لا توجد مشتريات.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: purchases.length,
                itemBuilder: (context, index) {
                  final purchase = purchases[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
                    child: ListTile(
                      title: Text('المجموع: ${purchase.total}'),
                      trailing: Text(' ${purchase.date}',
                          style: theme.textTheme.bodyMedium),
                      subtitle: Text(
                        ' ${purchase.notes}',
                        style: theme.textTheme.bodyMedium,
                        maxLines: 3,
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }
}
