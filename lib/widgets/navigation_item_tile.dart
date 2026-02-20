import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/sizes.dart';

class NavigationItemTile extends StatefulWidget {
  final BuildContext context;
  final IconData icon;
  final String title;
  final String? route;
  final Color? color;
  final bool indent;
  final ThemeData theme;
  final bool selected;

  const NavigationItemTile({
    super.key,
    required this.context,
    required this.icon,
    required this.title,
    this.route,
    this.color,
    this.indent = false,
    required this.theme,
    this.selected = false,
  });

  @override
  State<NavigationItemTile> createState() => _NavigationItemTileState();
}

class _NavigationItemTileState extends State<NavigationItemTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = _isHovered
        ? widget.theme.primaryColor.withOpacity(0.07)
        : Colors.transparent;
    final indicatorColor = widget.theme.primaryColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(Sizes.radius_12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(Sizes.radius_12),
            splashColor: indicatorColor.withOpacity(0.10),
            highlightColor: indicatorColor.withOpacity(0.05),
            onTap: () {
              if (widget.route != null) {
                navigateTo(widget.route!);
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: Sizes.paddingAll_5,
                horizontal:
                    widget.indent ? Sizes.paddingAll_20 : Sizes.paddingAll_12,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: Sizes.size_30,
                    margin: EdgeInsets.only(right: Sizes.paddingAll_10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                  ),
                  SizedBox(width: Sizes.width_12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: widget.theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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

Widget buildNavItem({
  required BuildContext context,
  required IconData icon,
  required String title,
  String? route,
  Color? color,
  bool indent = false,
  required ThemeData theme,
  void Function(String route)? onRouteChange,
  bool selected = false,
}) {
  return NavigationItemTile(
    context: context,
    icon: icon,
    title: title,
    route: route,
    color: color,
    indent: indent,
    theme: theme,
    selected: selected,
  );
}
