import 'package:flutter/material.dart';
import 'package:mahaly/widgets/navigation_items.dart';
import 'package:mahaly/widgets/navigation_item_tile.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/logout_list_tile.dart';

class NavigationList extends StatelessWidget {
  final List<NavigationEntry> entries;
  final bool isReportsExpanded;
  final bool isOperationsExpanded;
  final void Function(String key)? onToggleExpand;
  final bool compactMode;
  final ThemeData theme;
  final List<Widget> extraWidgets;

  const NavigationList({
    super.key,
    required this.entries,
    required this.isReportsExpanded,
    required this.isOperationsExpanded,
    this.onToggleExpand,
    this.compactMode = false,
    required this.theme,
    this.extraWidgets = const [],
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      physics: const BouncingScrollPhysics(),
      children: [
        for (final entry in entries) ...[
          if (entry is NavigationExpandable)
            _buildExpandableSection(
              context,
              entry,
              entry.key == 'reports' ? isReportsExpanded : isOperationsExpanded,
            ),
          if (entry is NavigationItem)
            buildNavItem(
              context: context,
              icon: entry.icon,
              title: compactMode ? '' : entry.title,
              route: entry.route,
              color: entry.color,
              indent: entry.indent,
              theme: theme,
            ),
        ],
        ...extraWidgets,
        LogoutListTile(theme: theme),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_12,
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.13),
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
            padding: EdgeInsets.all(Sizes.paddingAll_8),
            child: Icon(
              icon,
              size: Sizes.iconSize_20,
              color: theme.primaryColor,
            ),
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
              fontSize: Sizes.textSize_16,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection(
      BuildContext context, NavigationExpandable entry, bool isExpanded) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        color: isExpanded
            ? theme.primaryColor.withOpacity(0.04)
            : Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => onToggleExpand?.call(entry.key),
            borderRadius: BorderRadius.circular(Sizes.radius_10),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingAll_16,
                vertical: Sizes.paddingAll_8,
              ),
              child: Row(
                children: [
                  Icon(
                    entry.icon,
                    size: Sizes.iconSize_20,
                    color: theme.primaryColor,
                  ),
                  SizedBox(width: Sizes.width_12),
                  Expanded(
                    child: Text(
                      entry.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.primaryColor,
                        fontSize: Sizes.textSize_15,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: theme.primaryColor,
                      size: Sizes.iconSize_22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: Column(
              children: [
                for (final child in entry.children)
                  buildNavItem(
                    context: context,
                    icon: child.icon,
                    title: compactMode ? '' : child.title,
                    route: child.route,
                    color: child.color,
                    indent: child.indent,
                    theme: theme,
                  ),
              ],
            ),
            secondChild: const SizedBox(height: 0),
            crossFadeState: isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
