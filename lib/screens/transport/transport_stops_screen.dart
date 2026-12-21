import 'package:flutter/material.dart';

import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/transport/transport_line_detail.dart';
import 'package:sehircep/screens/transport/transport_samples.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Durağa gelen bir hat: yönü ve örnek varış süresi.
class _Arrival {
  const _Arrival(this.line, {required this.returnTrip, required this.minutes});

  final TransitLine line;
  final bool returnTrip;
  final int minutes;
}

/// Biniş (ve isteğe bağlı iniş) durağı seçilerek gelen hatlar listelenir.
class TransportStopsScreen extends StatefulWidget {
  const TransportStopsScreen({super.key});

  @override
  State<TransportStopsScreen> createState() => _TransportStopsScreenState();
}

class _TransportStopsScreenState extends State<TransportStopsScreen> {
  final _search = TextEditingController();
  final _resultsKey = GlobalKey();
  String _query = '';
  TransitStop? _boarding;
  TransitStop? _destination;
  bool _selectDestination = false;
  bool _showResults = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(TransitStop stop) {
    if ((_selectDestination && _boarding == stop) ||
        (!_selectDestination && _destination == stop)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Biniş ve iniş durakları farklı olmalı.'),
          ),
        );
      return;
    }
    setState(() {
      if (_selectDestination) {
        _destination = stop;
      } else {
        _boarding = stop;
        // Biniş seçildikten sonra sıradaki seçim iniş durağıdır.
        if (_destination == null) _selectDestination = true;
      }
      _showResults = false;
      _query = '';
      _search.clear();
    });
    FocusScope.of(context).unfocus();
  }

  /// Seçilen durağa gelen hatlar, en yakın varıştan başlayarak.
  List<_Arrival> get _arrivals {
    final boarding = _boarding;
    if (boarding == null) return const [];
    final result = <_Arrival>[];
    for (final line in transitLines) {
      final from = line.stops.indexOf(boarding.name);
      if (from == -1) continue;
      final directions = <bool>[];
      if (_destination != null) {
        final to = line.stops.indexOf(_destination!.name);
        if (to == -1) continue;
        directions.add(to < from);
      } else {
        if (from < line.stops.length - 1) directions.add(false);
        if (from > 0) directions.add(true);
      }
      for (final returnTrip in directions) {
        var minutes =
            (line.sampleArrivalMinutes + (returnTrip ? 6 : 0) + from * 3) %
            line.headwayMinutes;
        if (minutes == 0) minutes = line.headwayMinutes;
        result.add(_Arrival(line, returnTrip: returnTrip, minutes: minutes));
      }
    }
    return result..sort((a, b) => a.minutes.compareTo(b.minutes));
  }

  void _showArrivals() {
    FocusScope.of(context).unfocus();
    setState(() => _showResults = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _resultsKey.currentContext == null) return;
      Scrollable.ensureVisible(
        _resultsKey.currentContext!,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = searchKey(_query);
    final matches = transitStops
        .where((stop) => searchKey(stop.name).contains(query))
        .toList();
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: transportAppBar('Duraklar'),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: transportSearchDecoration('Durak ara'),
                ),
                if (query.isNotEmpty)
                  AppPanel(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: matches.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: Text(
                              'Bu adla bir durak bulunamadı.',
                              style: TextStyle(color: AppBrand.muted),
                            ),
                          )
                        : Material(
                            type: MaterialType.transparency,
                            child: Column(
                              children: [
                                for (final stop in matches)
                                  ListTile(
                                    leading: const Icon(
                                      Icons.place_outlined,
                                      color: AppBrand.primaryDark,
                                    ),
                                    title: Text(
                                      stop.name,
                                      style: const TextStyle(
                                        color: AppBrand.ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      _selectDestination
                                          ? 'İniş durağı olarak seç'
                                          : 'Biniş durağı olarak seç',
                                    ),
                                    onTap: () => _select(stop),
                                  ),
                              ],
                            ),
                          ),
                  ),
                const SizedBox(height: 12),
                _StopsMap(
                  boarding: _boarding,
                  destination: _destination,
                  showRoute:
                      _boarding != null &&
                      _destination != null &&
                      _arrivals.isNotEmpty,
                  onSelect: _select,
                ),
                const SizedBox(height: 8),
                Text(
                  _selectDestination
                      ? 'Haritadan veya aramadan iniş durağını seçin.'
                      : 'Haritadan veya aramadan biniş durağını seçin.',
                  style: const TextStyle(color: AppBrand.muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                _StopField(
                  title: 'Biniş durağı',
                  value: _boarding?.name ?? 'Haritadan seçin',
                  icon: Icons.directions_bus_rounded,
                  selected: !_selectDestination,
                  onTap: () => setState(() => _selectDestination = false),
                  onClear: _boarding == null
                      ? null
                      : () => setState(() {
                          _boarding = null;
                          _selectDestination = false;
                          _showResults = false;
                        }),
                ),
                const SizedBox(height: 10),
                _StopField(
                  title: 'İniş durağı (isteğe bağlı)',
                  value: _destination?.name ?? 'Haritadan seçin',
                  icon: Icons.flag_rounded,
                  selected: _selectDestination,
                  onTap: () => setState(() => _selectDestination = true),
                  onClear: _destination == null
                      ? null
                      : () => setState(() {
                          _destination = null;
                          _showResults = false;
                        }),
                ),
                const SizedBox(height: 12),
                const SampleNote(
                  'Biniş durağını seçmeniz yeterli. İniş durağı da seçerseniz '
                  'yalnızca o yöne giden hatlar listelenir.',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppBrand.primaryDark,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _boarding == null ? null : _showArrivals,
                    icon: const Icon(Icons.directions_bus_rounded),
                    label: const Text(
                      'Durağa Gelen Otobüsleri Gör',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                if (_showResults) ...[
                  const SizedBox(height: 16),
                  _ArrivalsPanel(
                    key: _resultsKey,
                    stop: _boarding!.name,
                    arrivals: _arrivals,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrivalsPanel extends StatelessWidget {
  const _ArrivalsPanel({super.key, required this.stop, required this.arrivals});

  final String stop;
  final List<_Arrival> arrivals;

  @override
  Widget build(BuildContext context) => AppPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gelen Otobüsler',
          style: TextStyle(
            color: AppBrand.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$stop durağı',
          style: const TextStyle(color: AppBrand.muted, fontSize: 13),
        ),
        if (arrivals.isEmpty)
          const EmptyStateView(
            icon: Icons.alt_route_rounded,
            title: 'Bu duraklar arasında hat yok',
            message:
                'Başka bir iniş durağı seçin ya da yalnızca biniş '
                'durağıyla arayın.',
          )
        else ...[
          const SizedBox(height: 10),
          for (final arrival in arrivals) _ArrivalRow(arrival: arrival),
          const SizedBox(height: 8),
          const SampleNote(
            'Örnek varış süreleri gösterilmektedir; canlı veri bağlandığında '
            'güncellenecek.',
          ),
        ],
      ],
    ),
  );
}

class _ArrivalRow extends StatelessWidget {
  const _ArrivalRow({required this.arrival});

  final _Arrival arrival;

  @override
  Widget build(BuildContext context) {
    final line = arrival.line;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransportLineDetailScreen(
            line: line,
            initialReturnTrip: arrival.returnTrip,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppBrand.cardBorder)),
        ),
        child: Row(
          children: [
            TransportLineBadge(line.number, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.name,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    line.directionLabel(returnTrip: arrival.returnTrip),
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${arrival.minutes} dk',
                  style: const TextStyle(
                    color: AppBrand.primaryDark,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'sonraki ${arrival.minutes + line.headwayMinutes} dk',
                  style: const TextStyle(color: AppBrand.muted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Durakların seçildiği örnek harita.
class _StopsMap extends StatelessWidget {
  const _StopsMap({
    required this.boarding,
    required this.destination,
    required this.showRoute,
    required this.onSelect,
  });

  final TransitStop? boarding;
  final TransitStop? destination;
  final bool showRoute;
  final ValueChanged<TransitStop> onSelect;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 240,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/transport_route_map.png',
              fit: BoxFit.cover,
            ),
            if (showRoute)
              Positioned.fill(
                child: CustomPaint(
                  painter: _ExampleRoutePainter(boarding!, destination!),
                ),
              ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppBrand.softTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Örnek harita',
                  style: TextStyle(
                    color: AppBrand.primaryDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            for (final stop in transitStops)
              Positioned(
                left: (constraints.maxWidth * stop.x - 47).clamp(
                  2.0,
                  constraints.maxWidth - 96,
                ),
                top: constraints.maxHeight * stop.y - 46,
                child: Container(
                  width: 94,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .92),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    stop.name,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            for (final stop in transitStops)
              Positioned(
                left: constraints.maxWidth * stop.x - 21,
                top: constraints.maxHeight * stop.y - 21,
                child: _StopPin(
                  stop: stop,
                  selected: stop == boarding || stop == destination,
                  isDestination: stop == destination,
                  onTap: () => onSelect(stop),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _StopPin extends StatelessWidget {
  const _StopPin({
    required this.stop,
    required this.selected,
    required this.isDestination,
    required this.onTap,
  });

  final TransitStop stop;
  final bool selected;
  final bool isDestination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: stop.name,
    child: Semantics(
      button: true,
      label: '${stop.name} durağını seç',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: selected ? AppBrand.primaryDark : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppBrand.primaryDark, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x30000000), blurRadius: 4),
            ],
          ),
          child: Icon(
            isDestination ? Icons.flag_rounded : Icons.directions_bus_rounded,
            color: selected ? Colors.white : AppBrand.primaryDark,
            size: 22,
          ),
        ),
      ),
    ),
  );
}

/// Yalnızca örnek duraklar arasındaki şematik bağlantıyı çizer.
class _ExampleRoutePainter extends CustomPainter {
  const _ExampleRoutePainter(this.start, this.end);

  final TransitStop start;
  final TransitStop end;

  @override
  void paint(Canvas canvas, Size size) {
    Offset point(TransitStop stop) =>
        Offset(size.width * stop.x, size.height * stop.y);
    final hub = transitStops[1];
    final path = Path()..moveTo(point(start).dx, point(start).dy);
    // Her iki örnek hat da Belediye üzerinden geçer.
    if (start != hub && end != hub) {
      path.lineTo(point(hub).dx, point(hub).dy);
    }
    path.lineTo(point(end).dx, point(end).dy);
    for (final (color, width) in [
      (Colors.white, 9.0),
      (AppBrand.primaryDark, 5.0),
    ]) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExampleRoutePainter oldDelegate) =>
      start != oldDelegate.start || end != oldDelegate.end;
}

class _StopField extends StatelessWidget {
  const _StopField({
    required this.title,
    required this.value,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.onClear,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: selected ? AppBrand.primaryDark : AppBrand.cardBorder,
        width: selected ? 1.6 : 1,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            TintedIcon(icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: AppBrand.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              IconButton(
                tooltip: '$title temizle',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, color: AppBrand.muted),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
          ],
        ),
      ),
    ),
  );
}
