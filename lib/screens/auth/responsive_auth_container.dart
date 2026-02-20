import 'package:flutter/material.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/app_logo.dart';

class ResponsiveAuthContainer extends StatelessWidget {
  final Widget formContent;
  final Widget? sideContent;

  const ResponsiveAuthContainer({
    super.key,
    required this.formContent,
    this.sideContent,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileBuilder: (context) => _buildMobileLayout(context),
      desktopBuilder: (context) => _buildDesktopLayout(context),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Container(
            width: ResponsiveUtils.getContainerWidth(context),
            margin: ResponsiveUtils.getPaddingForScreenType(context),
            padding: EdgeInsets.all(Sizes.paddingAll_20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade400,
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, Sizes.offset_2),
                ),
              ],
            ),
            child: formContent,
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            margin: EdgeInsets.all(Sizes.paddingAll_32),
            child: sideContent ?? const SizedBox(),
          ),
        ),
        Expanded(
          child: Container(
            width: ResponsiveUtils.getContainerWidth(context),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade400,
                  blurRadius: Sizes.blurRadius_10,
                  offset: Offset(0, Sizes.offset_2),
                ),
              ],
            ),
            child: formContent,
          ),
        ),
      ],
    );
  }
}
