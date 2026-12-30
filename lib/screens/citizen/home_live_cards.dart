// P-8.2 – Hava durumu ve kur kartları

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_weather.dart';
import 'package:sehircep/models/market_rates.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/services/directions_service.dart';
import 'package:sehircep/services/market_service.dart';
import 'package:sehircep/services/weather_service.dart';

/// Ana sayfadaki kartların ortak görünümü.
final homeCardDecoration = BoxDecoration(
  color: AppBrand.card,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppBrand.cardBorder),
);

/// Selamlamanın yanındaki kısa hava durumu; dokununca günlük tahmin açılır.
class WeatherBadge extends StatefulWidget {
  const WeatherBadge({super.key});

  @override
  State<WeatherBadge> createState() => _WeatherBadgeState();
}

class _WeatherBadgeState extends State<WeatherBadge> {
  final _weather = LiveData(WeatherService.instance.watch);

  @override
  void dispose() {
    _weather.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _weather,
    builder: (context, _) {
      final weather = _weather.value;
      final failed = weather == null && _weather.error != null;
      return Semantics(
        button: weather != null || failed,
        label: switch (weather) {
          final weather? =>
            'Hava durumu, ${AppBrand.cityName}, '
                '${weather.temperature} derece, ${weather.kind.label}',
          null when failed => 'Hava durumu alınamadı. Yeniden dene',
          null => 'Hava durumu yükleniyor',
        },
        excludeSemantics: true,
        child: _CardButton(
          onTap: weather != null
              ? () => _showWeatherSheet(context, weather)
              : failed
              ? _weather.retry
              : null,
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                failed
                    ? Icons.refresh_rounded
                    : weather?.kind.icon(isDay: weather.isDay) ??
                          Icons.wb_cloudy_outlined,
                color: AppBrand.primaryDark,
                size: 26,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (weather != null)
                    Text(
                      '${weather.temperature}°',
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 17,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else if (failed)
                    const Text(
                      'Yenile',
                      style: TextStyle(
                        color: AppBrand.primaryDark,
                        fontSize: 13,
                        height: 17 / 13,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    const _ValuePlaceholder(width: 34, height: 17),
                  const SizedBox(height: 4),
                  const Text(
                    AppBrand.cityName,
                    style: TextStyle(fontSize: 11, color: AppBrand.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Döviz ve değerli maden şeridi; her değer kendi kutusunda.
class MarketTicker extends StatefulWidget {
  const MarketTicker({super.key});

  @override
  State<MarketTicker> createState() => _MarketTickerState();
}

class _MarketTickerState extends State<MarketTicker> {
  final _rates = LiveData(MarketService.instance.watch);

  @override
  void dispose() {
    _rates.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _rates,
    builder: (context, _) {
      final rates = _rates.value;
      final failed = rates == null && _rates.error != null;
      return _CardButton(
        onTap: failed ? _rates.retry : null,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.currency_exchange_rounded,
                  color: AppBrand.primaryDark,
                  size: 18,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Döviz & Değerli Madenler',
                    style: TextStyle(
                      color: AppBrand.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (rates != null)
                  Text(
                    shortDate(rates.date),
                    style: const TextStyle(color: AppBrand.muted, fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (failed) const _RatesFailed() else _RatesRow(rates),
          ],
        ),
      );
    },
  );
}

class _RatesFailed extends StatelessWidget {
  const _RatesFailed();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // Fiyat satırıyla aynı yükseklik; bilgi gelince kart oynamaz.
    constraints: const BoxConstraints(minHeight: 33),
    child: const Row(
      children: [
        Expanded(
          child: Text(
            'Fiyatlar şu an alınamıyor.',
            style: TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
        ),
        SizedBox(width: 10),
        Icon(Icons.refresh_rounded, color: AppBrand.primaryDark, size: 18),
        SizedBox(width: 4),
        Text(
          'Yenile',
          style: TextStyle(
            color: AppBrand.primaryDark,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _RatesRow extends StatelessWidget {
  const _RatesRow(this.rates);

  /// Boşsa değerlerin yerinde yükleniyor çubukları durur.
  final MarketRates? rates;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, (label, value)) in [
        ('USD', rates?.usd),
        ('EUR', rates?.eur),
        ('Gram Altın', rates?.goldGram),
        ('Gram Gümüş', rates?.silverGram),
      ].indexed) ...[
        if (index > 0)
          Container(
            width: 1,
            height: 30,
            margin: const EdgeInsets.symmetric(horizontal: 9),
            color: AppBrand.cardBorder,
          ),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OneLine(
                  label,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (value != null)
                  _OneLine(
                    shortLiraText(value),
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 14,
                      height: 16 / 14,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                else
                  const _ValuePlaceholder(width: 40, height: 16),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

/// Dar kutuda alt satıra geçmek yerine küçülen yazı.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, maxLines: 1, style: style),
  );
}

/// Ana sayfa kartı; [onTap] doluysa dokunulabilir.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.onTap,
    required this.padding,
    required this.child,
  });

  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Ink(
      decoration: homeCardDecoration,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class _ValuePlaceholder extends StatelessWidget {
  const _ValuePlaceholder({required this.width, required this.height});
  final double width;
  final double height;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Bilgi yükleniyor',
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7E6),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    ),
  );
}

extension on WeatherKind {
  IconData icon({bool isDay = true}) => switch (this) {
    WeatherKind.clear =>
      isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
    WeatherKind.fewClouds || WeatherKind.partlyCloudy =>
      isDay ? Icons.wb_cloudy_outlined : Icons.nights_stay_outlined,
    WeatherKind.cloudy => Icons.cloud_outlined,
    WeatherKind.fog => Icons.foggy,
    WeatherKind.drizzle ||
    WeatherKind.rain ||
    WeatherKind.showers => Icons.water_drop_outlined,
    WeatherKind.snow => Icons.ac_unit_rounded,
    WeatherKind.storm => Icons.thunderstorm_outlined,
  };
}

/// Şimdiki hava ve önümüzdeki günler.
Future<void> _showWeatherSheet(BuildContext context, CityWeather weather) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppBrand.card,
      builder: (_) => _WeatherSheet(weather),
    );

class _WeatherSheet extends StatelessWidget {
  const _WeatherSheet(this.weather);

  final CityWeather weather;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Hava Durumu',
            style: TextStyle(
              color: AppBrand.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${AppBrand.cityName} · saat ${clockTime(weather.time)}',
            style: const TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          _buildNow(),
          const SizedBox(height: 8),
          for (final (index, day) in weather.days.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppBrand.cardBorder),
            _DayRow(day, today: weather.time),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () =>
                  DirectionsService.instance.openPage(WeatherService.source),
              style: TextButton.styleFrom(
                foregroundColor: AppBrand.primaryDark,
                padding: EdgeInsets.zero,
                textStyle: const TextStyle(fontSize: 12),
              ),
              child: const Text('Hava verileri: Open-Meteo.com'),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildNow() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(
          weather.kind.icon(isDay: weather.isDay),
          color: AppBrand.primaryDark,
          size: 44,
        ),
        const SizedBox(width: 14),
        Text(
          '${weather.temperature}°',
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 38,
            height: 1.1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weather.kind.label,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hissedilen ${weather.feelsLike}°',
                style: const TextStyle(color: AppBrand.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.forecast, {required this.today});

  final DayForecast forecast;
  final DateTime today;

  /// "Bugün", "Yarın", sonrası gün adıyla: "28 Aralık Pazartesi".
  String get _name => switch (nearDay(forecast.day, today)) {
    final near when near != shortDate(forecast.day) => near,
    _ => longDate(forecast.day),
  };

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(forecast.kind.icon(), color: AppBrand.primaryDark, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  forecast.kind.label,
                  style: const TextStyle(color: AppBrand.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${forecast.high}°',
            semanticsLabel: 'en yüksek ${forecast.high} derece',
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${forecast.low}°',
            semanticsLabel: 'en düşük ${forecast.low} derece',
            style: const TextStyle(color: AppBrand.muted, fontSize: 15),
          ),
        ],
      ),
    ),
  );
}
