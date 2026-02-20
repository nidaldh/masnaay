import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/order_model.dart';

/// Widget for sales report export functionality
class SalesExportOptions extends StatelessWidget {
  final SalesReportProvider provider;
  final List<OrderModel> orders;
  final VoidCallback? onExportPDF;
  final VoidCallback? onExportExcel;

  const SalesExportOptions({
    super.key,
    required this.provider,
    required this.orders,
    this.onExportPDF,
    this.onExportExcel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(context),
        SizedBox(height: Sizes.height_16),
        _buildExportButtons(context),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.file_download,
          color: Theme.of(context).colorScheme.primary,
        ),
        SizedBox(width: Sizes.width_8),
        Text(
          'exportOptions'.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildExportButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onExportPDF ?? () => _exportPDF(context),
            icon: Icon(Icons.picture_as_pdf),
            label: Text('exportToPDF'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16,
                vertical: Sizes.vertical_12,
              ),
            ),
          ),
        ),
        SizedBox(height: Sizes.height_12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onExportExcel ?? () => _exportExcel(context),
            icon: Icon(Icons.table_chart),
            label: Text('exportToExcel'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.horizontal_16,
                vertical: Sizes.vertical_12,
              ),
            ),
          ),
        ),
        SizedBox(height: Sizes.height_12),
        _buildExportInfo(context),
      ],
    );
  }

  Widget _buildExportInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: Sizes.iconSize_16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: Sizes.width_8),
              Text(
                'exportInfo'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'exportInfoDescription'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _exportPDF(BuildContext context) {
    // TODO: Implement PDF export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('pdfExportComingSoon'.tr()),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void _exportExcel(BuildContext context) {
    // TODO: Implement Excel export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('excelExportComingSoon'.tr()),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
