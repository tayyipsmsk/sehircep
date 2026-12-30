// P-4.2 – Firestore yardımcıları

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

// Firestore alan değerlerinin uygulamadaki karşılıkları.

/// Sunucu saati henüz yazılmamış belgede `null` olabilir.
DateTime? dateOf(Object? value) => value is Timestamp ? value.toDate() : null;

/// `GeoPoint` alanının haritadaki karşılığı.
LatLng pointOf(Object? value) => value is GeoPoint
    ? LatLng(value.latitude, value.longitude)
    : const LatLng(0, 0);

GeoPoint geoPointOf(LatLng point) => GeoPoint(point.latitude, point.longitude);
