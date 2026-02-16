import 'package:financial_app/Constants/categories.dart';
import 'package:financial_app/Data/Models/cart.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Data/Models/report.dart';
import 'package:financial_app/Data/Models/saving_goal.dart';
import 'package:financial_app/Data/Models/asset.dart';
import 'package:financial_app/Data/Services/theme_service.dart';
import 'package:financial_app/Screens/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(CartAdapter());
  Hive.registerAdapter(ReportAdapter());
  Hive.registerAdapter(SavingGoalAdapter());
  Hive.registerAdapter(AssetAdapter());
  await Hive.openBox<Transaction>("transactions");
  await Hive.openBox<Cart>("carts");
  await Hive.openBox<Report>("reports");
  await Hive.openBox<SavingGoal>("saving_goals");
  await Hive.openBox<Asset>("assets");
  await Hive.openBox<dynamic>("app_data");
  loadCategoryData();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarIconBrightness: Brightness.light,
      statusBarColor: AppThemes.lightTheme.primaryColor,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      child: MaterialApp(
        themeMode: themeProvider.themeMode,
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        locale: const Locale("fa", "IR"),
        supportedLocales: const [Locale("fa", "IR"), Locale("en", "US")],
        localizationsDelegates: const [
          PersianMaterialLocalizations.delegate,
          PersianCupertinoLocalizations.delegate,
        ],
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}
