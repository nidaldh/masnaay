import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/customer_statement/customer_statement_response.dart';
import 'package:mahaly/models/customer_statement/transaction_models.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:easy_localization/easy_localization.dart'; // Import easy_localization
import 'package:mahaly/utils/sizes.dart';

class CustomerStatementView extends StatelessWidget {
  final CustomerStatementResponse statementResponse;

  const CustomerStatementView({super.key, required this.statementResponse});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double runningBalance = 0;
    double totalDebit = 0.0;
    double totalCredit = 0.0;

    final sortedTransactions =
        List<TransactionBase>.from(statementResponse.transactions)
          ..sort((a, b) => a.date.compareTo(b.date));

    int entryNumber = 1;

    // Calculate totals by iterating once
    for (final transaction in sortedTransactions) {
      if (transaction.balanceEffect > 0) {
        totalDebit += transaction.balanceEffect.abs();
      }
      if (transaction.balanceEffect < 0) {
        totalCredit += transaction.balanceEffect.abs();
      }
    }

    double calculatedFinalBalance = totalDebit - totalCredit;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("transactions_list".tr(),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: Sizes.height_8),
            LayoutBuilder(builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: DataTable(
                    columnSpacing: Sizes.paddingAll_12,
                    // Adjusted for more columns
                    horizontalMargin: Sizes.paddingAll_8,
                    headingRowHeight: 48.0,
                    dataRowMinHeight:
                        40.0, // Reduced to ensure it's always less than max
                    dataRowMaxHeight: math.max(48.0, Sizes.height_56),
                    // Ensure max is always >= min
                    border: TableBorder.all(
                      color: theme.colorScheme.outline.withAlpha(50),
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                    ),
                    columns: [
                      DataColumn(
                          label: Text("statementHeaderEntryNumber".tr(),
                              style: theme.textTheme.labelSmall)),
                      DataColumn(
                          label: Text("statementHeaderDate".tr(),
                              style: theme.textTheme.labelSmall)),
                      DataColumn(
                          label: Text("statementHeaderDocNumber".tr(),
                              style: theme
                                  .textTheme.labelSmall)), // Excel: رقم السند
                      DataColumn(
                          label: Text("statementHeaderDocType".tr(),
                              style: theme
                                  .textTheme.labelSmall)), // Excel: نوع السند
                      DataColumn(
                          label: Text("statementHeaderCurrency".tr(),
                              style: theme.textTheme
                                  .labelSmall)), // New Column from Excel
                      DataColumn(
                          label: Text("statementHeaderDebit".tr(),
                              style: theme.textTheme.labelSmall)),
                      DataColumn(
                          label: Text("statementHeaderCredit".tr(),
                              style: theme.textTheme.labelSmall)),
                      DataColumn(
                          label: Text("statementHeaderBalance".tr(),
                              style: theme.textTheme.labelSmall)),
                      DataColumn(
                          label: Text("statementHeaderNotes".tr(),
                              style: theme
                                  .textTheme.labelSmall)), // Excel: ملاحظات
                    ],
                    rows: [
                      ...sortedTransactions.map((transaction) {
                        double balanceEffect =
                            transaction.balanceEffect.toDouble();
                        String debitAmount = "";
                        String creditAmount = "";

                        if (balanceEffect > 0) {
                          debitAmount =
                              heNumberFormatter.format(balanceEffect.abs());
                        } else if (balanceEffect < 0) {
                          creditAmount =
                              heNumberFormatter.format(balanceEffect.abs());
                        }
                        runningBalance += balanceEffect;

                        final String? actionPath = transaction.type ==
                                TransactionType.order
                            ? AppPaths.order
                                .replaceFirst(':id', transaction.id.toString())
                            : transaction.type == TransactionType.purchase
                                ? AppPaths.vendorPurchase
                                    .replaceFirst(':vendorId',
                                        statementResponse.contact.id.toString())
                                    .replaceFirst(':purchaseId',
                                        transaction.id.toString())
                                : null;

                        final row = DataRow(
                          cells: [
                            DataCell(InkWell(
                              onTap: () {
                                if (actionPath != null) {
                                  navigateTo(actionPath);
                                }
                              },
                              child: Text((entryNumber++).toString(),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: actionPath != null
                                        ? theme.colorScheme.primary
                                        : null,
                                    fontWeight: FontWeight.bold,
                                  )),
                            )),
                            DataCell(Text(
                                dateFormatter.format(transaction.date),
                                style: theme.textTheme.bodySmall)),
                            DataCell(Text(transaction.reference,
                                style: theme.textTheme.bodySmall)),
                            // Corrected: transaction.reference is not nullable
                            DataCell(Text(
                                ContactStatementService.getTransactionTypeText(
                                    transaction.type),
                                style: theme.textTheme.bodySmall)),
                            // Corrected: No .tr() as method returns localized string
                            DataCell(Text("statementCurrencyDefault".tr(),
                                style: theme.textTheme.bodySmall)),
                            // New Cell: Currency
                            DataCell(Text(debitAmount,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: balanceEffect > 0
                                        ? Colors.red
                                        : null))),
                            DataCell(Text(creditAmount,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: balanceEffect < 0
                                        ? Colors.green
                                        : null))),
                            DataCell(Text(
                                heNumberFormatter.format(runningBalance),
                                style: theme.textTheme.bodySmall)),
                            DataCell(Text(transaction.notes ?? '-',
                                style: theme.textTheme.bodySmall)),
                            // Notes column
                          ],
                        );
                        return row;
                      }),
                      // Add the totals row here
                      DataRow(
                        cells: [
                          DataCell(Text('')), // Entry #
                          DataCell(Text('')), // Date
                          DataCell(Text('')), // Doc #
                          DataCell(Text('')), // Doc Type
                          DataCell(Text('')), // Currency
                          DataCell(Text(heNumberFormatter.format(totalDebit),
                              style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold))), // Debit
                          DataCell(Text(heNumberFormatter.format(totalCredit),
                              style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold))), // Credit
                          DataCell(Text(
                              heNumberFormatter.format(calculatedFinalBalance),
                              style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold))), // Balance
                          DataCell(Text("statementTotal".tr(),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
