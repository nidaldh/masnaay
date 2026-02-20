import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/return/return_info_response_model.dart';
import 'package:mahaly/utils/sizes.dart';

class DesktopReturnDetailsLayout extends StatelessWidget {
  final ReturnInfoResponseModel returnData;

  const DesktopReturnDetailsLayout({
    super.key,
    required this.returnData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final numberFormatter = NumberFormat('#,##0.00', 'ar');

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column - Return Info and Notes
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildReturnInfoCard(theme, numberFormatter),
                if (returnData.notes != null &&
                    returnData.notes!.isNotEmpty) ...[
                  SizedBox(height: Sizes.height_16),
                  _buildNotesSection(theme),
                ],
              ],
            ),
          ),
          SizedBox(width: Sizes.width_20),
          // Right Column - Products
          Expanded(
            flex: 3,
            child: _buildProductsSection(theme, numberFormatter),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnInfoCard(ThemeData theme, NumberFormat numberFormatter) {
    final dateFormatter = DateFormat('yyyy/MM/dd');

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 28,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_12),
                Text(
                  'returnInformation'.tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_20),

            // Return details in a more organized layout
            _buildInfoSection(
              'basicInformation'.tr(),
              [
                _InfoItem(
                  Icons.calendar_today,
                  'returnDate'.tr(),
                  dateFormatter.format(returnData.createdAt),
                ),
                _InfoItem(
                  Icons.person,
                  'contactName'.tr(),
                  returnData.contactName,
                ),
                _InfoItem(
                  Icons.category,
                  'returnType'.tr(),
                  returnData.displayReturnType.tr(),
                ),
              ],
              theme,
            ),

            SizedBox(height: Sizes.height_20),

            // Financial information
            _buildInfoSection(
              'financialInformation'.tr(),
              [
                if (returnData.discount > 0) ...[
                  _InfoItem(
                    Icons.receipt,
                    'subtotal'.tr(),
                    numberFormatter.format(returnData.subtotal),
                  ),
                  _InfoItem(
                    Icons.discount,
                    'discount'.tr(),
                    numberFormatter.format(returnData.discount),
                    isNegative: true,
                  ),
                ],
                _InfoItem(
                  Icons.monetization_on,
                  'totalReturnAmount'.tr(),
                  numberFormatter.format(returnData.totalAmount),
                  isTotal: true,
                ),
              ],
              theme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    List<_InfoItem> items,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.primaryColor,
          ),
        ),
        SizedBox(height: Sizes.height_12),
        ...items.map((item) => _buildInfoRow(
              item.icon,
              item.label,
              item.value,
              theme,
              isNegative: item.isNegative,
              isTotal: item.isTotal,
            )),
      ],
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
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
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
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.inventory,
                  size: 28,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_12),
                Text(
                  'returnProducts'.tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_20),

            // Products table for desktop
            if (returnData.hasProducts) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  headingRowColor: WidgetStateColor.resolveWith(
                    (states) => theme.primaryColor.withOpacity(0.1),
                  ),
                  headingTextStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  columns: [
                    DataColumn(
                      label: Text('products'.tr()),
                    ),
                    DataColumn(
                      label: Text('quantity'.tr()),
                      numeric: true,
                    ),
                    DataColumn(
                      label: Text('price'.tr()),
                      numeric: true,
                    ),
                    DataColumn(
                      label: Text('total'.tr()),
                      numeric: true,
                    ),
                  ],
                  rows: returnData.products.map((product) {
                    return DataRow(
                      cells: [
                        DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 250),
                            child: Text(
                              product.productName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${product.quantity}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            numberFormatter.format(product.unitPrice),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        DataCell(
                          Text(
                            numberFormatter.format(product.totalPrice),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ] else ...[
              // No products message
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Sizes.paddingAll_20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 64,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(height: Sizes.height_16),
                    Text(
                      'noProductsInReturn'.tr(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: Sizes.height_8),
                    Text(
                      'noteOnlyReturnExplanation'.tr(),
                      style: theme.textTheme.bodyLarge?.copyWith(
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

  Widget _buildNotesSection(ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.note,
                  size: 28,
                  color: theme.primaryColor,
                ),
                SizedBox(width: Sizes.width_12),
                Text(
                  'returnNotes'.tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_20),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                returnData.notes!,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final bool isNegative;
  final bool isTotal;

  const _InfoItem(
    this.icon,
    this.label,
    this.value, {
    this.isNegative = false,
    this.isTotal = false,
  });
}
