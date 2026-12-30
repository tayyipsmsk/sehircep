// P-8.1 – Hava durumu ve kur servisleri

import 'package:http/http.dart' as http;

import 'package:sehircep/models/market_rates.dart';
import 'package:sehircep/services/web_data.dart';

/// Döviz ve değerli maden fiyatları.
abstract class MarketService {
  static MarketService instance = OpenMarketService();

  /// Günün fiyatları; ekran açık kaldıkça yenilenir.
  Stream<MarketRates> watch();
}

/// Her gün yenilenen, ücretsiz ve üyelik istemeyen açık kur verisi
/// (fawazahmed0/exchange-api). Birinci sunucuya ulaşılamazsa yedeği denenir.
class OpenMarketService implements MarketService {
  OpenMarketService([http.Client? client]) : _client = client ?? http.Client();

  final http.Client _client;

  static final _url = Uri.parse(
    'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest'
    '/v1/currencies/try.min.json',
  );
  static final _backupUrl = Uri.parse(
    'https://latest.currency-api.pages.dev/v1/currencies/try.min.json',
  );

  @override
  Stream<MarketRates> watch() => polled(_read, every: const Duration(hours: 1));

  Future<MarketRates> _read() async {
    try {
      return ratesFrom(await fetchJson(_client, _url));
    } on Exception {
      return ratesFrom(await fetchJson(_client, _backupUrl));
    }
  }
}

/// Bir ons (troy) kaç gramdır; altın ve gümüş ons fiyatıyla gelir.
const _gramsPerOunce = 31.1034768;

/// Kur cevabını okur. Cevap 1 liranın karşılığını verir (1 ₺ = 0,019 dolar);
/// burada birimin lira fiyatına çevrilir. Eksik cevapta [FormatException]
/// fırlatır.
MarketRates ratesFrom(Map<String, dynamic> data) => switch (data) {
  {
    'date': final String date,
    'try': {
      'usd': final num usd && > 0,
      'eur': final num eur && > 0,
      'xau': final num gold && > 0,
      'xag': final num silver && > 0,
    },
  } =>
    MarketRates(
      date: DateTime.parse(date),
      usd: (100 / usd).round(),
      eur: (100 / eur).round(),
      goldGram: (100 / gold / _gramsPerOunce).round(),
      silverGram: (100 / silver / _gramsPerOunce).round(),
    ),
  _ => throw const FormatException('Kur cevabı eksik'),
};
