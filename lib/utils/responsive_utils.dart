import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// A utility class for implementing responsive layouts in the app.
///
/// USAGE GUIDE:
///
/// 1. Basic Screen Size Detection:
///    ```dart
///    if (ResponsiveUtils.isLargeScreen(context)) {
///      // Use desktop/tablet layout
///    } else {
///      // Use mobile layout
///    }
///    ```
///
/// 2. Using ResponsiveBuilder Widget:
///    ```dart
///    ResponsiveBuilder(
///      mobileBuilder: (context) => SingleColumnLayout(),
///      desktopBuilder: (context) => TwoColumnLayout(),
///    )
///    ```
///
/// 3. Automatic Row/Column Conversion:
///    ```dart
///    ResponsiveRowColumn(
///      children: [
///        Image(...),
///        Text(...),
///      ],
///      // Will be row on desktop, column on mobile
///    )
///    ```
///
/// 4. Getting Screen-Specific Values:
///    ```dart
///    final padding = ResponsiveUtils.getPaddingForScreenType(context);
///    final containerWidth = ResponsiveUtils.getContainerWidth(context);
///
///    // Or use the generic method:
///    final columns = ResponsiveUtils.getValueForScreenType(
///      context: context,
///      mobile: 1,    // Use 1 column on mobile
///      desktop: 3,   // Use 3 columns on desktop/tablet
///    );
///    ```
///
/// SCREEN SIZE DEFINITIONS:
/// - Large screens (≥800px): Desktop & tablets (landscape)
/// - Small screens (<800px): Mobile phones & small tablets

/// Standard breakpoints for responsive layouts
class ScreenBreakpoints {
  /// Large screens (desktops, large tablets) - 800px and up
  static const double large = 800;

  /// Small screens (phones, small tablets) - below 800px
  static const double small = 600;

  /// Extra small screens (phones) - for compact layouts
  static const double extraSmall = 400;
}

/// Responsive utilities to help adapt UI for different screen sizes
class ResponsiveUtils {
  /// Check if the current screen is a large screen (tablet or desktop)
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width > ScreenBreakpoints.large;
  }

  /// Check if the current screen is a small screen (phones, small tablets)
  static bool isSmallScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width > ScreenBreakpoints.extraSmall &&
        width <= ScreenBreakpoints.large;
  }

  /// Check if the current screen is an extra small screen (phone)
  static bool isExtraSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width <= ScreenBreakpoints.extraSmall;
  }

  /// Check if the current screen is mobile (below large breakpoint)
  static bool isMobileScreen(BuildContext context) {
    return !isLargeScreen(context);
  }

  /// Check if the screen is tablet/desktop (alias for isLargeScreen)
  static bool isDesktopOrTabletScreen(BuildContext context) {
    return isLargeScreen(context);
  }

  /// Get an appropriate value based on screen size (simplified to mobile vs desktop/tablet)
  static T getValueForScreenType<T>({
    required BuildContext context,
    required T mobile,
    required T desktop,
  }) {
    if (isLargeScreen(context)) {
      return desktop;
    } else {
      return mobile;
    }
  }

  /// Get appropriate padding based on screen size
  static EdgeInsets getPaddingForScreenType(BuildContext context) {
    if (isLargeScreen(context)) {
      return EdgeInsets.all(Sizes.paddingAll_20);
    } else if (isSmallScreen(context)) {
      return EdgeInsets.all(Sizes.paddingAll_16);
    } else {
      return EdgeInsets.all(Sizes.paddingAll_12);
    }
  }

  /// Get appropriate width for containers based on screen size
  static double getContainerWidth(BuildContext context, {double? customWidth}) {
    if (customWidth != null) return customWidth;

    if (isLargeScreen(context)) {
      return Sizes.width_350;
    } else {
      // For mobile, use almost full width
      return MediaQuery.of(context).size.width * 0.9;
    }
  }

  /// Get appropriate font size scaling factor
  static double getFontScaleFactor(BuildContext context) {
    if (isLargeScreen(context)) {
      return 1.1;
    } else if (isSmallScreen(context)) {
      return 0.9;
    } else {
      return 0.8;
    }
  }

  /// Determine if compact layout should be used
  static bool shouldUseCompactLayout(BuildContext context) {
    return MediaQuery.of(context).size.width < ScreenBreakpoints.small;
  }
}

/// A widget that builds different layouts for mobile vs desktop/tablet screens
class ResponsiveBuilder extends StatelessWidget {
  /// Builder for mobile screens
  final Widget Function(BuildContext context) mobileBuilder;

  /// Builder for desktop/tablet screens
  final Widget Function(BuildContext context) desktopBuilder;

  const ResponsiveBuilder({
    super.key,
    required this.mobileBuilder,
    required this.desktopBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveUtils.isLargeScreen(context)) {
      return desktopBuilder(context);
    } else {
      return mobileBuilder(context);
    }
  }
}

/// A row that converts to column on small screens
class ResponsiveRowColumn extends StatelessWidget {
  /// The children to display
  final List<Widget> children;

  /// Spacing between items
  final double spacing;

  /// Row/Column main axis alignment
  final MainAxisAlignment mainAxisAlignment;

  /// Row/Column cross axis alignment
  final CrossAxisAlignment crossAxisAlignment;

  const ResponsiveRowColumn({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    if (ResponsiveUtils.isMobileScreen(context)) {
      // Use Column for mobile screens
      return Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _addSpacingColumn(),
      );
    } else {
      // Use Row for larger screens
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: _addSpacingRow(),
      );
    }
  }

  /// Add spacing between column items
  List<Widget> _addSpacingColumn() {
    final spacedChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);

      // Add spacing except after the last item
      if (i < children.length - 1) {
        spacedChildren.add(SizedBox(height: spacing));
      }
    }
    return spacedChildren;
  }

  /// Add spacing between row items
  List<Widget> _addSpacingRow() {
    final spacedChildren = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      spacedChildren.add(children[i]);

      // Add spacing except after the last item
      if (i < children.length - 1) {
        spacedChildren.add(SizedBox(width: spacing));
      }
    }
    return spacedChildren;
  }
}
