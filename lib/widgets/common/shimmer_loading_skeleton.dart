import 'package:flutter/material.dart';

/// A reusable shimmer loading skeleton widget with customizable height.
///
/// This widget provides a consistent loading animation across the app
/// with a shimmer effect that moves across the skeleton.
class ShimmerLoadingSkeleton extends StatefulWidget {
  /// The height of the skeleton
  final double height;

  /// The border radius of the skeleton
  final double borderRadius;

  /// The color of the skeleton background
  final Color? backgroundColor;

  /// The color of the shimmer effect
  final Color? shimmerColor;

  const ShimmerLoadingSkeleton({
    super.key,
    required this.height,
    this.borderRadius = 15.0,
    this.backgroundColor,
    this.shimmerColor,
  });

  @override
  State<ShimmerLoadingSkeleton> createState() => _ShimmerLoadingSkeletonState();
}

class _ShimmerLoadingSkeletonState extends State<ShimmerLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = widget.backgroundColor ?? Colors.grey.shade200;
    final shimmerColor = widget.shimmerColor ?? Colors.grey.shade100;

    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1.0,
                child: Transform.translate(
                  offset: Offset(
                    _animation.value * MediaQuery.of(context).size.width,
                    0,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          backgroundColor,
                          shimmerColor,
                          backgroundColor,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
