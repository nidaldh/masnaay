// lib/widgets/auth/responsive_auth_container.dart
import 'package:flutter/material.dart';

class ResponsiveAuthContainer extends StatelessWidget {
  final Widget child;
  final double topPadding;

  const ResponsiveAuthContainer({
    super.key,
    required this.child,
    this.topPadding = 0.25,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isDesktop = screenWidth > 800;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: isDesktop ? 32 : 20,
      ),
      margin: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? screenWidth * 0.25
            : 16,
        vertical: isDesktop ? 16 : 0,
      ),
      constraints: BoxConstraints(
        maxWidth: isDesktop ? 600 : double.infinity,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}