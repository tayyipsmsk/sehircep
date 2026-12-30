// P-3.5 – Şehir içeriği

import 'package:flutter/foundation.dart';

/// Gökyüzünün durumu ve ekrandaki adı.
enum WeatherKind {
  clear('Açık'),
  fewClouds('Az bulutlu'),
  partlyCloudy('Parçalı bulutlu'),
  cloudy('Bulutlu'),
  fog('Sisli'),
  drizzle('Çiseleme'),
  rain('Yağmurlu'),
  showers('Sağanak yağışlı'),
  snow('Kar yağışlı'),
  storm('Gök gürültülü fırtına');

  const WeatherKind(this.label);
  final String label;

  /// Dünya Meteoroloji Örgütü (WMO) hava kodunun karşılığı.
  static WeatherKind fromCode(int code) => switch (code) {
    <= 0 => clear,
    1 => fewClouds,
    2 => partlyCloudy,
    3 => cloudy,
    <= 48 => fog,
    <= 57 => drizzle,
    <= 67 => rain,
    <= 77 => snow,
    <= 82 => showers,
    <= 86 => snow,
    _ => storm,
  };
}

/// Bir günün hava tahmini; sıcaklıklar santigrat derecedir.
typedef DayForecast = ({DateTime day, WeatherKind kind, int low, int high});

/// Şehrin o anki havası ve önündeki günlerin tahmini.
@immutable
class CityWeather {
  const CityWeather({
    required this.time,
    required this.temperature,
    required this.feelsLike,
    required this.kind,
    required this.isDay,
    this.days = const [],
  });

  /// Ölçümün şehirdeki saati.
  final DateTime time;
  final int temperature;
  final int feelsLike;
  final WeatherKind kind;

  /// Yanlışsa açık havada güneş yerine ay gösterilir.
  final bool isDay;

  /// Bugünden başlayarak günlük tahminler.
  final List<DayForecast> days;
}
