import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/contact/detail/contact_balance_badge.dart';
import 'package:mahaly/widgets/contact/detail/contact_header_stats_row_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';

class ContactDetailBaseMobileLayout extends StatefulWidget {
  final ContactModel contact;
  final Future<void> Function() onRefresh;
  final Widget headerDetails;
  final Widget transactionsTabContent;
  final Widget paymentsTabContent;
  final List<Tab>? customTabs;

  const ContactDetailBaseMobileLayout({
    super.key,
    required this.contact,
    required this.onRefresh,
    required this.headerDetails,
    required this.transactionsTabContent,
    required this.paymentsTabContent,
    this.customTabs,
  });

  @override
  State<ContactDetailBaseMobileLayout> createState() =>
      _ContactDetailBaseMobileLayoutState();
}

class _ContactDetailBaseMobileLayoutState
    extends State<ContactDetailBaseMobileLayout> with TickerProviderStateMixin {
  late TabController _tabController;

  bool get _isCustomer => widget.contact.type == 'customer';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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

    return Column(
      children: [
        // Profile header
        Container(
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (contact.phone.isNotEmpty) ...[
                    SizedBox(height: 4),
                    InkWell(
                      onTap: () {
                        launchUrl(Uri.parse('tel:${contact.phone}'));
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
                  SizedBox(height: Sizes.height_8),
                  widget.headerDetails,
                  // This now receives the ContactHeaderStatsRowWidget
                  SizedBox(height: Sizes.height_8),
                  // Added space after stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'current_debt'.tr(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.grey.shade700,
                        ),
                      ),
                      ContactBalanceBadge(contact: contact),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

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
                  Tab(text: 'transactions'.tr()),
                  Tab(text: 'payments'.tr()),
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
            ],
          ),
        ),
      ],
    );
  }
}
