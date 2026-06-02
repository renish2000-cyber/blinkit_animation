import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/blinkit_money_screen.dart';
import 'utils/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const BlinkitMoneyApp());
}

class BlinkitMoneyApp extends StatelessWidget {
  const BlinkitMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Blinkit Money',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          brightness: Brightness.dark,
          surface: AppColors.background,
        ),
        fontFamily: 'Roboto',
      ),
      home: const BlinkitMoneyScreen(),
    );
  }
}
