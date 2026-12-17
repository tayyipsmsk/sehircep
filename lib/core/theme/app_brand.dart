import 'package:flutter/material.dart';

/// Uygulamanın marka bilgileri tek yerde tutulur. İl bazlı özelleştirmede
/// (renk, ad, slogan, logo) yalnızca bu dosyanın değerleri değişecektir.
abstract final class AppBrand {
  static const appName = 'ŞehirCep';
  static const tagline = 'Belediye hizmetleri cebinizde';

  /// Ana marka rengi: butonlar, seçili alanlar, vurgular.
  static const primary = Color(0xFF0C6E73);

  /// Koyu marka rengi: başlık şeritleri, logo çizgileri.
  static const primaryDark = Color(0xFF07575E);

  static const ink = Color(0xFF14383B);
  static const muted = Color(0xFF647779);
  static const background = Color(0xFFF7FAFA);
  static const fieldBorder = Color(0xFFD5E1E1);
  static const softTint = Color(0xFFE2F1EE);
}
