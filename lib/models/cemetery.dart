// P-3.3 – Cenaze

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

export 'package:latlong2/latlong.dart' show LatLng;

/// `cemeteries` belgesi: belediyenin mezarlığı ve haritadaki yeri.
@immutable
class Cemetery {
  const Cemetery({
    required this.id,
    required this.name,
    required this.location,
    this.address = '',
  });

  final String id;
  final String name;
  final String address;
  final LatLng location;

  /// Mezarlığın merkezinden sınırlarına kadar kabul edilen uzaklık (metre).
  static const reach = 3000.0;

  /// [point] bu mezarlığın içinde olabilir mi? Yanlışlıkla şehrin başka bir
  /// yerinin mezar yeri olarak kaydedilmesini önler.
  bool contains(LatLng point) =>
      const Distance().as(LengthUnit.Meter, location, point) <= reach;

  /// Seçilen yerin neden mezar yeri olamayacağı; uygunsa `null`.
  String? graveProblem(LatLng point) {
    if (!contains(point)) return 'Seçtiğiniz yer $name dışında görünüyor.';
    // Harita mezarlığın ortasında açılır; oynatılmadan kaydedilmesin.
    if (const Distance().distance(location, point) < 1) {
      return 'Burası mezarlığın orta noktası. İğneyi mezarın üzerine getirin.';
    }
    return null;
  }
}

/// `graves` belgesi: bir mezar kaydı ve haritadaki yeri. Yakınlık, telefon
/// ya da kimlik numarası gibi bilgiler tutulmaz.
@immutable
class Grave {
  const Grave({
    required this.id,
    required this.name,
    required this.cemeteryId,
    required this.cemetery,
    required this.burialDate,
    required this.location,
  });

  final String id;
  final String name;
  final String cemeteryId;

  /// Mezarlığın adı.
  final String cemetery;

  final DateTime burialDate;

  /// Mezarın haritadaki yeri.
  final LatLng location;
}
