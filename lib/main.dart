import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
import 'package:mahaly/providers/product_transformation_provider.dart'; // Import the new provider
import 'package:mahaly/providers/reservation_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.initialize();

  //to do add crushlytics
  runApp(const MyApp());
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
          locale: const Locale('ar', 'SA'),
          supportedLocales: const [
            Locale('ar', 'SA'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            for (var supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == locale?.languageCode) {
                return supportedLocale;
              }
            }
            return supportedLocales.first;
          },
          theme: ThemeData(
            fontFamily: GoogleFonts.cairo().fontFamily,
            colorScheme: ColorScheme.fromSwatch(
              primarySwatch: Colors.indigo,
              backgroundColor: Colors.white,
            ).copyWith(
              surface: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
