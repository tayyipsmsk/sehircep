// P-2.1 – Marka ve tema

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Uygulamanın marka bilgileri: ad, slogan, renkler, şehir merkezi ve hatlar.
/// Hepsi yalnızca burada tutulur; ekranlar bu değerleri okur.
abstract final class AppBrand {
  static const appName = 'ŞehirCep';
  static const tagline = 'Belediye hizmetleri cebinizde';

  /// Uygulamayı kullanan ilin adı; hava durumu gibi yerel bilgilerde görünür.
  static const cityName = 'Şehriniz';

  /// Şehir merkezi: hava durumu buraya göre alınır, konum izni verilmediğinde
  /// harita burada açılır.
  static const mapCenter = LatLng(39.9208, 32.8541);

  /// Cenaze Hizmetleri Hattı.
  static const funeralHotline = '188';

  /// Belediye Çağrı Merkezi.
  static const callCenter = '153';

  /// Ana marka rengi: butonlar, seçili alanlar, vurgular.
  static const primary = Color(0xFF0C6E73);

  /// Koyu marka rengi: başlık şeritleri. Logo kendi renklerini taşır.
  static const primaryDark = Color(0xFF07575E);

  static const ink = Color(0xFF14383B);
  static const muted = Color(0xFF647779);

  /// Sayfa zemini; beyaz kartların öne çıkması için hafif renkli.
  static const background = Color(0xFFF1F7F6);
  static const card = Colors.white;
  static const cardBorder = Color(0xFFD8E6E4);
  static const fieldBorder = Color(0xFFD5E1E1);
  static const softTint = Color(0xFFE2F1EE);
}
