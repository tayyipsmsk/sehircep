// Doğrulanan kriterler: AC-8.3

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_weather.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/services/market_service.dart';
import 'package:sehircep/services/weather_service.dart';

import 'support/fake_backend.dart';

const _weatherJson = {
  'current': {
    'time': '2026-12-26T22:45',
    'temperature_2m': 4.9,
    'apparent_temperature': -0.3,
    'weather_code': 3,
    'is_day': 0,
  },
  'daily': {
    'time': ['2026-12-26', '2026-12-27', '2026-12-28'],
    'weather_code': [61, 0, null],
    'temperature_2m_max': [7.6, 5, 4.0],
    'temperature_2m_min': [-1.2, -3, 1.0],
  },
};

const _ratesJson = {
  'date': '2026-12-26',
  'try': {
    'usd': 0.019372786,
    'eur': 0.018089168,
    'xau': 0.0000053333146,
    'xag': 0.00045581048,
  },
};

void main() {
  Future<void> showHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.pumpAndSettle();
  }

  group('Ana sayfa', () {
    testWidgets('AC-8.3 Sıcaklık, kurlar ve kurların günü görünür', (
      tester,
    ) async {
      await showHome(tester);
      expect(find.text('5°'), findsOneWidget);
      expect(find.text('51,62 ₺'), findsOneWidget);
      expect(find.text('55,28 ₺'), findsOneWidget);
      expect(find.text('6.028 ₺'), findsOneWidget);
      expect(find.text('70,54 ₺'), findsOneWidget);
      expect(find.text('26 Aralık'), findsOneWidget);
    });

    testWidgets(
      'AC-8.3 Hava durumuna dokununca günlük tahmin ve kaynak açılır',
      (tester) async {
        await showHome(tester);
        await tester.tap(find.text('5°'));
        await tester.pumpAndSettle();
        expect(find.text('Hissedilen 2°'), findsOneWidget);
        expect(find.text('${AppBrand.cityName} · saat 14.30'), findsOneWidget);
        expect(find.text('Bugün'), findsOneWidget);
        expect(find.text('Yarın'), findsOneWidget);
        // Aynı tarih o gün ana sayfada da yazar; yalnızca pencereye bakılır.
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('28 Aralık Pazartesi'),
          ),
          findsOneWidget,
        );
        expect(find.text('Kar yağışlı'), findsOneWidget);
        expect(find.text('-4°'), findsOneWidget);

        await tester.tap(find.text('Hava verileri: Open-Meteo.com'));
        expect(FakeBackend.directions.pages, [WeatherService.source]);
      },
    );

    testWidgets('AC-8.3 Alınamayan bilgi dokununca yeniden denenir', (
      tester,
    ) async {
      const failure = AppFailure('Bağlantı yok');
      FakeBackend.weather.failure = failure;
      FakeBackend.market.failure = failure;
      await showHome(tester);
      expect(find.text('5°'), findsNothing);
      expect(find.text('Fiyatlar şu an alınamıyor.'), findsOneWidget);
      expect(find.text('Yenile'), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      FakeBackend.weather.failure = null;
      FakeBackend.market.failure = null;
      await tester.tap(find.text('Yenile').first);
      await tester.tap(find.text('Yenile').last);
      await tester.pumpAndSettle();
      expect(find.text('5°'), findsOneWidget);
      expect(find.text('51,62 ₺'), findsOneWidget);
      expect(find.text('Yenile'), findsNothing);
    });

    testWidgets('AC-8.3 Dar ekranda ve büyük yazıda taşmaz', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('5°'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Hava durumu servisi', () {
    test('AC-8.3 Cevap okunur, tahmini eksik gün atlanır', () {
      final weather = weatherFrom(_weatherJson);
      expect(weather.temperature, 5);
      expect(weather.feelsLike, 0);
      expect(weather.kind, WeatherKind.cloudy);
      expect(weather.isDay, isFalse);
      expect(weather.days, [
        (day: DateTime(2026, 12, 26), kind: WeatherKind.rain, low: -1, high: 8),
        (
          day: DateTime(2026, 12, 27),
          kind: WeatherKind.clear,
          low: -3,
          high: 5,
        ),
      ]);
      expect(() => weatherFrom(const {}), throwsFormatException);
    });

    test(
      'AC-8.3 Kullanıcının değil şehir merkezinin konumu gönderilir',
      () async {
        late Uri asked;
        final service = OpenMeteoWeatherService(
          MockClient((request) async {
            asked = request.url;
            return http.Response(jsonEncode(_weatherJson), 200);
          }),
        );
        expect((await service.watch().first).temperature, 5);
        expect(asked.host, 'api.open-meteo.com');
        expect(
          asked.queryParameters['latitude'],
          '${AppBrand.mapCenter.latitude}',
        );
      },
    );

    test('AC-8.3 Sunucu hatası dinleyene hata olarak ulaşır', () {
      final service = OpenMeteoWeatherService(
        MockClient((_) async => http.Response('', 503)),
      );
      expect(service.watch().first, throwsA(isA<http.ClientException>()));
    });
  });

  group('Kur servisi', () {
    test('AC-8.3 Bir liranın karşılığı birim fiyata çevrilir', () {
      final rates = ratesFrom(_ratesJson);
      expect(rates.date, DateTime(2026, 12, 26));
      expect(rates.usd, 5162);
      expect(rates.eur, 5528);
      expect(rates.goldGram, 602829);
      expect(rates.silverGram, 7054);
      expect(
        () => ratesFrom(const {
          'date': '2026-12-26',
          'try': {'usd': 0, 'eur': 1, 'xau': 1, 'xag': 1},
        }),
        throwsFormatException,
      );
    });

    test('AC-8.3 İlk sunucu cevap vermezse yedeği kullanılır', () async {
      final asked = <String>[];
      final service = OpenMarketService(
        MockClient((request) async {
          asked.add(request.url.host);
          return asked.length == 1
              ? http.Response('', 500)
              : http.Response(jsonEncode(_ratesJson), 200);
        }),
      );
      expect((await service.watch().first).usd, 5162);
      expect(asked, ['cdn.jsdelivr.net', 'latest.currency-api.pages.dev']);
    });

    test('AC-8.3 Büyük tutarda kuruş yazılmaz', () {
      expect(shortLiraText(5162), '51,62 ₺');
      expect(shortLiraText(99999), '999,99 ₺');
      expect(shortLiraText(100000), '1.000 ₺');
      expect(shortLiraText(602850), '6.029 ₺');
    });
  });
}
