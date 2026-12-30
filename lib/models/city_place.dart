// P-3.5 – Şehir içeriği

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/models/city_content.dart' show ContentDetail;

export 'package:latlong2/latlong.dart' show LatLng;

/// Kent Rehberi'ndeki iki bölüm.
enum PlaceGroup {
  sight('Görülecek Yerler'),
  facility('Tesisler');

  const PlaceGroup(this.label);
  final String label;
}

/// Yerin türü; hangi bölümde görüneceğini de belirler.
enum PlaceType {
  historic('Tarihi Yer', PlaceGroup.sight),
  museum('Müze', PlaceGroup.sight),
  park('Park', PlaceGroup.sight),
  library('Kütüphane', PlaceGroup.facility),
  sports('Spor Tesisi', PlaceGroup.facility),
  culture('Kültür Merkezi', PlaceGroup.facility),
  youth('Gençlik Merkezi', PlaceGroup.facility);

  const PlaceType(this.label, this.group);
  final String label;
  final PlaceGroup group;
}

/// `city_places` belgesi: şehrin görülecek yeri ya da belediye tesisi.
@immutable
class CityPlace {
  const CityPlace({
    required this.id,
    required this.name,
    required this.type,
    required this.location,
    this.district = '',
    this.summary = '',
    this.body = '',
    this.image,
    this.details = const [],
    this.sample = false,
  });

  final String id;
  final String name;
  final PlaceType type;
  final LatLng location;

  /// Mahalle ve ilçe, ör. "Kale Mahallesi, Altındağ".
  final String district;

  /// Listede ve ayrıntının başında gösterilen kısa tanıtım.
  final String summary;

  /// Tanıtım metni; paragraflar boş satırla ayrılır.
  final String body;

  /// Uygulamadaki hazır görselin adı; yoksa türünün simgesi gösterilir.
  final String? image;
  final List<ContentDetail> details;
  final bool sample;

  PlaceGroup get group => type.group;
}
