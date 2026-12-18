/// Ulaşım ekranlarının örnek verileri. Gerçek ulaşım servisi bağlanana kadar
/// hatlar, duraklar, sefer saatleri ve varış süreleri buradan gelir.
library;

/// Örnek haritadaki durak; [x] ve [y] harita genişliği/yüksekliğine oranıdır.
class TransitStop {
  const TransitStop(this.name, this.x, this.y);

  final String name;
  final double x;
  final double y;
}

class TransitLine {
  const TransitLine({
    required this.number,
    required this.name,
    required this.stops,
    required this.firstDeparture,
    required this.lastDeparture,
    required this.headwayMinutes,
    required this.sampleArrivalMinutes,
  });

  final String number;
  final String name;

  /// Gidiş yönündeki durak sırası.
  final List<String> stops;

  /// Kalkış durağından ilk ve son sefer, dakika cinsinden (06.30 → 390).
  final int firstDeparture;
  final int lastDeparture;

  /// Seferler arası süre (dakika).
  final int headwayMinutes;

  /// Durak ekranında gösterilen örnek varış süresi (dakika).
  final int sampleArrivalMinutes;

  String get title => '$number · $name';

  List<String> stopsFor({required bool returnTrip}) =>
      returnTrip ? stops.reversed.toList() : stops;

  /// Yön adı: aracın gittiği son durak, ör. "Üniversite yönü".
  String directionLabel({required bool returnTrip}) =>
      '${returnTrip ? stops.first : stops.last} yönü';

  /// Kalkış saatleri, saate göre gruplanmış: {6: [30, 45], 7: [0, 15, ...]}.
  Map<int, List<int>> get departuresByHour {
    final result = <int, List<int>>{};
    for (var t = firstDeparture; t <= lastDeparture; t += headwayMinutes) {
      result.putIfAbsent(t ~/ 60, () => []).add(t % 60);
    }
    return result;
  }
}

const transitStops = [
  TransitStop('Merkez Meydanı', .18, .71),
  TransitStop('Belediye', .47, .52),
  TransitStop('Üniversite', .78, .27),
  TransitStop('Şehir Hastanesi', .77, .70),
];

const transitLines = [
  TransitLine(
    number: '101',
    name: 'Merkez – Üniversite',
    stops: ['Merkez Meydanı', 'Belediye', 'Üniversite'],
    firstDeparture: 6 * 60 + 30,
    lastDeparture: 23 * 60,
    headwayMinutes: 15,
    sampleArrivalMinutes: 4,
  ),
  TransitLine(
    number: '102',
    name: 'Meydan – Hastane',
    stops: ['Merkez Meydanı', 'Belediye', 'Şehir Hastanesi'],
    firstDeparture: 6 * 60 + 45,
    lastDeparture: 22 * 60 + 45,
    headwayMinutes: 20,
    sampleArrivalMinutes: 9,
  ),
];

/// "06.30" biçiminde saat.
String clockLabel(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}.'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Türkçe harf ve büyük/küçük harf farkını yok sayan arama anahtarı.
String transitSearchKey(String text) {
  const from = 'İIıÖöÜüŞşÇçĞğ';
  const to = 'iiioouussccgg';
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final index = from.indexOf(char);
    buffer.write(index == -1 ? char.toLowerCase() : to[index]);
  }
  return buffer.toString().trim();
}
