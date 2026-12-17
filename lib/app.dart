import 'package:flutter/material.dart';

import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/screens/auth/login_screen.dart';

class SmartCityApp extends StatelessWidget {
  const SmartCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppBrand.appName,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppBrand.primary),
        scaffoldBackgroundColor: AppBrand.background,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: _fieldBorder(AppBrand.fieldBorder),
          enabledBorder: _fieldBorder(AppBrand.fieldBorder),
          focusedBorder: _fieldBorder(AppBrand.primary, width: 1.5),
        ),
      ),
      home: const LoginScreen(),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
