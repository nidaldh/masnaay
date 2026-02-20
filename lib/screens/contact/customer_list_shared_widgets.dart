import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';

/// Shared widgets for customer list screens
/// Used by both mobile and desktop layouts
class CustomerListSharedWidgets {
  /// Builds a tab bar that is used in both layouts
  static Widget buildTabBar(ThemeData theme, TabController tabController) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Sizes.radius_30),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor: theme.colorScheme.onSurface,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(Sizes.radius_30),
          color: theme.colorScheme.primary,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        tabs: const [
          Tab(text: 'الكل'),
          Tab(text: 'مديونية'),
          Tab(text: 'بدون مديونية'),
        ],
      ),
    );
  }

  /// Builds the search bar and info cards section
  static Widget buildSearchAndInfo(BuildContext context,
      TextEditingController searchController, VoidCallback onFilterChanged) {
    final theme = Theme.of(context);

    return Container(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'ابحث عن زبون...',
              prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_30),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: theme.colorScheme.surface,
              contentPadding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_10,
                horizontal: Sizes.paddingAll_16,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      icon:
                          Icon(Icons.clear, color: theme.colorScheme.onSurface),
                      onPressed: () {
                        searchController.clear();
                        onFilterChanged();
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              onFilterChanged();
            },
          ),
          SizedBox(height: Sizes.height_16),
        ],
      ),
    );
  }

  /// Builds a statistics item with icon, label and value
  static Widget buildStatItem(BuildContext context, IconData icon, String label,
      String value, Color color) {
    final isLargeScreen = ResponsiveUtils.isLargeScreen(context);
    final iconSize = isLargeScreen ? Sizes.iconSize_30 : Sizes.iconSize_25;
    final labelSize = isLargeScreen ? Sizes.textSize_14 : Sizes.textSize_12;
    final valueSize = isLargeScreen ? Sizes.textSize_16 : Sizes.textSize_14;

    return Column(
      children: [
        Icon(icon, color: color, size: iconSize),
        SizedBox(height: Sizes.height_5),
        Text(
          label,
          style: TextStyle(fontSize: labelSize, color: Colors.grey.shade600),
        ),
        SizedBox(height: Sizes.height_3),
        Text(
          value,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Builds a card-based list view for contacts (mobile optimized)
  static Widget buildContactsList(ThemeData theme, List<ContactModel> contacts,
      Future<void> Function() onRefresh) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_8),
        itemCount: contacts.length,
        itemBuilder: (context, index) {
          final contact = contacts[index];
          final hasDebt = contact.hasDebit;

          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Card(
                  margin: EdgeInsets.symmetric(
                    vertical: Sizes.paddingAll_8,
                    horizontal: Sizes.paddingAll_5,
                  ),
                  elevation: 2,
                  color: hasDebt
                      ? theme.cardColor.withAlpha(240)
                      : theme.cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                    side: hasDebt
                        ? BorderSide(
                            color: Colors.red.withOpacity(0.5), width: 1)
                        : BorderSide.none,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(Sizes.paddingAll_16),
                    title: Text(
                      contact.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: Sizes.paddingAll_8),
                      child: Text(
                        hasDebt
                            ? 'عليهم: ${numberFormatter.format(contact.balance.abs())}'
                            : contact.hasCredit
                                ? 'لهم: ${numberFormatter.format(contact.balance.abs())}'
                                : 'بدون مديونية',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: hasDebt ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        Icons.visibility,
                        color: theme.primaryColor,
                      ),
                      onPressed: () => navigateTo('/contact/${contact.id}'),
                      tooltip: 'عرض التفاصيل',
                    ),
                    onTap: () => navigateTo('/contact/${contact.id}'),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds data rows for both table types
  static List<DataRow> buildDataRows(
      ThemeData theme, List<ContactModel> contacts,
      {required bool isWideScreen}) {
    return contacts.map((contact) {
      final hasDebt = contact.hasDebit;
      final rowColor = hasDebt
          ? WidgetStateProperty.resolveWith(
              (states) => Colors.red.withAlpha(20),
            )
          : null;

      final textSize =
          isWideScreen ? theme.textTheme.bodyLarge : theme.textTheme.bodyMedium;
      final iconSize = isWideScreen ? Sizes.iconSize_25 : Sizes.iconSize_20;

      return DataRow(
        color: rowColor,
        cells: [
          DataCell(
            Text(
              contact.name,
              style: textSize?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          DataCell(
            Text(
              numberFormatter.format(contact.balance.abs()),
              style: textSize?.copyWith(
                color: hasDebt ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataCell(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.visibility,
                    size: iconSize,
                    color: theme.primaryColor,
                  ),
                  onPressed: () => navigateTo('/contact/${contact.id}'),
                  tooltip: 'عرض التفاصيل',
                ),
                if (isWideScreen)
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      size: iconSize,
                      color: Colors.orange,
                    ),
                    onPressed: () => navigateTo('/contact-form/${contact.id}'),
                    tooltip: 'تعديل',
                  ),
              ],
            ),
          ),
        ],
      );
    }).toList();
  }

  /// Builds the empty state display when no contacts are found
  static Widget buildEmptyState(
      ColorScheme colorScheme, TextEditingController searchController) {
    return Center(
      child: AnimationConfiguration.synchronized(
        duration: const Duration(milliseconds: 500),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_20),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_off_outlined,
                color: colorScheme.primary,
                size: Sizes.iconSize_90,
              ),
            ),
            SizedBox(height: Sizes.size_16),
            Text(
              'لم يتم العثور على زبائن',
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            SizedBox(height: Sizes.height_16),
            Text(
              searchController.text.isNotEmpty
                  ? 'جرب البحث بكلمة مختلفة أو أضف زبائن جديدة'
                  : 'أضف زبون جديدة لبدء القائمة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Sizes.textSize_14,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            SizedBox(height: Sizes.height_25),
            ElevatedButton.icon(
              onPressed: () async {
                final added = await navigateTo('/contact-form');
                if (added == true) {
                  // Would need a callback method if we want to refresh here
                }
              },
              icon: Icon(Icons.person_add),
              label: Text('إضافة زبون جديدة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the loading state display
  static Widget buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: Sizes.height_16),
          Text(
            'جاري تحميل زبائن...',
            style: TextStyle(
              fontSize: Sizes.textSize_16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
