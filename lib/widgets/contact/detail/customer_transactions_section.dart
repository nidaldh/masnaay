import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/screens/contact/customer_desktop_layout.dart'; // Needed for the internal call
import 'package:mahaly/utils/sizes.dart';

/// A dummy TickerProvider for use with TabController when we don't have a StatefulWidget
class _DummyTickerProvider extends TickerProvider {
  const _DummyTickerProvider();

  @override
  Ticker createTicker(TickerCallback onTick) =>
      Ticker(onTick, debugLabel: 'dummy');
}

class CustomerTransactionsSection extends StatelessWidget {
  final ContactModel contact;
  final List<OrderModel> orders;

  const CustomerTransactionsSection({
    super.key,
    required this.contact,
    required this.orders,
  });

  void _sort<T>(int columnIndex, bool ascending, List<ContactModel> contacts) {}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Create CustomerDesktopLayout instance with dummy controllers since we only need its table building functionality
    final customerDesktopLayout = CustomerDesktopLayout(
      searchController: TextEditingController(),
      tabController: TabController(length: 3, vsync: const _DummyTickerProvider()),
      onFilterChanged: () {},
      sortAscending: true,
      sortColumnIndex: 0,
      onSort: _sort,
    );

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table header
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_20,
              vertical: Sizes.paddingAll_16,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(Sizes.radius_12),
                topRight: Radius.circular(Sizes.radius_12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.receipt_long, color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'المعاملات',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Table content with orders and purchases
          Expanded(
            child: customerDesktopLayout.buildCustomerTransactionsTable(
              context, 
              contact.id.toString(),
            ),
          ),
        ],
      ),
    );
  }
}
