// P-1.6 – Cihaz ve internet servisleri

import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart' hide Location;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/core/app_failure.dart';

export 'package:latlong2/latlong.dart' show LatLng;
export 'package:sehircep/core/app_failure.dart';

/// Konum alınamadı. [needsSettings] doğruysa izin yalnızca telefonun
/// ayarlarından açılabilir.
class LocationFailure extends AppFailure {
  const LocationFailure(super.message, {this.needsSettings = false});
  final bool needsSettings;
}

/// Telefonun konumu ve konumdan adres bulma.
abstract class LocationService {
  static LocationService instance = DeviceLocationService();

  /// Şu anki konum; gerekirse kullanıcıdan izin ister. Alınamazsa
  /// [LocationFailure] fırlatır.
  Future<LatLng> current();

  /// İzin daha önce verildiyse şu anki konum; izin istemez, alınamazsa `null`.
  Future<LatLng?> currentIfAllowed();

  /// Konumun mahalle ve sokak adı; bulunamazsa `null`.
  Future<String?> addressOf(LatLng point);

  /// Telefonun ŞehirCep izinlerini açar.
  Future<void> openSettings();
}

class DeviceLocationService implements LocationService {
  @override
  Future<LatLng> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationFailure(
          'Telefonunuzun konum özelliği kapalı. Konumu açıp tekrar deneyin ya '
          'da yeri haritadan seçin.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationFailure(
          'Konum izni kapalı. Ayarlardan izin verebilir ya da yeri haritadan '
          'seçebilirsiniz.',
          needsSettings: true,
        );
      }
      if (permission == LocationPermission.denied) {
        throw const LocationFailure(
          'Konum izni verilmedi. Yeri haritadan seçebilirsiniz.',
        );
      }
      return await _position();
    } on AppFailure {
      rethrow;
    } on Exception {
      throw const LocationFailure(
        'Konumunuz alınamadı. Tekrar deneyin ya da yeri haritadan seçin.',
      );
    }
  }

  Future<LatLng> _position() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } on TimeoutException {
      // Kapalı alanda uydu bulunamazsa telefonun son bildiği konum kullanılır.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) rethrow;
      return LatLng(last.latitude, last.longitude);
    }
  }

  @override
  Future<LatLng?> currentIfAllowed() async {
    try {
      final permission = await Geolocator.checkPermission();
      final allowed =
          permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
      if (!allowed || !await Geolocator.isLocationServiceEnabled()) return null;
      return await _position();
    } on Exception {
      return null;
    }
  }

  @override
  Future<String?> addressOf(LatLng point) async {
    // Adres servisi yalnızca Android, iOS ve macOS'ta var.
    if (GeocodingPlatformFactory.instance == null) return null;
    try {
      final places = await Geocoding(locale: const Locale('tr', 'TR'))
          .placemarkFromCoordinates(point.latitude, point.longitude)
          .timeout(const Duration(seconds: 8));
      return places.isEmpty ? null : addressFromPlacemark(places.first);
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}

/// "Kızılay Mah., Atatürk Bulvarı No: 28, Çankaya" biçiminde kısa adres.
String? addressFromPlacemark(Placemark place) {
  String clean(String? text) => (text ?? '').trim();
  final road = clean(place.thoroughfare);
  final number = clean(place.subThoroughfare);
  final street = road.isEmpty
      ? clean(place.street)
      : number.isEmpty
      ? road
      : '$road No: $number';
  final district = clean(place.subAdministrativeArea).isNotEmpty
      ? clean(place.subAdministrativeArea)
      : clean(place.locality);
  final parts = <String>[];
  for (final part in [clean(place.subLocality), street, district]) {
    if (part.isNotEmpty && !parts.contains(part)) parts.add(part);
  }
  return parts.isEmpty ? null : parts.join(', ');
}
