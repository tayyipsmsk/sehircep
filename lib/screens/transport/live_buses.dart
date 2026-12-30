// P-15.3 – Hatlar, hat ayrıntısı ve yoldaki otobüsler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/transport_map.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/now_builder.dart';

/// Verilen anda gösterilecek otobüsler.
typedef BusesAt = List<MovingBus> Function(DateTime now);

/// Haritada her saniye ilerleyen otobüsler. Dokunma altlarındaki durağa geçer.
class BusLayer extends StatelessWidget {
  const BusLayer(this.busesAt, {super.key});

  final BusesAt busesAt;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: NowBuilder(
      every: NowBuilder.live,
      builder: (context, now) => MarkerLayer(
        markers: [for (final bus in busesAt(now)) busMarker(bus)],
      ),
    ),
  );
}

/// Haritanın altındaki bilgi: kaç otobüs yolda ya da yaklaşıyor.
class BusStatus extends StatelessWidget {
  const BusStatus({
    super.key,
    required this.busesAt,
    required this.countLabel,
    required this.emptyLabel,
  });

  final BusesAt busesAt;

  /// Otobüs sayısının yanındaki yazı, ör. "otobüs yolda".
  final String countLabel;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) => NowBuilder(
    every: NowBuilder.live,
    builder: (context, now) {
      final count = busesAt(now).length;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppBrand.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppBrand.cardBorder),
        ),
        child: Row(
          children: [
            BusIcon(active: count > 0),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                count == 0 ? emptyLabel : '$count $countLabel',
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Otobüslerin listelerdeki simgesi.
class BusIcon extends StatelessWidget {
  const BusIcon({super.key, this.size = 30, this.active = true});

  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: active ? busColor : AppBrand.muted,
    child: Icon(
      Icons.directions_bus_rounded,
      color: Colors.white,
      size: size * .6,
    ),
  );
}

/// Otobüsün sıradaki durağa uzaklığı, ör. "Kızılay durağına 2 dk".
String approachLabel(MovingBus bus, DateTime now) {
  final wait = waitLabel(bus.arrivalAt(bus.nextStop), now);
  return wait == 'Şimdi'
      ? '${bus.nextStop.name} durağına varıyor'
      : '${bus.nextStop.name} durağına $wait';
}
