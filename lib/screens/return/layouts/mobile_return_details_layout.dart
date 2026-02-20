import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/return/return_info_response_model.dart';
import 'package:mahaly/utils/sizes.dart';

class MobileReturnDetailsLayout extends StatelessWidget {
  final ReturnInfoResponseModel returnData;

  const MobileReturnDetailsLayout({
    super.key,
    required this.returnData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numberFormatter = NumberFormat('#,##0.00', 'ar');

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Return Information Card
          _buildReturnInfoCard(theme, numberFormatter),
          SizedBox(height: Sizes.height_16),

          // Products Section (only if products exist)
          if (returnData.hasProducts) ...[
            _buildProductsSection(theme, numberFormatter),
            SizedBox(height: Sizes.height_16),
          ],

          // Notes Section (if notes exist)
          if (returnData.notes != null && returnData.notes!.isNotEmpty) ...[
            _buildNotesSection(theme),
          ],
        ],
      ),
    );
  }

  Widget _buildReturnInfoCard(ThemeData theme, NumberFormat numberFormatter) {
    final dateFormatter = DateFormat('yyyy/MM/dd');

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 24,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'returnInformation'.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),

            // Return details
            _buildInfoRow(
              Icons.calendar_today,
              'returnDate'.tr(),
              dateFormatter.format(returnData.createdAt),
              theme,
            ),
            _buildInfoRow(
              Icons.person,
              'contactName'.tr(),
              returnData.contactName,
              theme,
            ),
            _buildInfoRow(
              Icons.category,
              'returnType'.tr(),
              returnData.displayReturnType.tr(),
              theme,
            ),

            // Financial information
            if (returnData.discount > 0) ...[
              Divider(height: Sizes.height_24),
              _buildInfoRow(
                Icons.receipt,
                'subtotal'.tr(),
                numberFormatter.format(returnData.subtotal),
                theme,
              ),
              _buildInfoRow(
                Icons.discount,
                'discount'.tr(),
                numberFormatter.format(returnData.discount),
                theme,
                isNegative: true,
              ),
            ],
            Divider(height: Sizes.height_24),
            _buildInfoRow(
              Icons.monetization_on,
              'totalReturnAmount'.tr(),
              numberFormatter.format(returnData.totalAmount),
              theme,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    ThemeData theme, {
    bool isNegative = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.height_8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          SizedBox(width: Sizes.width_12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isNegative
                  ? theme.colorScheme.error
                  : isTotal
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection(ThemeData theme, NumberFormat numberFormatter) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.inventory,
                  size: 24,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'returnProducts'.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),

            // Products list for mobile
            if (returnData.hasProducts) ...[
              ...returnData.products.map((product) => _buildProductCard(
                    product,
                    theme,
                    numberFormatter,
                  )),
            ] else ...[
              // No products message
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(height: Sizes.height_8),
                    Text(
                      'noProductsInReturn'.tr(),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: Sizes.height_4),
                    Text(
                      'noteOnlyReturnExplanation'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(
      dynamic product, ThemeData theme, NumberFormat numberFormatter) {
    return Card(
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.productName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: Sizes.height_8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'quantity'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${product.quantity}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'price'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      numberFormatter.format(product.unitPrice),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'total'.tr(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      numberFormatter.format(product.totalPrice),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note,
                  size: 24,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'returnNotes'.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_16),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                returnData.notes!,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
