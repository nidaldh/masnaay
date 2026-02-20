import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ContactDetailBaseMobileLayout extends StatefulWidget {
  final ContactModel contact;
  final Future<void> Function() onRefresh;
  final Widget headerDetails;
  final List<Widget> actionButtons;
  final Widget transactionsTabContent;
  final Widget paymentsTabContent;
  final Widget informationTabContent;
  final List<Tab>? customTabs;

  const ContactDetailBaseMobileLayout({
    super.key,
    required this.contact,
    required this.onRefresh,
    required this.headerDetails,
    required this.actionButtons,
    required this.transactionsTabContent,
    required this.paymentsTabContent,
    required this.informationTabContent,
    this.customTabs,
  });

  @override
  State<ContactDetailBaseMobileLayout> createState() =>
      _ContactDetailBaseMobileLayoutState();
}

class _ContactDetailBaseMobileLayoutState
    extends State<ContactDetailBaseMobileLayout> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final contact = widget.contact;
    final hasDebt = contact.hasDebit;
    final balanceColor = hasDebt ? Colors.red : Colors.green;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: Column(
        children: [
          // Profile header
          Container(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            decoration: BoxDecoration(
              color: theme.cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Contact avatar and info
                Row(
                  children: [
                    // Avatar with debt status indication
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: hasDebt
                              ? Colors.red.withOpacity(0.3)
                              : colorScheme.primary.withOpacity(0.3),
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: hasDebt
                            ? Colors.red.withOpacity(0.1)
                            : colorScheme.primary.withOpacity(0.1),
                        child: Text(
                          contact.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: hasDebt ? Colors.red : colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Sizes.width_16),

                    // Contact info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (contact.phone.isNotEmpty) ...[
                            SizedBox(height: 4),
                            InkWell(
                              onTap: () {
                                // Handle phone call
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.phone,
                                    size: 16,
                                    color: colorScheme.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    contact.phone,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Status badge
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: balanceColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: balanceColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        hasDebt ? 'مدين' : 'دائن',
                        style: TextStyle(
                          color: balanceColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: Sizes.height_16),

                // Balance summary
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  decoration: BoxDecoration(
                    color: balanceColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(Sizes.radius_12),
                    border: Border.all(color: balanceColor.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      // Current balance
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'الرصيد الحالي:',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                          ),
                          Text(
                            numberFormatter.format(contact.balance.abs()),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: balanceColor,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Sizes.height_12),
                      widget.headerDetails,
                    ],
                  ),
                ),

                SizedBox(height: Sizes.height_12),

                // Quick action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: widget.actionButtons,
                ),
              ],
            ),
          ),

          // Tab bar for different sections
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 2,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: colorScheme.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: colorScheme.primary,
              tabs: widget.customTabs ??
                  [
                    Tab(
                      icon: Icon(Icons.receipt_long),
                      text: 'المعاملات',
                    ),
                    Tab(
                      icon: Icon(Icons.payments),
                      text: 'المدفوعات',
                    ),
                    Tab(
                      icon: Icon(Icons.info_outline),
                      text: 'المعلومات',
                    ),
                  ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                widget.transactionsTabContent,
                widget.paymentsTabContent,
                widget.informationTabContent,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
