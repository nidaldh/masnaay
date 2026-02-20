import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/purchase_hero_section.dart';
import '../widgets/purchase_financial_breakdown.dart';
import '../widgets/purchase_products_table.dart';
import '../widgets/purchase_action_widgets.dart';

class PurchaseInfoMobileLayout extends StatelessWidget {
  final PurchaseModel? purchaseData;
  final List<PurchaseProductModel> products;
  final String? vendorName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final bool isLoading;

  const PurchaseInfoMobileLayout({
    super.key,
    required this.purchaseData,
    required this.products,
    this.vendorName,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section
            PurchaseHeroSection(
              purchaseData: purchaseData,
              vendorName: vendorName,
            ),

            // Financial Breakdown (only if there's a discount)
            PurchaseFinancialBreakdown(purchaseData: purchaseData),

            // Products Table
            PurchaseProductsTable(products: products),

            // Notes Section
            if (purchaseData?.notes?.isNotEmpty ?? false)
              _buildNotesSection(context),

            // Bottom padding for the action bar
            SizedBox(height: Sizes.height_80),
          ],
        ),
      ),
      bottomNavigationBar: PurchaseActionWidgets.buildMobileActionBar(
        context,
        purchaseData: purchaseData,
        onEdit: onEdit,
        onDelete: onDelete,
        onShare: onShare,
        isLoading: isLoading,
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.note_alt,
                size: Sizes.iconSize_20,
                color: theme.primaryColor,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                'notes'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              border: Border.all(
                color: theme.dividerColor.withAlpha(100),
                width: 1,
              ),
            ),
            child: Text(
              purchaseData!.notes!,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
                color: theme.colorScheme.onSurface.withAlpha(200),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
