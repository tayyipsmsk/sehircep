// P-3.3 – Cenaze

import 'package:flutter/foundation.dart';

import 'package:sehircep/models/cemetery.dart';

export 'package:sehircep/models/cemetery.dart';

/// Cenaze namazının kılınabileceği vakitler.
const funeralPrayers = ['Sabah', 'Öğle', 'Cuma', 'İkindi', 'Akşam', 'Yatsı'];

/// Cenaze programı: namazın günü, saati ve camisi ile defin yeri. Vefatı
/// bildiren kişi girer; bildirirken belli değilse sonradan ekler.
@immutable
class FuneralPlan {
  const FuneralPlan({
    required this.at,
    required this.prayer,
    required this.mosque,
    required this.cemetery,
  });

  /// Cenaze namazının günü ve saati.
  final DateTime at;
  final String prayer;
  final String mosque;

  /// Defin yeri.
  final Cemetery cemetery;

  /// Örnek: "İkindi namazı · Merkez Camii".
  String get prayerText => '$prayer namazı · $mosque';

  /// Cenaze günü geldi mi? Mezar yeri daha önce kaydedilemez.
  bool dayReached(DateTime now) =>
      !now.isBefore(DateTime(at.year, at.month, at.day));
}
