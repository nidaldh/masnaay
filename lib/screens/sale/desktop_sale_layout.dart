import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:mahaly/widgets/sales/desktop/product_list_section.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/widgets/sales/desktop/transaction_rail.dart';
import 'package:mahaly/widgets/sales/sales_manual_entry_fields.dart';
import 'package:mahaly/widgets/sales/sales_type_toggle.dart';
import 'package:mahaly/widgets/sales/desktop/date_section_card.dart';
import 'package:mahaly/widgets/sales/desktop/customer_info_section.dart';
import 'package:easy_localization/easy_localization.dart';

class DesktopSaleLayout extends StatefulWidget {
  final TextEditingController searchController;
  final List invoiceAttributes;
  final MobileScannerController cameraController;
  final dynamic orderId;

  const DesktopSaleLayout({
    super.key,
    required this.searchController,
    required this.invoiceAttributes,
    required this.cameraController,
    this.orderId,
  });

  @override
  State<DesktopSaleLayout> createState() => _DesktopSaleLayoutState();
}

class _DesktopSaleLayoutState extends State<DesktopSaleLayout> {
  PaymentState paymentState = PaymentState.fullyPaid;
  late final SalesProvider salesProvider;
  bool isManualEntryMode = false;

  // View Options
  bool isGridView = true;
  int gridCrossAxisCount = 6;

  @override
  void initState() {
    super.initState();
    salesProvider = Provider.of<SalesProvider>(context, listen: false);
    // Initialize mode based on existing data if any
    isManualEntryMode = !salesProvider.hasProducts &&
        (salesProvider.noteController.text.isNotEmpty ||
            salesProvider.totalController.text.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Column: Input Area (65%)
        Expanded(
          flex: 65,
          child: Column(
            children: [
              // Top Bar with Toggle
              _buildLeftTopBar(theme),

              // Main Content (Products or Manual Form)
              Expanded(
                child: isManualEntryMode
                    ? _buildManualEntryForm(theme)
                    : _buildProductSection(),
              ),
            ],
          ),
        ),

        // Right Column: Transaction Rail (35%)
        Expanded(
          flex: 35,
          child: TransactionRail(
            orderId: widget.orderId,
            onCustomerSelected: () => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildLeftTopBar(ThemeData theme) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.horizontal_16,
        vertical: Sizes.paddingAll_12,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor.withAlpha(50),
          ),
        ),
      ),
      child: Row(
        children: [
          // Mode Toggle
          SegmentedButton<bool>(
            segments: [
              ButtonSegment<bool>(
                value: false,
                icon: const Icon(Icons.grid_view),
                label: Text('products'.tr()),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: const Icon(Icons.edit_note),
                label: Text('manualEntry'.tr()),
              ),
            ],
            selected: {isManualEntryMode},
            onSelectionChanged: (Set<bool> newSelection) {
              setState(() {
                isManualEntryMode = newSelection.first;
                // Sync with provider if needed
                if (salesProvider.hasProducts == isManualEntryMode) {
                  salesProvider.toggleHasProducts(isManualEntryMode);
                }
              });
            },
            showSelectedIcon: false,
          ),

          if (!isManualEntryMode) ...[
            SizedBox(width: Sizes.width_24),
            Container(
              height: 32,
              width: 1,
              color: theme.dividerColor,
            ),
            SizedBox(width: Sizes.width_24),

            // List/Grid Toggle
            IconButton(
              onPressed: () => setState(() => isGridView = false),
              icon: Icon(Icons.list,
                  color: !isGridView
                      ? theme.colorScheme.primary
                      : theme.iconTheme.color),
              tooltip: 'List View',
            ),
            IconButton(
              onPressed: () => setState(() => isGridView = true),
              icon: Icon(Icons.grid_view,
                  color: isGridView
                      ? theme.colorScheme.primary
                      : theme.iconTheme.color),
              tooltip: 'Grid View',
            ),

            if (isGridView) ...[
              SizedBox(width: Sizes.width_16),
              // Grid Count Selector
              Text('Columns:', style: theme.textTheme.bodySmall),
              SizedBox(width: Sizes.width_8),
              DropdownButton<int>(
                value: gridCrossAxisCount,
                items: [2, 3, 4, 5, 6].map((count) {
                  return DropdownMenuItem(
                    value: count,
                    child: Text(count.toString()),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => gridCrossAxisCount = val);
                },
                underline: const SizedBox.shrink(),
                style: theme.textTheme.bodyMedium,
                icon: const Icon(Icons.arrow_drop_down),
              ),
            ],
          ],

          // const Spacer(),
          // Maybe some more actions here like Clear Cart or Scan?
          // Spacer(),
          Expanded(
            child: CustomerInfoSection(
              provider: salesProvider,
              onCustomerSelected: () => setState(() {}),
              orderId: widget.orderId,
            ),
          ),
          Expanded(
            child: DateSectionCard(
              selectedDate: salesProvider.selectedDate,
              onDateChanged: (_) {
                salesProvider.setSelectedDate(_);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSection() {
    return Consumer<SalesProvider>(
      builder: (context, provider, _) {
        return ProductListSection(
          searchController: widget.searchController,
          invoiceAttributes: widget.invoiceAttributes,
          provider: provider,
          isGridView: isGridView,
          gridCrossAxisCount: gridCrossAxisCount,
        );
      },
    );
  }

  Widget _buildManualEntryForm(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.edit_note, color: theme.colorScheme.primary),
                      SizedBox(width: Sizes.width_8),
                      Text(
                        'manualEntryDetails'.tr(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_24),
                  SalesTypeToggle(provider: salesProvider),
                  SizedBox(height: Sizes.height_16),
                  SalesManualEntryFields(
                    provider: salesProvider,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
