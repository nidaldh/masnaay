import 'package:flutter/material.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/widgets/common/shimmer_loading_skeleton.dart';

/// A reusable loading state widget with shimmer skeletons.
///
/// This widget provides a consistent loading display across the app
/// with multiple shimmer skeleton cards in a column layout.
class LoadingStateWidget extends StatelessWidget {
  /// The list of skeleton heights to display
  final List<double> skeletonHeights;

  /// The spacing between skeleton items
  final double spacing;

  /// The padding around the entire loading state
  final EdgeInsets? padding;

  const LoadingStateWidget({
    super.key,
    this.skeletonHeights = const [100, 200, 120],
    this.spacing = 16.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPadding =
        ResponsiveUtils.getPaddingForScreenType(context).left;
    final effectivePadding = padding ?? EdgeInsets.all(defaultPadding);

    return Padding(
      padding: effectivePadding,
      child: Column(
        children: [
          for (int i = 0; i < skeletonHeights.length; i++) ...[
            ShimmerLoadingSkeleton(height: skeletonHeights[i]),
            if (i < skeletonHeights.length - 1) SizedBox(height: spacing),
          ],
        ],
      ),
    );
  }
}
