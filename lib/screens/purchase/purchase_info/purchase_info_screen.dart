import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'layouts/purchase_info_mobile_layout.dart';
import 'layouts/purchase_info_desktop_layout.dart';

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
    try {
      final response = await ApiClient.get(
        '/api/v1/contacts/${widget.vendorId}/purchase/${widget.purchaseId}',
      );
      if (response.statusCode == 200) {
        setState(() {
          purchaseData = PurchaseModel.fromJson(response.data['purchase']);
          products = purchaseData?.products ?? [];
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _handleEdit() async {
    await navigateTo(
      '/purchase/:vendorId'.replaceAll(
        ':vendorId',
        widget.vendorId,
      ),
      extra: purchaseData,
    );
    _fetchPurchaseInfo();
  }

  Future<void> _handleShare() async {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share functionality coming soon'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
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
        await context.read<ContactProvider>().fetchContacts();
        GoRouter.of(context).pop();
      }
    } catch (e) {
      debugPrint(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting purchase: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final theme = Theme.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.red,
              size: Sizes.iconSize_24,
            ),
            SizedBox(width: Sizes.width_8),
            Text(
              'deleteConfirmationTitle'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'deleteConfirmationMessage'.tr(),
              style: theme.textTheme.bodyLarge,
            ),
            SizedBox(height: Sizes.height_12),
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_12),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(20),
                borderRadius: BorderRadius.circular(Sizes.radius_8),
                border: Border.all(
                  color: Colors.red.withAlpha(50),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.red,
                    size: Sizes.iconSize_18,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('delete'.tr()),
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
    return BaseScreen(
      title: 'purchaseInfoTitle'.tr(),
      paddingTop: false,
      body: ResponsiveBuilder(
        mobileBuilder: (context) => isLoading
            ? const Center(child: CircularProgressIndicator())
            : PurchaseInfoMobileLayout(
                purchaseData: purchaseData,
                products: products,
                vendorName: purchaseData?.contactName,
                onEdit: _handleEdit,
                onDelete: _showDeleteConfirmation,
                onShare: _handleShare,
                isLoading: isLoading,
              ),
        desktopBuilder: (context) => isLoading
            ? const Center(child: CircularProgressIndicator())
            : PurchaseInfoDesktopLayout(
                purchaseData: purchaseData,
                products: products,
                vendorName: purchaseData?.contactName,
                onEdit: _handleEdit,
                onDelete: _showDeleteConfirmation,
                onShare: _handleShare,
                isLoading: isLoading,
              ),
      ),
    );
  }
}
