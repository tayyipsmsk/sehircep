import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/transport/transport_samples.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Bir hattın güzergâhı, durakları ve sefer saatleri.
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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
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
                                  '${stops.first} → ${stops.last}',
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
                            text: '${line.stops.length} durak',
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
                _RouteMap(line: line, returnTrip: _returnTrip),
                const SizedBox(height: 10),
                const _LiveNote(),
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
                        _Timetable(line: line, from: stops.first)
                      else
                        for (var i = 0; i < stops.length; i++)
                          _StopRow(
                            name: stops[i],
                            first: i == 0,
                            last: i == stops.length - 1,
                          ),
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

class _LiveNote extends StatelessWidget {
  const _LiveNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.sensors_rounded, color: AppBrand.primaryDark, size: 21),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Canlı araç konumu',
                style: TextStyle(
                  color: AppBrand.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Araçların anlık konumu, ulaşım verisi bağlandığında '
                'haritada gösterilecek.',
                style: TextStyle(
                  color: AppBrand.muted,
                  fontSize: 12.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Duraklar sekmesinde dikey çizgiyle bağlanan durak satırı.
class _StopRow extends StatelessWidget {
  const _StopRow({required this.name, required this.first, required this.last});

  final String name;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final end = first || last;
    // Uzun durak adları iki satıra kayabilir; satır en az 54 px olur,
    // gerekirse uzar ve dikey çizgi kesintisiz devam eder.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 26,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: first ? 27 : 0,
                    bottom: last ? 27 : 0,
                    child: Container(
                      width: 3,
                      color: AppBrand.primaryDark.withValues(alpha: .3),
                    ),
                  ),
                  Container(
                    width: end ? 16 : 12,
                    height: end ? 16 : 12,
                    decoration: BoxDecoration(
                      color: end ? AppBrand.primaryDark : AppBrand.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppBrand.primaryDark, width: 3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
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
            ),
          ],
        ),
      ),
    );
  }
}

/// Saat satırları ve dakikalarla örnek sefer çizelgesi.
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
          'Kalkış: $from · Hafta içi',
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

/// Örnek harita üzerinde hattın şematik güzergâhı.
class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.line, required this.returnTrip});

  final TransitLine line;
  final bool returnTrip;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/transport_route_map.png',
              fit: BoxFit.cover,
            ),
            Positioned.fill(
              child: CustomPaint(painter: _RoutePainter(reverse: returnTrip)),
            ),
            const Positioned(
              top: 12,
              left: 12,
              child: _MapPill('Örnek gösterim'),
            ),
            Positioned(
              left: constraints.maxWidth * .27,
              top: constraints.maxHeight * .50,
              child: const _ExampleBus(),
            ),
            Positioned(
              left: constraints.maxWidth * .61,
              top: constraints.maxHeight * .29,
              child: const _ExampleBus(),
            ),
            Positioned(left: 8, bottom: 12, child: _MapLabel(line.stops.first)),
            Positioned(
              right: 8,
              top: constraints.maxHeight * .30,
              child: _MapLabel(line.stops.last),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MapPill extends StatelessWidget {
  const _MapPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: AppBrand.primaryDark,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ExampleBus extends StatelessWidget {
  const _ExampleBus();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      boxShadow: const [BoxShadow(color: Color(0x30000000), blurRadius: 4)],
    ),
    child: const Icon(
      Icons.directions_bus_filled_rounded,
      color: AppBrand.primaryDark,
      size: 20,
    ),
  );
}

class _MapLabel extends StatelessWidget {
  const _MapLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 112),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppBrand.ink,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.reverse});

  final bool reverse;

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(size.width * .11, size.height * .76),
      Offset(size.width * .29, size.height * .67),
      Offset(size.width * .45, size.height * .55),
      Offset(size.width * .64, size.height * .47),
      Offset(size.width * .85, size.height * .28),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppBrand.primaryDark
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 6, Paint()..color = AppBrand.primaryDark);
      canvas.drawCircle(point, 3, Paint()..color = Colors.white);
    }
    final end = reverse ? points.first : points.last;
    final arrow = TextPainter(
      text: const TextSpan(
        text: '➤',
        style: TextStyle(color: AppBrand.primaryDark, fontSize: 20),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    arrow.paint(canvas, end.translate(-10, -26));
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      reverse != oldDelegate.reverse;
}
