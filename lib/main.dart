import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/const/common.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_provider.dart';
import 'package:mahaly/controllers/sales_report_provider.dart';
import 'package:mahaly/controllers/warehouse_provider.dart';
import 'package:mahaly/providers/expense_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/report_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/providers/vendor_provider.dart';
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
    // check if the app run on mobile or desktop
    Size size = Size(360, 690);
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      size = Size(1920, 1080);
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (context) => SalesProvider(), lazy: false),
        ChangeNotifierProvider(
            create: (context) => ExpenseProvider(), lazy: true),
        ChangeNotifierProvider(create: (context) => VendorProvider()),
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
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(
          create: (_) => WarehouseProvider(),
          lazy: true,
        ),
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
