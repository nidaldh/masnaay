import 'package:flutter/material.dart';
import 'package:mahaly/widgets/navigation/navigation_items.dart';
import 'package:mahaly/widgets/navigation/navigation_item_tile.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/logout_list_tile.dart';

class NavigationList extends StatelessWidget {
  final List<NavigationEntry> entries;
  final Map<String, bool> expandedStates;
  final void Function(String key)? onToggleExpand;
  final bool compactMode;
  final ThemeData theme;
  final List<Widget> extraWidgets;

  const NavigationList({
    super.key,
    required this.entries,
    required this.expandedStates,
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
              expandedStates[entry.key] ?? false,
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

  Widget _buildExpandableSection(
      BuildContext context, NavigationExpandable entry, bool isExpanded) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        color:
            isExpanded ? theme.primaryColor.withAlpha(4) : Colors.transparent,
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
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.primaryColor,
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
