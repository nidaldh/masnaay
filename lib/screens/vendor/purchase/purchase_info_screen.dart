import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/main.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class PurchaseInfoScreen extends StatefulWidget {
  final String vendorId;
  final String purchaseId;

  const PurchaseInfoScreen({
    super.key,
    required this.vendorId,
    required this.purchaseId,
  });

  @override
  _PurchaseInfoScreenState createState() => _PurchaseInfoScreenState();
}

class _PurchaseInfoScreenState extends State<PurchaseInfoScreen> {
  bool isLoading = true;
  PurchaseModel? purchaseData;
  List<PurchaseProductModel> products = [];

  @override
  void initState() {
    super.initState();
    _fetchPurchaseInfo();
  }

  Future<void> _fetchPurchaseInfo() async {
    isLoading = true;
    try {
      final response = await ApiClient.get(
        '/api/v1/contacts/${widget.vendorId}/purchase/${widget.purchaseId}',
      );
      if (response.statusCode == 200) {
        setState(() {
          purchaseData = PurchaseModel.fromJson(response.data['purchase']);
          products = purchaseData?.products ?? [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
      setState(() => isLoading = false);
    }
  }

  Future<void> _deletePurchase() async {
    try {
      setState(() => isLoading = true);

      final response = await ApiClient.delete(
        '/api/v1/contacts/${widget.vendorId}/purchase/${widget.purchaseId}',
      );

      if (response.statusCode == 200) {
        await context.read<ContactProvider>().fetchPurchases(widget.vendorId);
        await context.read<ContactProvider>().fetchVendorById(widget.vendorId);
        await context.read<ContactProvider>().fetchVendors();
        GoRouter.of(context).pop();
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف عملية الشراء؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await _deletePurchase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'تفاصيل عملية الشراء',
      actions: [
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: isLoading ? null : _showDeleteConfirmation,
          color: Colors.red,
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: isLoading
              ? null
              : () async {
                  await navigateTo(
                    '/purchase/:vendorId'.replaceAll(
                      ':vendorId',
                      widget.vendorId,
                    ),
                    extra: purchaseData,
                  );
                  _fetchPurchaseInfo();
                },
        ),
      ],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard(theme),
                  _buildProductsTable(theme),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard(ThemeData theme) {
    return Card(
      elevation: Sizes.elevation_1,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_5),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.calendar_today, size: Sizes.iconSize_20),
              title: const Text('التاريخ'),
              trailing: Text(
                purchaseData?.date ?? '',
                style: TextStyle(
                  color: theme.primaryColor,
                  fontSize: Sizes.textSize_16,
                ),
              ),
            ),
            if (purchaseData?.discount != null && purchaseData!.discount! > 0)
              ListTile(
                leading: Icon(Icons.money, size: Sizes.iconSize_20),
                title: const Text('المجموع قبل الخصم'),
                trailing: Text(
                  numberFormatter.format(purchaseData?.subtotal ?? 0),
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: Sizes.textSize_16,
                  ),
                ),
              ),
            if (purchaseData?.discount != null && purchaseData!.discount! > 0)
              ListTile(
                leading: Icon(Icons.discount, size: Sizes.iconSize_20),
                title: const Text('الخصم'),
                trailing: Text(
                  numberFormatter.format(purchaseData?.discount ?? 0),
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: Sizes.textSize_16,
                  ),
                ),
              ),
            ListTile(
              leading: Icon(Icons.attach_money, size: Sizes.iconSize_20),
              title: const Text('المجموع النهائي'),
              trailing: Text(
                numberFormatter.format(purchaseData?.total ?? 0),
                style: TextStyle(
                  color: theme.primaryColor,
                  fontSize: Sizes.textSize_16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (purchaseData?.notes?.isNotEmpty ?? false) ...[
              ListTile(
                leading: Icon(Icons.note, size: Sizes.iconSize_20),
                title: const Text('ملاحظات'),
                subtitle: Text(
                  purchaseData!.notes!,
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: Sizes.textSize_16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductsTable(ThemeData theme) {
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: const Text('لا توجد منتجات'),
        ),
      );
    }

    return Card(
      elevation: Sizes.elevation_1,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: Sizes.width_12,
          headingRowColor: WidgetStateColor.resolveWith(
            (states) => theme.primaryColor.withAlpha(30),
          ),
          columns: const [
            DataColumn(label: Text('المنتج')),
            DataColumn(label: Text('الكمية'), numeric: true),
            DataColumn(label: Text('السعر'), numeric: true),
            DataColumn(label: Text('المجموع'), numeric: true),
          ],
          rows: products.map((product) {
            final total = product.quantity * product.price;

            return DataRow(
              cells: [
                DataCell(SizedBox(
                  child: Text(
                    product.productName,
                    maxLines: 3,
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                    ),
                  ),
                )),
                DataCell(Text(
                  '${product.quantity}',
                  style: TextStyle(fontSize: Sizes.textSize_12),
                )),
                DataCell(Text(
                  numberFormatter.format(product.price),
                  style: TextStyle(fontSize: Sizes.textSize_12),
                )),
                DataCell(Text(
                  numberFormatter.format(total),
                  style: TextStyle(fontSize: Sizes.textSize_12),
                )),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
