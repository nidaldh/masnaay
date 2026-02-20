import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/cash/cash_shared_components.dart';
import 'package:mahaly/screens/cash/cash_common_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart'; // Import DateDropdowns

class MobileCashLayout extends StatelessWidget {
  final bool isLoading;
  final List<CashTransaction> transactions;
  final double? totalCash;
  final double? income;
  final double? outcome;
  final String? errorMessage;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<DateTime?> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback onRefresh;
  final VoidCallback? onExportExcel; // Added for Excel export

  const MobileCashLayout({
    Key? key,
    required this.isLoading,
    required this.transactions,
    required this.totalCash,
    required this.income,
    required this.outcome,
    required this.errorMessage,
    required this.startDate,
    required this.endDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onRefresh,
    this.onExportExcel, // Added for Excel export
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isLoading) {
      return const CashLoadingWidget();
    }

    if (errorMessage != null) {
      return CashErrorWidget(
        errorMessage: errorMessage!,
        onRefresh: onRefresh,
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FinancialCard(
              title: 'cashier_income'.tr(),
              amount: income ?? 0,
              icon: Icons.trending_up,
              color: Colors.green,
              subtitle: 'cashier_income_subtitle'.tr(),
            ),
            SizedBox(height: Sizes.height_12),
            FinancialCard(
              title: 'cashier_outcome'.tr(),
              amount: outcome?.abs() ?? 0,
              icon: Icons.trending_down,
              color: Colors.red,
              subtitle: 'cashier_outcome_subtitle'.tr(),
            ),
            SizedBox(height: Sizes.height_12),
            FinancialCard(
              title: 'cashier_balance'.tr(),
              amount: totalCash ?? 0,
              icon: Icons.account_balance_wallet,
              color: theme.primaryColor,
              subtitle: 'cashier_balance_subtitle'.tr(),
              isHighlighted: true,
            ),
            SizedBox(height: Sizes.height_20),

            // Filter section
            Card(
              elevation: Sizes.elevation_3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_12),
              ),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(Sizes.paddingAll_10),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                          child: Icon(
                            Icons.filter_alt,
                            color: theme.primaryColor,
                            size: Sizes.iconSize_20,
                          ),
                        ),
                        SizedBox(width: Sizes.width_12),
                        Text(
                          'filter_results'.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Sizes.height_16),
                    DateDropdowns(
                      title: 'start_date'.tr(),
                      selectedDate: startDate,
                      onDateChanged: onStartDateChanged,
                    ),
                    SizedBox(height: Sizes.height_16),
                    DateDropdowns(
                      title: 'end_date'.tr(),
                      selectedDate: endDate,
                      onDateChanged: onEndDateChanged,
                    ),
                    SizedBox(height: Sizes.height_16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('refresh').tr(),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, Sizes.height_50),
                          elevation: Sizes.elevation_3,
                          padding: EdgeInsets.symmetric(
                            vertical: Sizes.paddingAll_12,
                          ),
                        ),
                        onPressed: onRefresh,
                      ),
                    ),
                    if (onExportExcel != null && transactions.isNotEmpty) ...[
                      SizedBox(height: Sizes.height_12),
                      Center(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.download_for_offline_outlined),
                          label: const Text('export_excel')
                              .tr(), // Assuming translation key
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, Sizes.height_50),
                            elevation: Sizes.elevation_3,
                            backgroundColor: theme.colorScheme
                                .secondary, // Or another distinct color
                            foregroundColor: theme.colorScheme.onSecondary,
                            padding: EdgeInsets.symmetric(
                              vertical: Sizes.paddingAll_12,
                            ),
                          ),
                          onPressed: onExportExcel,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: Sizes.height_20),

            // Transactions section
            if (transactions.isEmpty)
              const EmptyTransactionsView()
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_8,
                      vertical: Sizes.paddingAll_4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          color: theme.primaryColor,
                          size: Sizes.iconSize_20,
                        ),
                        SizedBox(width: Sizes.width_8),
                        Text(
                          'cashier_transactions'.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: Sizes.width_8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: Sizes.paddingAll_8,
                            vertical: Sizes.paddingAll_4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(Sizes.radius_30),
                          ),
                          child: Text(
                            '${transactions.length}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: Sizes.height_12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      return TransactionItem(
                        transaction: transactions[index],
                      );
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
