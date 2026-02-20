import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/sizes.dart';

import 'package:easy_localization/easy_localization.dart';

class PurchaseActionWidgets {
  static Widget buildMobileActionBar(
    BuildContext context, {
    required PurchaseModel? purchaseData,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    required VoidCallback onShare,
    bool isLoading = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.dividerColor.withAlpha(100),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Edit Button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onEdit,
                icon: Icon(Icons.edit, size: Sizes.iconSize_18),
                label: Text('edit'.tr()), // TODO: Add to translations
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                ),
              ),
            ),
            SizedBox(width: Sizes.width_12),

            // More Actions Menu
            _buildMobileMoreActionsButton(context,
                onDelete: onDelete, isLoading: isLoading),
          ],
        ),
      ),
    );
  }

  static Widget buildDesktopActionsSidebar(
    BuildContext context, {
    required PurchaseModel? purchaseData,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
    required VoidCallback onShare,
    String? vendorName,
    bool isLoading = false,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: 280,
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Sizes.height_16,
        children: [
          // Quick Actions Section
          _buildDesktopSectionHeader(context, 'quickActions'.tr()),

          // Primary Actions
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onEdit,
              icon: Icon(Icons.edit, size: Sizes.iconSize_18),
              label: Text('edit'.tr()), // TODO: Add to translations
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
            ),
          ),

          // Danger Zone
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: isLoading ? null : onDelete,
              icon: Icon(Icons.delete, size: Sizes.iconSize_18),
              label: Text('delete'.tr()),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                  side: BorderSide(color: Colors.red.withAlpha(50)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildMobileMoreActionsButton(
    BuildContext context, {
    required VoidCallback onDelete,
    required bool isLoading,
  }) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'delete':
            onDelete();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: Sizes.iconSize_18, color: Colors.red),
              SizedBox(width: Sizes.width_12),
              Text(
                'delete'.tr(),
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: Sizes.paddingAll_14,
          horizontal: Sizes.paddingAll_16,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
        child: Icon(
          Icons.more_vert,
          size: Sizes.iconSize_18,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  static Widget _buildDesktopSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
        letterSpacing: 0.5,
      ),
    );
  }

  static Widget _buildVendorInfoCard(BuildContext context, String vendorName) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withAlpha(8),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(
          color: theme.primaryColor.withAlpha(30),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_8),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withAlpha(15),
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
                child: Icon(
                  Icons.business,
                  size: Sizes.iconSize_16,
                  color: theme.primaryColor,
                ),
              ),
              SizedBox(width: Sizes.width_8),
              Expanded(
                child: Text(
                  vendorName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showVendorDetails(context),
              icon: Icon(Icons.person, size: Sizes.iconSize_16),
              label: Text('View Details'.tr()), // TODO: Add to translations
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.primaryColor,
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void _showDuplicateDialog(BuildContext context) {
    // TODO: Implement duplicate functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Duplicate feature coming soon')),
    );
  }

  static void _showExportDialog(BuildContext context) {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export feature coming soon')),
    );
  }

  static void _showVendorDetails(BuildContext context) {
    // TODO: Implement vendor details navigation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Vendor details coming soon')),
    );
  }
}
