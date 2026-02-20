import 'package:flutter/material.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/widgets/app_logo.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/sizes.dart';

class AuthScaffold extends StatelessWidget {
  final Widget child;
  final GlobalKey<FormState> formKey;
  final bool showBackButton;

  const AuthScaffold({
    super.key,
    required this.child,
    required this.formKey,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildGradientBackground(context),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(Sizes.paddingAll_24),
                child: SizedBox(
                  width: ResponsiveUtils.isLargeScreen(context)
                      ? Sizes.width_430
                      : null,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppLogo(size: Sizes.iconSize_80),
                      SizedBox(height: Sizes.height_24),
                      Text(
                        'welcomeMessage'.tr(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: Sizes.height_40),
                      Form(
                        key: formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showBackButton)
            Positioned(
              top: Sizes.height_40,
              left: Sizes.horizontal_16,
              right: Sizes.horizontal_16,
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                    icon: Icon(Icons.arrow_back,
                        color: Theme.of(context).colorScheme.onPrimary),
                    onPressed: () => navigateTo(AppPaths.login, forceGo: true)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGradientBackground(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
            Theme.of(context).colorScheme.surface,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.5, 0.5],
        ),
      ),
    );
  }
}
