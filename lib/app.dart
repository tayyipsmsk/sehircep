import 'package:flutter/material.dart';

import 'package:kentbag/screens/auth/login_screen.dart';

class SmartCityApp extends StatelessWidget {
  const SmartCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandColor = Color(0xFF0C6E73);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Akıllı Şehir',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandColor),
        scaffoldBackgroundColor: const Color(0xFFF7FAFA),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: _fieldBorder(const Color(0xFFD5E1E1)),
          enabledBorder: _fieldBorder(const Color(0xFFD5E1E1)),
          focusedBorder: _fieldBorder(brandColor, width: 1.5),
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
