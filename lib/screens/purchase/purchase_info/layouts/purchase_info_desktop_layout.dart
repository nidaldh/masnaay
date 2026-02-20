import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';

import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/purchase_hero_section.dart';
import '../widgets/purchase_financial_breakdown.dart';
import '../widgets/purchase_products_table.dart';
import '../widgets/purchase_action_widgets.dart';

class PurchaseInfoDesktopLayout extends StatelessWidget {
  final PurchaseModel? purchaseData;
  final List<PurchaseProductModel> products;
  final String? vendorName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final bool isLoading;

  const PurchaseInfoDesktopLayout({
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
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column - Main Content
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Section
                PurchaseHeroSection(
                  purchaseData: purchaseData,
                  vendorName: vendorName,
                ),
                SizedBox(height: Sizes.height_20),

                // Financial Breakdown (only if there's a discount)
                PurchaseFinancialBreakdown(purchaseData: purchaseData),

                // Products Table
                PurchaseProductsTable(products: products),

                // Notes Section
                if (purchaseData?.notes?.isNotEmpty ?? false) ...[
                  SizedBox(height: Sizes.height_20),
                  _buildNotesSection(context),
                ],
              ],
            ),
          ),

          SizedBox(width: Sizes.width_24),

          // Right Column - Actions Sidebar
          PurchaseActionWidgets.buildDesktopActionsSidebar(
            context,
            purchaseData: purchaseData,
            onEdit: onEdit,
            onDelete: onDelete,
            onShare: onShare,
            vendorName: vendorName,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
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
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(Sizes.radius_12),
              border: Border.all(
                color: theme.dividerColor.withAlpha(100),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withAlpha(5),
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, Sizes.offset_2),
                ),
              ],
            ),
            child: Text(
              purchaseData!.notes!,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.6,
                color: theme.colorScheme.onSurface.withAlpha(200),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
