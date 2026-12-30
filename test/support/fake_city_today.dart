// P-20.1 – Test altyapısı

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/city_weather.dart';
import 'package:sehircep/models/market_rates.dart';
import 'package:sehircep/services/market_service.dart';
import 'package:sehircep/services/weather_service.dart';

import 'fake_reports.dart';

final testWeather = CityWeather(
  time: DateTime(2026, 12, 26, 14, 30),
  temperature: 5,
  feelsLike: 2,
  kind: WeatherKind.cloudy,
  isDay: true,
  days: [
    (day: DateTime(2026, 12, 26), kind: WeatherKind.cloudy, low: -1, high: 7),
    (day: DateTime(2026, 12, 27), kind: WeatherKind.snow, low: -4, high: 1),
    (day: DateTime(2026, 12, 28), kind: WeatherKind.clear, low: -6, high: 3),
  ],
);

final testRates = MarketRates(
  date: DateTime(2026, 12, 26),
  usd: 5162,
  eur: 5528,
  goldGram: 602829,
  silverGram: 7054,
);

/// İnternete bağlanmayan hava durumu.
class FakeWeatherService implements WeatherService {
  final _live = LiveSource();
  CityWeather weather = testWeather;
  AppFailure? failure;

  void reset() {
    weather = testWeather;
    failure = null;
  }

  @override
  Stream<CityWeather> watch() =>
      _live.watch(() => weather, failure: () => failure);
}

/// İnternete bağlanmayan döviz ve maden fiyatları.
class FakeMarketService implements MarketService {
  final _live = LiveSource();
  MarketRates rates = testRates;
  AppFailure? failure;

  void reset() {
    rates = testRates;
    failure = null;
  }

  @override
  Stream<MarketRates> watch() =>
      _live.watch(() => rates, failure: () => failure);
}
