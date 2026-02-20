import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared widgets for customer detail screen
/// Used by both mobile and desktop layouts
class CustomerDetailSharedWidgets {
  /// Build customer contact information section
  static Widget buildContactInfoCard(
      BuildContext context, ContactModel contact) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12)),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: colorScheme.primary),
                SizedBox(width: Sizes.width_10),
                Text(
                  'معلومات الاتصال',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Divider(height: Sizes.height_30),
            if (contact.phone.isNotEmpty)
              _buildContactItem(
                context,
                icon: Icons.phone,
                title: 'رقم الهاتف',
                value: contact.phone,
                onTap: () => _makePhoneCall(contact.phone),
              ),
          ],
        ),
      ),
    );
  }

  /// Build balance summary card
  static Widget buildBalanceSummaryCard(
    BuildContext context,
    ContactModel contact,
    VoidCallback onGenerateStatement,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final balanceColor = contact.hasDebit
        ? Colors.red
        : contact.balance == 0
            ? Colors.grey
            : Colors.green;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12)),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet,
                        color: colorScheme.primary),
                    SizedBox(width: Sizes.width_10),
                    Text(
                      'ملخص الحساب',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(Icons.description, color: colorScheme.primary),
                  onPressed: onGenerateStatement,
                  tooltip: 'إنشاء كشف حساب',
                ),
              ],
            ),
            Divider(height: Sizes.height_30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الرصيد الحالي:',
                  style: theme.textTheme.titleSmall,
                ),
                _buildBalanceDisplay(context, contact),
              ],
            ),
            SizedBox(height: Sizes.height_20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBalanceStatCard(
                  context,
                  title: 'إجمالي المبيعات',
                  // value: numberFormatter.format(contact.totalSales),
                  value: numberFormatter.format(100),
                  icon: Icons.shopping_cart,
                  color: colorScheme.primary,
                ),
                _buildBalanceStatCard(
                  context,
                  title: 'إجمالي المدفوعات',
                  // value: numberFormatter.format(contact.totalPayments),
                  value: numberFormatter.format(100),
                  icon: Icons.payments,
                  color: Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build customer orders list card
  static Widget buildOrdersCard(
    BuildContext context,
    ContactModel contact,
    ContactProvider contactProvider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // final orders = contactProvider.contactOrders;
    final orders = [];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_12)),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                TextButton.icon(
                  icon: Icon(Icons.add),
                  label: Text('إضافة معاملة'),
                  onPressed: () {
                    router.push('/order-form', extra: contact);
                  },
                ),
              ],
            ),
            Divider(height: Sizes.height_30),
            orders.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(Sizes.paddingAll_20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: Sizes.iconSize_50,
                            color: Colors.grey.shade400,
                          ),
                          SizedBox(height: Sizes.height_10),
                          Text(
                            'لا توجد معاملات لهذا الزبون',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: Sizes.height_10),
                          ElevatedButton.icon(
                            onPressed: () {
                              router.push('/order-form', extra: contact);
                            },
                            icon: Icon(Icons.add),
                            label: Text('إضافة معاملة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => Divider(),
                    itemBuilder: (context, index) {
                      return _buildOrderItem(context, orders[index]);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  /// Build a balance display widget with background color
  static Widget _buildBalanceDisplay(
      BuildContext context, ContactModel contact) {
    final theme = Theme.of(context);
    final balanceColor = contact.hasDebit
        ? Colors.red
        : contact.balance == 0
            ? Colors.grey.shade600
            : Colors.green;

    final balanceText = contact.hasDebit
        ? '${numberFormatter.format(contact.balance.abs())} (مدين)'
        : contact.balance == 0
            ? '${numberFormatter.format(contact.balance)} (متوازن)'
            : '${numberFormatter.format(contact.balance)} (دائن)';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: balanceColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        balanceText,
        style: theme.textTheme.titleMedium?.copyWith(
          color: balanceColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Build a small stat card for balance summary
  static Widget _buildBalanceStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        margin: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Build a contact information item with optional action
  static Widget _buildContactItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isClickable = onTap != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: theme.colorScheme.primary.withOpacity(0.7),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: isClickable ? theme.colorScheme.primary : null,
                      decoration: isClickable ? TextDecoration.underline : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isClickable)
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  /// Build an order item for the orders list
  static Widget _buildOrderItem(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateFormat = DateFormat('yyyy-MM-dd');

    // Determine if this is a sale or payment
    // final isSale = order.type == 'sale';
    // final isPayment = order.type == 'payment';
    final isSale = true;
    final isPayment = true;

    final icon = isSale
        ? Icons.shopping_cart
        : isPayment
            ? Icons.payments
            : Icons.receipt;

    final iconColor = isSale
        ? colorScheme.primary
        : isPayment
            ? Colors.green
            : Colors.orange;

    final title = isSale
        ? 'فاتورة بيع'
        : isPayment
            ? 'دفعة'
            : 'معاملة';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.1),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        '$title #${order.id}',
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        dateFormat.format(order.date),
        style: theme.textTheme.bodyMedium,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            // numberFormatter.format(order.total),
            numberFormatter.format(100),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isSale ? Colors.red : Colors.green,
            ),
          ),
        ],
      ),
      onTap: () {
        router.push(
          '/order-detail',
          extra: {
            'orderId': order.id,
            'contactId': order.contactId,
          },
        );
      },
    );
  }

  /// Launch phone call app
  static Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    await launchUrl(launchUri);
  }

  /// Launch email app
  static Future<void> _sendEmail(String email) async {
    final Uri launchUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    await launchUrl(launchUri);
  }
}
