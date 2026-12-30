// P-15.1 – Depolar

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/models/transit.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/transit.dart';

/// Duraklar (`transit_stops`) ve hatlar (`transit_lines`). Şehir verisidir;
/// giriş yapmadan okunur, uygulamadan değiştirilemez.
abstract class TransitRepository {
  static TransitRepository instance = FirestoreTransitRepository();

  /// Tüm duraklar ada, hatlar numaraya göre.
  Future<TransitNetwork> fetchNetwork();
}

class FirestoreTransitRepository implements TransitRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<TransitNetwork> fetchNetwork() => guardFirestore(() async {
    final (stopDocs, lineDocs) = await (
      _db.collection('transit_stops').orderBy('name').get(),
      _db.collection('transit_lines').orderBy('number').get(),
    ).wait;
    final stops = [
      for (final doc in stopDocs.docs)
        TransitStop(
          id: doc.id,
          name: (doc.data()['name'] as String?) ?? doc.id,
          location: pointOf(doc.data()['location']),
        ),
    ];
    final byId = {for (final stop in stops) stop.id: stop};
    return TransitNetwork(
      stops: stops,
      lines: [
        for (final doc in lineDocs.docs) ?_line(doc.id, doc.data(), byId),
      ],
    );
  }, fallback: loadFailed);

  /// Konsoldan yanlış girilmiş hat (duraksız ya da sefer aralığı olmayan)
  /// listelenmez; ekranın geri kalanı çalışmaya devam eder.
  static TransitLine? _line(
    String id,
    Map<String, dynamic> data,
    Map<String, TransitStop> stops,
  ) {
    final route = <LineStop>[
      for (final item in (data['stops'] as List?) ?? const [])
        if (item case {
          'stopId': final String stopId,
          'minutes': final int minutes,
        })
          if (stops[stopId] case final stop?) (stop: stop, minutes: minutes),
    ];
    final headway = (data['headwayMinutes'] as int?) ?? 0;
    if (route.length < 2 || headway < 1) return null;
    return TransitLine(
      id: id,
      number: (data['number'] as String?) ?? id,
      name: (data['name'] as String?) ?? '',
      route: route,
      firstDeparture: (data['firstDeparture'] as int?) ?? 0,
      lastDeparture: (data['lastDeparture'] as int?) ?? 0,
      headwayMinutes: headway,
    );
  }
}
