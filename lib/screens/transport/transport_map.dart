// P-15.3 – Hatlar, hat ayrıntısı ve yoldaki otobüsler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/widgets/city_map.dart';

/// Ulaşım haritalarının ortak parçaları: durak işareti, durak adı, güzergâh.

/// Harita kenarında bırakılan boşluk: üstte harita telifi, işaretlerin üstünde
/// durak adı için yer kalır. Haritanın sağında düğme varsa [right] büyütülür.
EdgeInsets _mapPadding(double right) => EdgeInsets.fromLTRB(34, 52, right, 26);

/// Verilen noktaların tamamını gösteren görünüm.
CameraFit fitPoints(
  List<LatLng> points, {
  double right = 34,
  double maxZoom = 15,
}) => CameraFit.coordinates(
  coordinates: points,
  padding: _mapPadding(right),
  maxZoom: maxZoom,
);

/// Noktaların tamamı, işaretleri kesilmeden haritada görünüyor mu?
bool showsPoints(MapCamera camera, List<LatLng> points, {double right = 34}) {
  final visible = _mapPadding(right)
      .deflateRect(Offset.zero & camera.nonRotatedSize);
  return points.every(
    (point) => visible.contains(camera.latLngToScreenOffset(point)),
  );
}

/// Ortasında harita olan, kaydırılabilir ekran. Parmak haritadayken sayfa
/// değil harita kayar. Harita ekran dışına çıksa da açık kalmalıdır; bu yüzden
/// liste değil, tek sütundur.
class MapScrollPage extends StatefulWidget {
  const MapScrollPage({
    super.key,
    required this.above,
    required this.map,
    required this.below,
  });

  final List<Widget> above;
  final Widget map;
  final List<Widget> below;

  @override
  State<MapScrollPage> createState() => _MapScrollPageState();
}

class _MapScrollPageState extends State<MapScrollPage> {
  bool _touchingMap = false;

  void _touch(bool value) => setState(() => _touchingMap = value);

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: SingleChildScrollView(
      physics: _touchingMap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...widget.above,
          Listener(
            onPointerDown: (_) => _touch(true),
            onPointerUp: (_) => _touch(false),
            onPointerCancel: (_) => _touch(false),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: widget.map,
            ),
          ),
          ...widget.below,
        ],
      ),
    ),
  );
}

/// Durakları sırayla birleştiren çizgi. Gerçek yol çizimi değildir; durak
/// sırasını gösterir.
PolylineLayer routeLayer(List<TransitStop> stops) => PolylineLayer(
  polylines: [
    Polyline(
      points: [for (final stop in stops) stop.location],
      color: AppBrand.primaryDark,
      strokeWidth: 5,
      borderColor: Colors.white,
      borderStrokeWidth: 2,
    ),
  ],
);

/// Güzergâh üzerindeki küçük durak noktası.
Marker routeDot(TransitStop stop, {required bool end}) => Marker(
  point: stop.location,
  width: end ? 18 : 13,
  height: end ? 18 : 13,
  child: Container(
    decoration: BoxDecoration(
      color: end ? AppBrand.primaryDark : Colors.white,
      shape: BoxShape.circle,
      border: Border.all(
        color: end ? Colors.white : AppBrand.primaryDark,
        width: 3,
      ),
    ),
  ),
);

/// Durağın üstünde duran ad etiketi.
Marker stopLabel(TransitStop stop) => Marker(
  point: stop.location,
  width: 150,
  height: 44,
  alignment: Alignment.topCenter,
  child: IgnorePointer(
    child: Align(
      alignment: Alignment.topCenter,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Color(0x30000000), blurRadius: 4)],
        ),
        child: Text(
          stop.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  ),
);

/// Otobüslerin rengi; duraklardan ve güzergâhtan ayrılır.
const busColor = Color(0xFFB85C00);

/// Yoldaki otobüs: hat numarası ve otobüs simgesi.
Marker busMarker(MovingBus bus) => Marker(
  key: ValueKey('bus-${bus.id}'),
  point: bus.location,
  width: 62,
  height: 26,
  child: Semantics(
    label:
        '${bus.line.number} numaralı otobüs, sıradaki durak '
        '${bus.nextStop.name}',
    excludeSemantics: true,
    child: Container(
      decoration: BoxDecoration(
        color: busColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 5)],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 14.5,
            ),
            const SizedBox(width: 3),
            Text(
              bus.line.number,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Haritada dokunularak seçilen durak.
Marker stopPin(
  TransitStop stop, {
  required bool selected,
  required bool isDestination,
  required VoidCallback onTap,
}) {
  final size = selected ? 36.0 : 28.0;
  return Marker(
    key: ValueKey('stop-${stop.id}'),
    point: stop.location,
    width: size,
    height: size,
    child: Tooltip(
      message: stop.name,
      child: Semantics(
        button: true,
        label: '${stop.name} durağını seç',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: selected ? AppBrand.primaryDark : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : AppBrand.primaryDark,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x40000000), blurRadius: 4),
              ],
            ),
            child: Icon(
              isDestination ? Icons.flag_rounded : Icons.directions_bus_rounded,
              color: selected ? Colors.white : AppBrand.primaryDark,
              size: size * .54,
            ),
          ),
        ),
      ),
    ),
  );
}
