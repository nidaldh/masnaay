import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/const/router.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/widgets/common/offline_indicator.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/services/offline_service.dart';

class BaseScreen extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget> actions;
  final List<Widget> floatingActionButtons;
  final Widget? drawer;
  final bool paddingTop;
  final bool paddingBottom;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;
  final bool showHomeButton;

  const BaseScreen({
    this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButtons = const [],
    this.paddingTop = false,
    this.paddingBottom = false,
    this.drawer,
    super.key,
    this.scaffoldMessengerKey,
    this.showHomeButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = ResponsiveUtils.isLargeScreen(context);
    final padding = ResponsiveUtils.getPaddingForScreenType(context);
    final theme = Theme.of(context);

    return SelectionArea(
      child: Scaffold(
        key: scaffoldMessengerKey,
        appBar: AppBar(
          title: title != null
              ? Text(title!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ))
              : null,
          backgroundColor: isLargeScreen ? null : Colors.blueGrey,
          actions: [
            ...actions,
            if (showHomeButton)
              kIsWeb && !GoRouter.of(context).canPop()
                  ? IconButton(
                      onPressed: () => navigateTo('/'),
                      icon: const Icon(Icons.home))
                  : Container(),
          ],
          centerTitle: !isLargeScreen,
          toolbarHeight: ResponsiveUtils.getValueForScreenType(
            context: context,
            mobile: kToolbarHeight,
            desktop: kToolbarHeight * 1.2,
          ),
        ),
        drawer: drawer,
        body: Padding(
          padding: EdgeInsets.only(
            top: paddingTop ? padding.top : 0,
            left: padding.left,
            right: padding.right,
            bottom: paddingBottom ? padding.bottom : 0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Conditionally show OfflineIndicator based on feature flags
              Consumer<OfflineService>(
                builder: (context, offlineService, _) {
                  // Don't show indicator if offline features are disabled
                  if (!OfflineFeatureHelper.shouldShowOfflineIndicators()) {
                    return const SizedBox.shrink();
                  }

                  final showIndicator =
                      !offlineService.connectivityService.isConnected ||
                          offlineService.isSyncing;
                  if (!showIndicator) return const SizedBox.shrink();
                  return Column(
                    children: [
                      OfflineIndicator(
                        offlineService: offlineService,
                        syncProgress: null, // Optionally pass progress
                        lastSync: null, // Optionally pass last sync time
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),
              Expanded(child: body),
            ],
          ),
        ),
        floatingActionButton: floatingActionButtons.isEmpty
            ? null
            : ResponsiveUtils.shouldUseCompactLayout(context)
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: floatingActionButtons,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: floatingActionButtons
                        .map((button) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: button,
                            ))
                        .toList(),
                  ),
        floatingActionButtonLocation:
            ResponsiveUtils.shouldUseCompactLayout(context)
                ? FloatingActionButtonLocation.endFloat
                : FloatingActionButtonLocation.endDocked,
      ),
    );
  }
}
