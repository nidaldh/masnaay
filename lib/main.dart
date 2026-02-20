import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/controllers/warehouse_provider.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/providers/report_provider.dart';
import 'package:mahaly/providers/product_transformation_provider.dart';
import 'package:mahaly/providers/reservation_provider.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:mahaly/services/connectivity_service.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:mahaly/utils/logger.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/utils/offline_permission_service.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_theme.dart';
import 'package:mahaly/providers/app_config_provider.dart';
import 'package:mahaly/utils/multi_file_asset_loader.dart';
import 'package:mahaly/utils/number_formatter.dart';

// Conditionally import web plugins

// Global variables to maintain state across hot reloads
bool _initialized = false;
GoRouter? _appRouter;

Future<void> _initializeOfflineServices() async {
  final offlineService = OfflineService();
  await offlineService.initialize();

  // Initialize connectivity service if offline features are enabled
  final connectivityService = ConnectivityService();
  await connectivityService.initialize();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await ApiClient.initialize();
  await UserManager.initialize();
  await CurrencyManager.initialize();

  try {
    if (OfflineFeatureHelper.shouldInitializeOfflineServices()) {
      await _initializeOfflineServices();
      if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
        Logger.offline('Offline services initialized successfully');
      }
    } else {
      if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
        Logger.offline('Offline services disabled by configuration');
      }
    }
  } catch (e) {
    Logger.error('Error initializing offline services', 'offline', e);
    // Continue app startup even if offline services fail
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // configureWebSettings();

  final providers = [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => PermissionProvider()),
    ChangeNotifierProvider(create: (_) => AppConfigProvider()),
    ChangeNotifierProvider(create: (context) => ProductProvider()),
    ChangeNotifierProvider(create: (_) => ReportProvider(), lazy: true),
    ChangeNotifierProvider(create: (_) => ContactProvider()),
    ChangeNotifierProvider(create: (_) => PurchaseProvider()),
    ChangeNotifierProvider(create: (_) => WarehouseProvider(), lazy: true),
    ChangeNotifierProvider(
      create: (context) {
        final provider = SalesProvider();
        // Load payment methods asynchronously
        provider.loadPaymentMethods();
        return provider;
      },
      lazy: false,
    ),
    ChangeNotifierProvider(create: (context) => ExpenseProvider(), lazy: true),
    ChangeNotifierProvider(
        create: (context) => ReservationProvider(), lazy: false),
    ChangeNotifierProvider(
        create: (context) => ProductTransformationProvider(), lazy: true),
    ChangeNotifierProvider(create: (context) => ReturnProvider(), lazy: true),
    ChangeNotifierProvider(create: (_) => OfflineService()),
    ChangeNotifierProvider(create: (context) => VisitProvider(), lazy: true),
  ];

  if (OfflineFeatureHelper.shouldInitializeOfflineServices()) {
    providers.addAll([
      ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ChangeNotifierProvider(create: (_) => OfflineService()),
    ]);

    if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
      Logger.offline('Offline providers registered');
    }
  } else {
    if (OfflineFeatureHelper.shouldEnableDebugLogs('offline')) {
      Logger.offline('Offline providers skipped - offline features disabled');
    }
  }

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      path: 'assets/translations',
      startLocale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('ar', 'SA'),
      assetLoader: MultiFileAssetLoader(),
      // Wrap MyApp with MultiProvider at the top level
      child: MultiProvider(
        providers: providers,
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Static method to initialize app with context
  static Future<void> initializeWithContext(BuildContext context) async {
    if (_initialized) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final permissionProvider =
          Provider.of<PermissionProvider>(context, listen: false);
      final offlineService =
          Provider.of<OfflineService>(context, listen: false);

      await authProvider.tryAutoLogin(context);

      // Ensure permissions are loaded if the user is logged in
      if (authProvider.isLoggedIn) {
        if (!permissionProvider.isInitialized) {
          await Future.doWhile(() async {
            if (permissionProvider.isInitialized) {
              return false; // Stop waiting
            }
            await Future.delayed(const Duration(milliseconds: 100));
            return true; // Continue waiting
          });
        }
      }

      // Initialize offline permission service after both providers are ready
      try {
        OfflinePermissionService()
            .initialize(permissionProvider, offlineService);
        if (kDebugMode) {
          Logger.offline('OfflinePermissionService initialized successfully');
        }
      } catch (e) {
        if (kDebugMode) {
          Logger.error(
              'Error initializing OfflinePermissionService', 'offline', e);
        }
        // Continue app startup even if offline permission service fails
      }

      // Mark initialization as complete
      _initialized = true;
    } catch (e) {
      Logger.error('Error during app initialization', 'app', e);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      // Create a new future each time but only actually initialize once
      future: initializeWithContext(context),
      builder: (context, snapshot) {
        // Create router on first build so NavigationService.setRouter runs before
        // any 401 from initializeWithContext (e.g. tryAutoLogin) can trigger onAuthFailure.
        _appRouter ??= createRouter(context);

        // Always show the main app UI after initialization or if already initialized
        if (_initialized || snapshot.connectionState == ConnectionState.done) {
          // Size size = const Size(360, 690);
          // if (kIsWeb) {
          //   size = const Size(1920, 1080);
          // } else {
          //
          //   final shortestSide = MediaQuery.of(context).size;
          //   //check if it tablet
          //   bool isTablet = shortestSide.shortestSide >= 600;
          //   if (isTablet) {
          //     size = const Size(600, 1024);
          //   } else {
          //     size = const Size(360, 690);
          //   }
          //   if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          //     size = const Size(1920, 1080);
          //   }
          // }

          Size size = const Size(360, 690);
          if (kIsWeb) {
            size = const Size(1920, 1080);
          } else {
            if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
              size = const Size(1920, 1080);
            }
          }

          return ScreenUtilSingleton(
            options: ScreenUtilOptions(
              enable: true,
              designSize: size,
              flipSizeWhenLandscape: true,
            ),
            child: ValueListenableBuilder(
              valueListenable: CurrencyManager.currencyListenable,
              builder: (context, _, __) {
                // Rebuild MaterialApp on currency change so UI updates
                return MaterialApp.router(
                  key: ValueKey(CurrencyManager.activeCurrency.name),
                  debugShowCheckedModeBanner: false,
                  title: appTitle,
                  routerConfig: _appRouter,
                  locale: context.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    ...context.localizationDelegates,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  theme: appTheme,
                );
              },
            ),
          );
        }

        // Show loading while initializing
        if (snapshot.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                  child: Text('Initialization error: ${snapshot.error}')),
            ),
          );
        }

        // Loading state
        return const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      },
    );
  }
}
