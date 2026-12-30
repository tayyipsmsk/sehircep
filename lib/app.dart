// P-1.4 – Uygulama girişi

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/auth/startup_screen.dart';

class SmartCityApp extends StatelessWidget {
  const SmartCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppBrand.appName,
      // Geri tuşu, kopyala/yapıştır menüsü gibi sistem yazıları Türkçe çıkar.
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
      // Önceki oturum varsa doğrudan kullanıcının ekranı, yoksa giriş açılır.
      home: const StartupScreen(),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
