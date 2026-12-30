// P-3.4 – Ulaşım

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/core/search_text.dart';

export 'package:latlong2/latlong.dart' show LatLng;

/// `transit_stops` belgesi: bir otobüs durağı ve haritadaki yeri.
@immutable
class TransitStop {
  const TransitStop({
    required this.id,
    required this.name,
    required this.location,
  });

  final String id;
  final String name;
  final LatLng location;

  @override
  bool operator ==(Object other) => other is TransitStop && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Hattın bir durağı ve kalkıştan kaç dakika sonra oraya varıldığı.
typedef LineStop = ({TransitStop stop, int minutes});

/// `transit_lines` belgesi: bir otobüs hattı, durakları ve sefer saatleri.
@immutable
class TransitLine {
  const TransitLine({
    required this.id,
    required this.number,
    required this.name,
    required this.route,
    required this.firstDeparture,
    required this.lastDeparture,
    required this.headwayMinutes,
  });

  final String id;
  final String number;
  final String name;

  /// Gidiş yönündeki duraklar; en az iki tanedir.
  final List<LineStop> route;

  /// Kalkış durağından ilk ve son sefer, dakika cinsinden (06.30 → 390). İki
  /// yönde de aynıdır.
  final int firstDeparture;
  final int lastDeparture;

  /// Seferler arası süre (dakika).
  final int headwayMinutes;

  /// Seçilen yöndeki durak sırası.
  List<TransitStop> stopsFor({required bool returnTrip}) {
    final stops = [for (final item in route) item.stop];
    return returnTrip ? stops.reversed.toList() : stops;
  }

  /// Yön adı: aracın gittiği son durak, ör. "Bahçelievler yönü".
  String directionLabel({required bool returnTrip}) =>
      '${stopsFor(returnTrip: returnTrip).last.name} yönü';

  /// Kalkış saatleri, saate göre gruplanmış: {6: [30, 45], 7: [0, 15, ...]}.
  Map<int, List<int>> get departuresByHour {
    final result = <int, List<int>>{};
    for (final time in _departures) {
      result.putIfAbsent(time ~/ 60, () => []).add(time % 60);
    }
    return result;
  }

  Iterable<int> get _departures sync* {
    for (var t = firstDeparture; t <= lastDeparture; t += headwayMinutes) {
      yield t;
    }
  }

  /// Aracın [stop] durağına [now] ve sonrasındaki ilk [count] gelişi. Sefer
  /// saatlerinden hesaplanır; bugünkü seferler bittiyse yarınkiler gelir. Hat
  /// duraktan geçmiyorsa boştur; son durakta otobüse binilemediğinden, orası
  /// yalnızca [includeLastStop] ile sorulunca yazılır.
  List<DateTime> nextArrivals(
    TransitStop stop, {
    required bool returnTrip,
    required DateTime now,
    int count = 2,
    bool includeLastStop = false,
  }) {
    final index = route.indexWhere((item) => item.stop == stop);
    final isLast = index == (returnTrip ? 0 : route.length - 1);
    if (index == -1 || (isLast && !includeLastStop)) return const [];
    final offset = _minutesTo(route[index], returnTrip: returnTrip);
    final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
    final result = <DateTime>[];
    // Gece yarısını geçen dünkü seferler de duraktan geçebilir.
    for (var day = -1; day <= 1; day++) {
      for (final departure in _departures) {
        final time = DateTime(
          now.year,
          now.month,
          now.day + day,
          0,
          departure + offset,
        );
        if (time.isBefore(minute)) continue;
        result.add(time);
        if (result.length == count) return result;
      }
    }
    return result;
  }

  /// Kalkıştan sonra durağa kaç dakikada varıldığı.
  int _minutesTo(LineStop item, {required bool returnTrip}) =>
      returnTrip ? route.last.minutes - item.minutes : item.minutes;

  /// [now] anında bu yönde yolda olan bütün otobüsler, en öndekinden
  /// başlayarak. Araçlarda konum cihazı olmadığından yerleri sefer
  /// saatlerinden hesaplanır: otobüs iki durak arasında sabit hızla ilerler.
  List<MovingBus> busesAt(DateTime now, {required bool returnTrip}) {
    final trip = [
      for (final item in returnTrip ? route.reversed : route)
        (stop: item.stop, minutes: _minutesTo(item, returnTrip: returnTrip)),
    ];
    final result = <MovingBus>[];
    // Gece yarısını geçen dünkü seferler de yolda olabilir.
    for (var day = -1; day <= 0; day++) {
      for (final departure in _departures) {
        final start = DateTime(
          now.year,
          now.month,
          now.day + day,
          0,
          departure,
        );
        final elapsed = now.difference(start).inMilliseconds / 60000;
        if (elapsed < 0 || elapsed >= trip.last.minutes) continue;
        final next = trip.indexWhere((item) => item.minutes > elapsed);
        final from = trip[next - 1];
        final to = trip[next];
        final progress = (elapsed - from.minutes) / (to.minutes - from.minutes);
        result.add(
          MovingBus(
            line: this,
            returnTrip: returnTrip,
            departure: start,
            nextIndex: next,
            nextStop: to.stop,
            location: LatLng(
              from.stop.location.latitude +
                  (to.stop.location.latitude - from.stop.location.latitude) *
                      progress,
              from.stop.location.longitude +
                  (to.stop.location.longitude - from.stop.location.longitude) *
                      progress,
            ),
          ),
        );
      }
    }
    return result;
  }
}

/// Yoldaki bir otobüs ve [TransitLine.busesAt] ile hesaplanan yeri.
@immutable
class MovingBus {
  const MovingBus({
    required this.line,
    required this.returnTrip,
    required this.departure,
    required this.nextIndex,
    required this.nextStop,
    required this.location,
  });

