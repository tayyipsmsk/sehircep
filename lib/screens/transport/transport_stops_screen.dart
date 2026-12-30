// P-15.4 – Duraklar

import 'package:flutter/material.dart';

import 'package:sehircep/core/distance_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/live_buses.dart';
import 'package:sehircep/screens/transport/stop_list_sheet.dart';
import 'package:sehircep/screens/transport/transport_line_detail.dart';
import 'package:sehircep/screens/transport/transport_map.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/now_builder.dart';

/// Biniş (ve isteğe bağlı iniş) durağı seçilerek gelen hatlar listelenir.
class TransportStopsScreen extends StatelessWidget {
  const TransportStopsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: transportAppBar('Duraklar'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: TransitNetworkView(
            builder: (context, network) => _StopPlanner(network),
          ),
        ),
      ),
    ),
  );
}

class _StopPlanner extends StatefulWidget {
  const _StopPlanner(this.network);

  final TransitNetwork network;

  @override
  State<_StopPlanner> createState() => _StopPlannerState();
}

class _StopPlannerState extends State<_StopPlanner> {
  final _map = MapController();
  TransitStop? _boarding;
  TransitStop? _destination;
  LatLng? _userPoint;
  bool _selectDestination = false;
  bool _locating = false;

  TransitNetwork get _network => widget.network;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  void _select(TransitStop stop, {bool asDestination = false}) {
    if (stop == (asDestination ? _boarding : _destination)) {
      _message('Biniş ve iniş durakları farklı olmalı.');
      return;
    }
    setState(() {
      if (asDestination) {
        _destination = stop;
      } else {
        _boarding = stop;
        // Biniş seçildikten sonra sıradaki seçim iniş durağıdır.
        if (_destination == null) _selectDestination = true;
      }
    });
    // Durak, güzergâh ve yaklaşan otobüslerin hepsi görünür. Zaten
    // görünüyorlarsa harita oynatılmaz. Sağ alttaki konum düğmesi için yer
    // bırakılır.
    const right = 84.0;
    final route = _route;
    final points = [
      stop.location,
      for (final item in route) item.location,
      for (final bus in _buses(NowBuilder.now())) bus.location,
    ];
    if (route.isEmpty && showsPoints(_map.camera, points, right: right)) {
      return;
    }
    // Güzergâh yokken yakınlaşılmaz; öbür duraklar da seçilebilsin.
    _map.fitCamera(
      route.isEmpty
          ? fitPoints(points, right: right, maxZoom: _map.camera.zoom)
          : fitPoints(points, right: right),
    );
  }

  void _clear({required bool destination}) {
    setState(() {
      if (destination) {
        _destination = null;
      } else {
        _boarding = null;
        _selectDestination = false;
      }
    });
  }

  /// Alana dokununca durak listesi açılır. Liste kapatılsa da bu alan seçili
  /// kalır; durak haritadan da seçilebilir.
  Future<void> _openList({required bool asDestination}) async {
    setState(() => _selectDestination = asDestination);
    final stop = await showStopListSheet(
      context,
      title: asDestination ? 'İniş Durağı Seçin' : 'Biniş Durağı Seçin',
      network: _network,
      selected: asDestination ? _destination : _boarding,
      excluded: asDestination ? _boarding : _destination,
    );
    if (stop != null && mounted) _select(stop, asDestination: asDestination);
  }

