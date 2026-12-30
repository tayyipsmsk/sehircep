// P-15.3 – Hatlar, hat ayrıntısı ve yoldaki otobüsler

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/live_buses.dart';
import 'package:sehircep/screens/transport/transport_map.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/now_builder.dart';

/// Bir hattın güzergâhı, yoldaki otobüsleri, durakları ve sefer saatleri.
class TransportLineDetailScreen extends StatefulWidget {
  const TransportLineDetailScreen({
    super.key,
    required this.line,
    this.initialReturnTrip = false,
  });

  final TransitLine line;

  /// Durak ekranından dönüş yönündeki bir hat açıldığında `true` olur.
  final bool initialReturnTrip;

  @override
  State<TransportLineDetailScreen> createState() =>
      _TransportLineDetailScreenState();
}

class _TransportLineDetailScreenState extends State<TransportLineDetailScreen> {
  late bool _returnTrip = widget.initialReturnTrip;
  bool _showTimes = false;
  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// Seçili yönde yolda olan otobüsler.
  List<MovingBus> _buses(DateTime now) =>
      widget.line.busesAt(now, returnTrip: _returnTrip);

  /// Hattın bütün durakları; sağ alttaki düğme durağı kapatmaz.
  CameraFit get _wholeLine => fitPoints([
    for (final item in widget.line.route) item.stop.location,
  ], right: 70);

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    final stops = line.stopsFor(returnTrip: _returnTrip);
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: transportAppBar('Hat Detayı'),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: MapScrollPage(
              above: [
                AppPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TransportLineBadge(line.number, size: 54),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  line.name,
                                  style: const TextStyle(
                                    color: AppBrand.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${stops.first.name} → ${stops.last.name}',
                                  style: const TextStyle(
                                    color: AppBrand.muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          TransportInfoChip(
                            icon: Icons.place_outlined,
                            text: '${stops.length} durak',
                          ),
                          TransportInfoChip(
                            icon: Icons.schedule_rounded,
                            text: 'Her ${line.headwayMinutes} dk',
                          ),
                          TransportInfoChip(
                            icon: Icons.wb_twilight_rounded,
                            text:
                                '${clockLabel(line.firstDeparture)} – '
                                '${clockLabel(line.lastDeparture)}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TransportSegmented(
                  first: 'Gidiş',
                  second: 'Dönüş',
                  secondSelected: _returnTrip,
                  onChanged: (value) => setState(() => _returnTrip = value),
                ),
                const SizedBox(height: 12),
              ],
              map: _RouteMap(
                stops: stops,
                fit: _wholeLine,
                controller: _map,
                busesAt: _buses,
              ),
              below: [
                const SizedBox(height: 10),
                BusStatus(
                  busesAt: _buses,
                  countLabel: 'otobüs yolda',
                  emptyLabel: 'Şu anda yolda otobüs yok',
                ),
                const SizedBox(height: 10),
                _NextDeparture(line: line, returnTrip: _returnTrip),
                const SizedBox(height: 12),
                AppPanel(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TransportSegmented(
                        first: 'Duraklar',
                        second: 'Sefer Saatleri',
                        secondSelected: _showTimes,
                        onChanged: (value) =>
                            setState(() => _showTimes = value),
                      ),
                      const SizedBox(height: 12),
                      if (_showTimes)
                        _Timetable(line: line, from: stops.first.name)
                      else
                        _StopTimeline(line: line, returnTrip: _returnTrip),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kalkış durağından sıradaki sefer.
class _NextDeparture extends StatelessWidget {
  const _NextDeparture({required this.line, required this.returnTrip});

  final TransitLine line;
  final bool returnTrip;

  @override
  Widget build(BuildContext context) => NowBuilder(
    builder: (context, now) {
      final from = line.stopsFor(returnTrip: returnTrip).first;
      final times = line.nextArrivals(from, returnTrip: returnTrip, now: now);
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppBrand.softTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.departure_board_rounded,
              color: AppBrand.primaryDark,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sıradaki kalkış',
                    style: TextStyle(
                      color: AppBrand.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${from.name} durağından',
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            WaitTime(times: times, now: now),
          ],
        ),
      );
    },
  );
}

/// Duraklar sekmesi: durağa gelecek ilk otobüse kalan süreler ve yoldaki
/// otobüslerin hangi iki durak arasında olduğu.
class _StopTimeline extends StatelessWidget {
  const _StopTimeline({required this.line, required this.returnTrip});

  final TransitLine line;
  final bool returnTrip;

  @override
  Widget build(BuildContext context) => NowBuilder(
    every: NowBuilder.live,
    builder: (context, now) {
      final buses = line.busesAt(now, returnTrip: returnTrip);
      final stops = line.stopsFor(returnTrip: returnTrip);
      return Column(
        children: [
          for (final (i, stop) in stops.indexed) ...[
            _StopRow(
              name: stop.name,
              time: line
                  .nextArrivals(
                    stop,
                    returnTrip: returnTrip,
                    now: now,
                    count: 1,
                    includeLastStop: true,
                  )
                  .first,
              now: now,
              first: i == 0,
              last: i == stops.length - 1,
            ),
            // Listenin yönü otobüsün yönüdür: geriden gelen önce yazılır.
            for (final bus in buses.reversed)
              if (bus.nextIndex == i + 1) _BusRow(bus: bus, now: now),
          ],
          const SizedBox(height: 6),
          const SampleNote(
            'Süreler, durağa gelecek ilk otobüse göredir. Süreler ve '
            'otobüslerin yeri sefer saatlerinden hesaplanır.',
          ),
        ],
      );
    },
  );
}

/// İki durak arasındaki otobüs.
class _BusRow extends StatelessWidget {
  const _BusRow({required this.bus, required this.now});

  final MovingBus bus;
  final DateTime now;

  @override
  Widget build(BuildContext context) => _TimelineRow(
    dot: const BusIcon(size: 26),
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: busColor.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        approachLabel(bus, now),
        style: const TextStyle(
          color: AppBrand.ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Dikey güzergâh çizgisi üzerinde bir satır. Uzun adlar iki satıra kayabilir;
/// satır gerekirse uzar ve çizgi kesintisiz devam eder.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.dot,
    required this.child,
    this.first = false,
    this.last = false,
  });

  final Widget dot;
  final Widget child;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 26,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  for (final hidden in [first, last])
                    Expanded(
                      child: Container(
                        width: 3,
                        color: hidden
                            ? Colors.transparent
                            : AppBrand.primaryDark.withValues(alpha: .3),
                      ),
                    ),
                ],
              ),
              dot,
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    ),
  );
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.name,
    required this.time,
    required this.now,
    required this.first,
    required this.last,
  });

  final String name;

  /// Durağa gelecek ilk otobüsün saati.
  final DateTime time;
  final DateTime now;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final end = first || last;
    final wait = waitLabel(time, now);
    final clock = clockTime(time);
    return _TimelineRow(
      first: first,
      last: last,
      dot: Container(
        width: end ? 16 : 12,
        height: end ? 16 : 12,
        decoration: BoxDecoration(
          color: end ? AppBrand.primaryDark : AppBrand.card,
          shape: BoxShape.circle,
          border: Border.all(color: AppBrand.primaryDark, width: 3),
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: AppBrand.ink,
                      fontSize: 14.5,
                      fontWeight: end ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  if (end)
                    Text(
                      first ? 'Kalkış durağı' : 'Son durak',
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  wait,
                  style: const TextStyle(
                    color: AppBrand.primaryDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                // Bir saatten uzak otobüsün süresi zaten saat olarak yazılır.
                if (wait != clock)
                  Text(
                    clock,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 11.5,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Saat satırları ve dakikalarla sefer çizelgesi.
class _Timetable extends StatelessWidget {
  const _Timetable({required this.line, required this.from});

  final TransitLine line;
  final String from;

  @override
  Widget build(BuildContext context) {
    final hours = line.departuresByHour;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _TimeSummary(
              label: 'İlk sefer',
              value: clockLabel(line.firstDeparture),
            ),
            _TimeSummary(
              label: 'Son sefer',
              value: clockLabel(line.lastDeparture),
            ),
            _TimeSummary(label: 'Sıklık', value: '${line.headwayMinutes} dk'),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Kalkış: $from · Her gün',
          style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        for (final entry in hours.entries)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppBrand.cardBorder)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    entry.key.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 14,
                    children: [
                      for (final minute in entry.value)
                        Text(
                          minute.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            color: AppBrand.ink,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const SampleNote('Örnek sefer saatleri gösterilmektedir.'),
      ],
    );
  }
}

class _TimeSummary extends StatelessWidget {
  const _TimeSummary({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppBrand.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppBrand.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Hattın durakları, güzergâhı ve yoldaki otobüsleri.
class _RouteMap extends StatelessWidget {
  const _RouteMap({
    required this.stops,
    required this.fit,
    required this.controller,
    required this.busesAt,
  });

  final List<TransitStop> stops;
  final CameraFit fit;
  final MapController controller;
  final BusesAt busesAt;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        'Güzergâh haritası: ${stops.first.name} ile ${stops.last.name} arası, '
        '${stops.length} durak',
    child: SizedBox(
      height: 280,
      child: Stack(
        children: [
          CityMap(
            controller: controller,
            center: stops.first.location,
            fit: fit,
            layers: [
              routeLayer(stops),
              MarkerLayer(
                markers: [
                  for (final (i, stop) in stops.indexed)
                    routeDot(stop, end: i == 0 || i == stops.length - 1),
                  stopLabel(stops.first),
                  stopLabel(stops.last),
                ],
              ),
              BusLayer(busesAt),
            ],
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: MapRoundButton(
              icon: Icons.zoom_out_map_rounded,
              tooltip: 'Hattın tamamını göster',
              onPressed: () => controller.fitCamera(fit),
            ),
          ),
        ],
      ),
    ),
  );
}
