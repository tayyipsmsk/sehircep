// P-8.1 – Hava durumu ve kur servisleri

import 'package:http/http.dart' as http;

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_weather.dart';
import 'package:sehircep/services/web_data.dart';

/// Uygulamayı kullanan şehrin hava durumu.
abstract class WeatherService {
  static WeatherService instance = OpenMeteoWeatherService();

  /// Veri kaynağının sayfası; kullanım şartı gereği hava durumunun yanında
  /// bağlantısı verilir.
  static final source = Uri.parse('https://open-meteo.com/');

  /// Şimdiki hava; ekran açık kaldıkça yenilenir.
  Stream<CityWeather> watch();
}

/// Open-Meteo servisi: ücretsizdir, üyelik istemez. Kullanıcının konumu değil,
/// her zaman şehir merkezinin konumu gönderilir.
class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService([http.Client? client])
    : _client = client ?? http.Client();

  final http.Client _client;

  static final _url = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '${AppBrand.mapCenter.latitude}',
    'longitude': '${AppBrand.mapCenter.longitude}',
    'current': 'temperature_2m,apparent_temperature,weather_code,is_day',
    'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
    'forecast_days': '5',
    'timezone': 'auto',
  });

  @override
  Stream<CityWeather> watch() => polled(
    () async => weatherFrom(await fetchJson(_client, _url)),
    every: const Duration(minutes: 30),
  );
}

/// Open-Meteo cevabını okur; eksik cevapta [FormatException] fırlatır.
CityWeather weatherFrom(Map<String, dynamic> data) => switch (data) {
  {
    'current': {
      'time': final String time,
      'temperature_2m': final num temperature,
      'apparent_temperature': final num feelsLike,
      'weather_code': final int code,
      'is_day': final int isDay,
    },
    'daily': {
      'time': final List<Object?> days,
      'weather_code': final List<Object?> codes,
      'temperature_2m_min': final List<Object?> lows,
      'temperature_2m_max': final List<Object?> highs,
    },
  } =>
    CityWeather(
      time: DateTime.parse(time),
      temperature: temperature.round(),
      feelsLike: feelsLike.round(),
      kind: WeatherKind.fromCode(code),
      isDay: isDay == 1,
      days: [
        for (final (index, day) in days.indexed)
          // Tahmini eksik gelen gün listelenmez.
          if ((
                day,
                codes.elementAtOrNull(index),
                lows.elementAtOrNull(index),
                highs.elementAtOrNull(index),
              )
              case (
                final String day,
                final int code,
                final num low,
                final num high,
              ))
            (
              day: DateTime.parse(day),
              kind: WeatherKind.fromCode(code),
              low: low.round(),
              high: high.round(),
            ),
      ],
    ),
  _ => throw const FormatException('Hava durumu cevabı eksik'),
};
