// filepath: /Users/nidaldh98/code/flutter/stocktaking/lib/main.dart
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
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/controllers/warehouse_provider.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/providers/report_provider.dart';
import 'package:mahaly/providers/product_transformation_provider.dart';
import 'package:mahaly/providers/reservation_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_theme.dart';

// Conditionally import web plugins
import 'utils/web_plugins.dart'
    if (dart.library.io) 'utils/mock_web_plugins.dart';

// Global variables to maintain state across hot reloads
bool _initialized = false;
GoRouter? _appRouter;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await ApiClient.initialize();
  await UserManager.initialize();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // configureWebSettings();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      path: 'assets/translations',
      startLocale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('ar', 'SA'),
      // Wrap MyApp with MultiProvider at the top level
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => PermissionProvider()),
          ChangeNotifierProvider(create: (context) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => ReportProvider(), lazy: true),
          ChangeNotifierProvider(create: (_) => SalesReportProvider()),
          ChangeNotifierProvider(create: (_) => ContactProvider()),
          ChangeNotifierProvider(create: (_) => PurchaseProvider()),
          ChangeNotifierProvider(
              create: (_) => WarehouseProvider(), lazy: true),
          ChangeNotifierProvider(
              create: (context) => SalesProvider(), lazy: false),
          ChangeNotifierProvider(
              create: (context) => ExpenseProvider(), lazy: true),
          ChangeNotifierProvider(
              create: (context) => ReservationProvider(), lazy: false),
          ChangeNotifierProvider(
              create: (context) => ProductTransformationProvider(), lazy: true),
        ],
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

      // Mark initialization as complete
      _initialized = true;
    } catch (e) {
      print('Error during app initialization: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      // Create a new future each time but only actually initialize once
      future: initializeWithContext(context),
      builder: (context, snapshot) {
        // Always show the main app UI after initialization or if already initialized
        if (_initialized || snapshot.connectionState == ConnectionState.done) {
          // Create router only once and store it in global variable
          if (_appRouter == null) {
            _appRouter = createRouter(context);
            setGlobalRouter(_appRouter!);
          }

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
            child: MaterialApp.router(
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
