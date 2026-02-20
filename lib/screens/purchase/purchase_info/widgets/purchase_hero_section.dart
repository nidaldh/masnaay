import 'package:flutter/material.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class PurchaseHeroSection extends StatelessWidget {
  final PurchaseModel? purchaseData;
  final String? vendorName;

  const PurchaseHeroSection({
    super.key,
    required this.purchaseData,
    this.vendorName,
  });

  Color _getStatusColor(BuildContext context) {
    // For now, assuming paid status - this can be enhanced with actual payment data
    return Colors.green;
  }

  String _getStatusText() {
    // For now, assuming paid status - this can be enhanced with actual payment data
    return 'paidStatus'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = ResponsiveUtils.isMobileScreen(context);

    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.primaryColor.withAlpha(10),
            theme.primaryColor.withAlpha(5),
          ],
        ),
        borderRadius: BorderRadius.circular(Sizes.radius_16),
        border: Border.all(
          color: theme.primaryColor.withAlpha(20),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withAlpha(8),
            blurRadius: Sizes.blurRadius_12,
            offset: Offset(0, Sizes.offset_4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: isMobile
            ? _buildMobileLayout(context, theme)
            : _buildDesktopLayout(context, theme),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Vendor Info
        _buildVendorInfo(context, theme),
        SizedBox(height: Sizes.height_20),

        // Date
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: Sizes.iconSize_18,
              color: theme.primaryColor,
            ),
            SizedBox(width: Sizes.width_8),
            Text(
              purchaseData?.date ?? '',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(180),
              ),
            ),
          ],
        ),
        SizedBox(height: Sizes.height_24),

        // Total Amount - Hero Display
        Center(
          child: Column(
            children: [
              Text(
                'finalTotal'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(150),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                numberFormatter.format(purchaseData?.total ?? 0),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                  fontSize: Sizes.textSize_32,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        // Left Section - Basic Info
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVendorInfo(context, theme),
              SizedBox(height: Sizes.height_12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: Sizes.iconSize_18,
                    color: theme.primaryColor,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Text(
                    purchaseData?.date ?? '',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Right Section - Amount and Status
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'finalTotal'.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withAlpha(150),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: Sizes.height_4),
                  Text(
                    numberFormatter.format(purchaseData?.total ?? 0),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVendorInfo(BuildContext context, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          decoration: BoxDecoration(
            color: theme.primaryColor.withAlpha(15),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          child: Icon(
            Icons.business,
            size: Sizes.iconSize_20,
            color: theme.primaryColor,
          ),
        ),
        SizedBox(width: Sizes.width_12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'vendor'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(150),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: Sizes.height_2),
              Text(
                vendorName ?? 'N/A',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
