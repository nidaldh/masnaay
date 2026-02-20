import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

/// A reusable app logo widget that displays the app's logo image or icon
/// with customizable size and appearance.
class AppLogo extends StatelessWidget {
  /// The size of the logo container. This will be used for both width and height.
  final double? size;

  /// Whether to show the logo with a light background (for dark backgrounds)
  final bool isLight;

  /// Optional background color for the logo container
  final Color? backgroundColor;

  /// Optional border radius for the logo container
  final double? borderRadius;

  /// Optional shadow for the logo container
  final List<BoxShadow>? boxShadow;

  const AppLogo({
    super.key,
    this.size,
    this.isLight = true,
    this.backgroundColor,
    this.borderRadius,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size ?? Sizes.size_80,
      height: size ?? Sizes.size_80,
      decoration: BoxDecoration(
        color: backgroundColor ?? (isLight ? Colors.white24 : Colors.black12),
        shape: BoxShape.circle,
        boxShadow: boxShadow,
      ),
      child: ClipOval(
        child: Stack(
          children: [
            // App icon/logo image
            Image.asset(
              'assets/image/icon.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
            // Optional overlay for better contrast
            if (!isLight)
              Container(
                color: Colors.black.withOpacity(0.1),
              ),
          ],
        ),
      ),
    );
  }

  /// Creates a variant of the logo suitable for dark backgrounds
  AppLogo dark() => AppLogo(
        size: size,
        isLight: false,
        backgroundColor: backgroundColor,
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      );

  /// Creates a variant of the logo with a custom shadow
  AppLogo withShadow() => AppLogo(
        size: size,
        isLight: isLight,
        backgroundColor: backgroundColor,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      );

  /// Creates a variant of the logo with a custom background color
  AppLogo withBackgroundColor(Color color) => AppLogo(
        size: size,
        isLight: isLight,
        backgroundColor: color,
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      );
}
