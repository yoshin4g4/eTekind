import 'dart:io';
import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';
import 'utils/http_overrides.dart';

void main() {
  HttpOverrides.global = MyHttpOverrides();
  runApp(const OdooMobileApp());
}

class OdooMobileApp extends StatelessWidget {
  const OdooMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Odoo Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