  /// Telefonun konumuna en yakın durağı biniş durağı yapar.
  Future<void> _selectNearest() async {
    setState(() => _locating = true);
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      final nearest = _network.nearestTo(point)!;
      setState(() => _userPoint = point);
      if (nearest.stop == _destination) setState(() => _destination = null);
      _select(nearest.stop);
      _message(
        'Size en yakın durak: ${nearest.stop.name} '
        '(${distanceLabel(nearest.meters)})',
      );
    } on LocationFailure catch (failure) {
      if (mounted) _message(failure.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Biniş durağına yaklaşan otobüsler.
  List<MovingBus> _buses(DateTime now) => _boarding == null
      ? const []
      : _network.busesTowards(_boarding!, to: _destination, now: now);

  List<StopArrival> _arrivals(DateTime now) => _boarding == null
      ? const []
      : _network.arrivalsAt(_boarding!, to: _destination, now: now);

  /// Biniş ve iniş arasındaki duraklar, ilk gelen hattın güzergâhında. İki
  /// durak seçilmediyse ya da aralarında hat yoksa boştur.
  List<TransitStop> get _route {
    if (_destination == null) return const [];
    final first = _arrivals(NowBuilder.now()).firstOrNull;
    if (first == null) return const [];
    final stops = first.line.stopsFor(returnTrip: first.returnTrip);
    return stops.sublist(
      stops.indexOf(_boarding!),
      stops.indexOf(_destination!) + 1,
    );
  }

  @override
  Widget build(BuildContext context) => MapScrollPage(
    above: [
      _StopField(
        title: 'Biniş durağı',
        value: _boarding?.name,
        icon: Icons.directions_bus_rounded,
        selected: !_selectDestination,
        onTap: () => _openList(asDestination: false),
        onClear: _boarding == null ? null : () => _clear(destination: false),
      ),
      const SizedBox(height: 10),
      _StopField(
        title: 'İniş durağı (isteğe bağlı)',
        value: _destination?.name,
        icon: Icons.flag_rounded,
        selected: _selectDestination,
        onTap: () => _openList(asDestination: true),
        onClear: _destination == null ? null : () => _clear(destination: true),
      ),
      const SizedBox(height: 10),
      Text(
        _boarding != null && _destination != null
            ? 'Durakları listeden veya haritadan değiştirebilirsiniz.'
            : _selectDestination
            ? 'Listeden veya haritadan iniş durağını seçin.'
            : 'Listeden veya haritadan biniş durağını seçin.',
        style: const TextStyle(color: AppBrand.muted, fontSize: 13),
      ),
      const SizedBox(height: 10),
    ],
    map: _stopsMap(),
    below: [
      const SizedBox(height: 10),
      if (_boarding case final stop?) ...[
        BusStatus(
          busesAt: _buses,
          countLabel: 'otobüs yaklaşıyor',
          emptyLabel: 'Şu anda yaklaşan otobüs yok',
        ),
        const SizedBox(height: 12),
        NowBuilder(
          every: NowBuilder.live,
          builder: (context, now) => _ArrivalsPanel(
            stop: stop,
            arrivals: _arrivals(now),
            buses: _buses(now),
            now: now,
          ),
        ),
      ] else
        const SampleNote(
          'Biniş durağını seçince o durağa gelen otobüsler burada listelenir '
          've haritada görünür. İniş durağı da seçerseniz yalnızca o yöne '
          'gidenler listelenir.',
        ),
    ],
  );

  Widget _stopsMap() {
    final route = _route;
    final chosen = [?_boarding, ?_destination];
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          CityMap(
            controller: _map,
            center: AppBrand.mapCenter,
            // Şehir merkezi; uzaktaki duraklar kaydırarak ya da listeden
            // bulunur, merkezdekiler üst üste binmez.
            zoom: 12.7,
            layers: [
              if (route.isNotEmpty) routeLayer(route),
              MarkerLayer(
                markers: [
                  if (_userPoint case final point?) userMarker(point),
                  // Seçilen duraklar en üstte kalsın diye en son çizilir.
                  for (final stop in _network.stops)
                    if (!chosen.contains(stop)) _pin(stop),
                  for (final stop in chosen) ...[_pin(stop), stopLabel(stop)],
                ],
              ),
              BusLayer(_buses),
            ],
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: MapRoundButton(
              icon: Icons.near_me_rounded,
              tooltip: 'En yakın durağı seç',
              busy: _locating,
              onPressed: _selectNearest,
            ),
          ),
        ],
      ),
    );
  }

  Marker _pin(TransitStop stop) => stopPin(
    stop,
    selected: stop == _boarding || stop == _destination,
    isDestination: stop == _destination,
    onTap: () => _select(stop, asDestination: _selectDestination),
  );
}

class _ArrivalsPanel extends StatelessWidget {
  const _ArrivalsPanel({
    required this.stop,
    required this.arrivals,
    required this.buses,
    required this.now,
  });

  final TransitStop stop;
  final List<StopArrival> arrivals;
  final List<MovingBus> buses;
  final DateTime now;

  @override
  Widget build(BuildContext context) => AppPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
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
                    '${stop.name} durağı',
                    style: const TextStyle(color: AppBrand.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => openDirections(context, stop.location),
              style: TextButton.styleFrom(
                foregroundColor: AppBrand.primaryDark,
              ),
              icon: const Icon(Icons.directions_outlined, size: 19),
              label: const Text('Yol Tarifi'),
            ),
          ],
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
          for (final arrival in arrivals)
            _ArrivalRow(
              arrival: arrival,
              now: now,
              // Bu hattın durağa yaklaşan bütün otobüsleri, yakından uzağa.
              approaching: [
                for (final bus in buses)
                  if (bus.line == arrival.line &&
                      bus.returnTrip == arrival.returnTrip)
                    _ApproachingBus(
                      bus: bus,
                      wait: waitLabel(bus.arrivalAt(stop), now),
                    ),
              ],
            ),
          const SizedBox(height: 8),
          const SampleNote(
            'Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır; '
            'trafiğe göre değişebilir.',
          ),
        ],
      ],
    ),
  );
}

/// Durağa yaklaşan bir otobüs: sıradaki durağı ve kalan süre.
class _ApproachingBus extends StatelessWidget {
  const _ApproachingBus({required this.bus, required this.wait});

  final MovingBus bus;
  final String wait;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 54, top: 8),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: busColor.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        const BusIcon(size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Sıradaki durak: ${bus.nextStop.name}',
            style: const TextStyle(color: AppBrand.ink, fontSize: 12.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          wait,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

/// Durağa gelen hat ve yaklaşan otobüsleri; dokununca hat ayrıntısı açılır.
class _ArrivalRow extends StatelessWidget {
  const _ArrivalRow({
    required this.arrival,
    required this.now,
    required this.approaching,
  });

  final StopArrival arrival;
  final DateTime now;
  final List<Widget> approaching;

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
        child: Column(
          children: [
            Row(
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
                WaitTime(times: arrival.times, now: now),
              ],
            ),
            ...approaching,
          ],
        ),
      ),
    );
  }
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
  final String? value;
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
                    value ?? 'Durak seçin',
                    style: TextStyle(
                      color: value == null ? AppBrand.muted : AppBrand.ink,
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
              ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppBrand.primaryDark,
              size: 28,
            ),
          ],
        ),
      ),
    ),
  );
}