  final TransitLine line;
  final bool returnTrip;

  /// Kalkış saati.
  final DateTime departure;

  /// Sıradaki durağın, gidilen yöndeki sırası (en az 1).
  final int nextIndex;
  final TransitStop nextStop;
  final LatLng location;

  /// Otobüsü öbürlerinden ayıran ad: hattı, yönü ve kalkış saati.
  String get id => '${line.id}-$returnTrip-${departure.toIso8601String()}';

  /// Hattın [stop] durağına varış saati.
  DateTime arrivalAt(TransitStop stop) => departure.add(
    Duration(
      minutes: line._minutesTo(
        line.route.firstWhere((item) => item.stop == stop),
        returnTrip: returnTrip,
      ),
    ),
  );
}

/// Bir durağa gelen hat: yönü ve en yakın geliş saatleri.
typedef StopArrival = ({
  TransitLine line,
  bool returnTrip,
  List<DateTime> times,
});

/// Şehrin tüm durakları ve hatları.
@immutable
class TransitNetwork {
  const TransitNetwork({required this.stops, required this.lines});

  final List<TransitStop> stops;
  final List<TransitLine> lines;

  /// Adında [query] geçen duraklar; Türkçe harf farkı aranmaz.
  List<TransitStop> stopsMatching(String query) => [
    for (final stop in stops)
      if (searchKey(stop.name).contains(searchKey(query))) stop,
  ];

  /// [stop] durağından geçen hatlar.
  List<TransitLine> linesAt(TransitStop stop) => [
    for (final line in lines)
      if (line.route.any((item) => item.stop == stop)) line,
  ];

  /// Numarası, adı ya da duraklarından biri [query] ile eşleşen hatlar.
  List<TransitLine> linesMatching(String query) => [
    for (final line in lines)
      if (searchKey(
        [
          line.number,
          line.name,
          for (final item in line.route) item.stop.name,
        ].join(' '),
      ).contains(searchKey(query)))
        line,
  ];

  /// [point] noktasına en yakın durak ve metre cinsinden uzaklığı.
  ({TransitStop stop, double meters})? nearestTo(LatLng point) {
    ({TransitStop stop, double meters})? best;
    for (final stop in stops) {
      final meters = const Distance().distance(point, stop.location);
      if (best == null || meters < best.meters) {
        best = (stop: stop, meters: meters);
      }
    }
    return best;
  }

  /// [from] durağına gelen hatlar, en yakın varıştan başlayarak. [to]
  /// verilirse yalnızca o durağa giden yön listelenir.
  List<StopArrival> arrivalsAt(
    TransitStop from, {
    TransitStop? to,
    required DateTime now,
  }) {
    final result = <StopArrival>[];
    for (final line in lines) {
      final stops = line.stopsFor(returnTrip: false);
      final start = stops.indexOf(from);
      final end = to == null ? null : stops.indexOf(to);
      if (start == -1 || end == -1) continue;
      for (final returnTrip in [false, true]) {
        if (end != null && returnTrip != end < start) continue;
        final times = line.nextArrivals(from, returnTrip: returnTrip, now: now);
        if (times.isEmpty) continue;
        result.add((line: line, returnTrip: returnTrip, times: times));
      }
    }
    return result..sort((a, b) => a.times.first.compareTo(b.times.first));
  }

  /// [from] durağına yaklaşan, orayı henüz geçmemiş bütün otobüsler. [to]
  /// verilirse yalnızca o durağa gidenler.
  List<MovingBus> busesTowards(
    TransitStop from, {
    TransitStop? to,
    required DateTime now,
  }) => [
    for (final (:line, :returnTrip, times: _) in arrivalsAt(
      from,
      to: to,
      now: now,
    ))
      for (final bus in line.busesAt(now, returnTrip: returnTrip))
        if (bus.nextIndex <=
            line.stopsFor(returnTrip: returnTrip).indexOf(from))
          bus,
  ];
}

/// "06.30" biçiminde sefer saati.
String clockLabel(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}.'
    '${(minutes % 60).toString().padLeft(2, '0')}';
