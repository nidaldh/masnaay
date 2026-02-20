import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_preset_row.dart';
import 'package:mahaly/screens/reports/sales_report/widgets/sales_date_range_selector.dart';

/// Widget for sales report filtering functionality
class SalesFilterPanel extends StatefulWidget {
  final SalesReportProvider provider;
  final VoidCallback? onApplyFilter;

  const SalesFilterPanel({
    super.key,
    required this.provider,
    this.onApplyFilter,
  });

  @override
  State<SalesFilterPanel> createState() => _SalesFilterPanelState();
}

class _SalesFilterPanelState extends State<SalesFilterPanel> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateRangeFilter(context),
        SizedBox(height: Sizes.height_12),
        _buildDatePresetFilters(context),
        SizedBox(height: Sizes.height_12),
        _buildApplyFilterButton(context),
      ],
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    return SalesDateRangeSelector(
      startDate: widget.provider.startDate,
      endDate: widget.provider.endDate,
      onStartDateChanged: (date) {
        if (date != null) {
          final endDate = widget.provider.endDate ?? date;
          widget.provider
              .setDateRange(DateTimeRange(start: date, end: endDate));
          // Don't auto-fetch, let user click apply button
        }
      },
      onEndDateChanged: (date) {
        if (date != null) {
          final startDate = widget.provider.startDate ?? date;
          widget.provider
              .setDateRange(DateTimeRange(start: startDate, end: date));
          // Don't auto-fetch, let user click apply button
        }
      },
    );
  }

  Widget _buildDatePresetFilters(BuildContext context) {
    return DatePresetRow(
      onDateRangeSelected: (dateRange) {
        widget.provider.setDateRange(dateRange);
        // Don't auto-fetch, let user click apply button
        // Pagination will be reset automatically when filters change
      },
      showLast90Days: true,
      showThisYear: true,
    );
  }

  Widget _buildApplyFilterButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: widget.onApplyFilter ??
            () {
              widget.provider.fetchOrders();
              // Pagination will be reset automatically when filters change
            },
        icon: Icon(Icons.filter_alt),
        label: Text('applyFilter'.tr()),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.horizontal_16,
            vertical: Sizes.vertical_12,
          ),
        ),
      ),
    );
  }
}
