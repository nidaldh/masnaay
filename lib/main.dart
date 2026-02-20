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
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/controllers/warehouse_provider.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/providers/report_provider.dart';
import 'package:mahaly/providers/product_transformation_provider.dart';
import 'package:mahaly/providers/reservation_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_theme.dart';

// Conditionally import web plugins
import 'utils/web_plugins.dart'
    if (dart.library.io) 'utils/mock_web_plugins.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await ApiClient.initialize();
  await UserManager.initialize();

  // Set preferred orientations to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configure web url strategy only when targeting web
  configureWebSettings();

  //to do add crushlytics
  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      path: 'assets/translations',
      startLocale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('ar', 'SA'),
      child: const MyApp(),
    ),
  );
}

late BuildContext mainContext;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Default size for mobile
    Size size = const Size(360, 690);

    // Check if running on the web or a native desktop platform
    if (kIsWeb) {
      // Use desktop size for web
      size = const Size(1920, 1080);
    } else {
      // Check for native desktop platforms if not on web
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        size = const Size(1920, 1080);
      }
      // Otherwise, it remains the mobile size (Android/iOS)
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => ProductProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(create: (_) => SalesReportProvider()),
        ChangeNotifierProvider(create: (_) => ContactProvider()),
        ChangeNotifierProvider(create: (_) => PurchaseProvider()),
        ChangeNotifierProvider(
          create: (_) => WarehouseProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
            create: (context) => SalesProvider(), lazy: false),
        ChangeNotifierProvider(
            create: (context) => ExpenseProvider(), lazy: true),
        ChangeNotifierProvider(
            create: (context) => ReservationProvider(), lazy: false),
        // Add the new provider
        ChangeNotifierProvider(
            create: (context) => ProductTransformationProvider(), lazy: true),
      ],
      child: ScreenUtilSingleton(
        options: ScreenUtilOptions(
          enable: true,
          designSize: size,
          flipSizeWhenLandscape: true,
        ),
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: appTitle,
          routerDelegate: router.routerDelegate,
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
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
      ),
    );
  }
}
