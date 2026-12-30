// P-2.6 – Harita ve telefonla arama

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/services/directions_service.dart';

export 'package:flutter_map/flutter_map.dart'
    show
        CameraFit,
        MapCamera,
        MapController,
        Marker,
        MarkerLayer,
        Polyline,
        PolylineLayer;

/// OpenStreetMap haritası. Harita sunucusu ücretsizdir; kullanım şartları
/// gereği uygulama kendini tanıtır, indirilen parçaları telefonda saklar ve
/// haritanın üstünde telif yazısını her zaman gösterir.
class CityMap extends StatelessWidget {
  const CityMap({
    super.key,
    required this.center,
    this.zoom = 14.5,
    this.fit,
    this.controller,
    this.interactive = true,
    this.layers = const [],
    this.onTap,
    this.onMoved,
    this.onReady,
  });

  final LatLng center;
  final double zoom;

  /// Verilirse harita [center] ve [zoom] yerine bu alanı gösterecek biçimde
  /// açılır.
  final CameraFit? fit;
  final MapController? controller;

  /// `false` ise harita yalnızca önizlemedir; kaydırılamaz.
  final bool interactive;
  final List<Widget> layers;
  final VoidCallback? onTap;

  /// Kullanıcı haritayı kaydırdıkça yeni merkezi verir.
  final ValueChanged<LatLng>? onMoved;
  final VoidCallback? onReady;

  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _userAgent = 'SehirCep/1.0 (com.sehircep.app)';

  /// Testler harita parçalarını internetten indirmesin diye kapatılır.
  @visibleForTesting
  static bool tilesEnabled = true;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: center,
      initialZoom: zoom,
      initialCameraFit: fit,
      minZoom: 4,
      maxZoom: 19,
      backgroundColor: const Color(0xFFE9EFEC),
      interactionOptions: InteractionOptions(
        // Harita döndürülmez; kuzey her zaman yukarıda kalır.
        flags: interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      ),
      onTap: onTap == null ? null : (_, _) => onTap!(),
      onMapReady: onReady,
      onPositionChanged: onMoved == null
          ? null
          : (camera, hasGesture) {
              if (hasGesture) onMoved!(camera.center);
            },
    ),
    children: [
      if (tilesEnabled)
        TileLayer(
          urlTemplate: _tileUrl,
          tileProvider: NetworkTileProvider(
            headers: {if (!kIsWeb) 'User-Agent': _userAgent},
          ),
        ),
      ...layers,
      const _Attribution(),
    ],
  );
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: const Color(0xDDFFFFFF),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => DirectionsService.instance.openPage(
            Uri.parse('https://www.openstreetmap.org/copyright'),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Text(
              '© OpenStreetMap katkıda bulunanlar',
              style: TextStyle(fontSize: 10, color: AppBrand.ink),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Ucu [point] noktasını gösteren harita iğnesi.
Marker pinMarker(LatLng point, {Color color = const Color(0xFFC44843)}) =>
    Marker(
      point: point,
      width: 40,
      height: 40,
      alignment: Alignment.topCenter,
      child: MapPin(color: color),
    );

/// Kullanıcının bulunduğu yeri gösteren mavi nokta.
Marker userMarker(LatLng point) => Marker(
  point: point,
  width: 22,
  height: 22,
  child: Semantics(
    label: 'Konumunuz',
    child: Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2F6FB0),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
    ),
  ),
);

/// Harita zemininde okunaklı kalsın diye beyaz kenarlı iğne.
class MapPin extends StatelessWidget {
  const MapPin({super.key, required this.color, this.size = 38});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.none,
    alignment: Alignment.bottomCenter,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.location_on, size: size + 5, color: Colors.white),
        // Simgenin ortasındaki delikten harita görünmesin.
        Positioned(
          top: size * .27,
          child: CircleAvatar(
            radius: size * .16,
            backgroundColor: Colors.white,
          ),
        ),
        Icon(Icons.location_on, size: size, color: color),
      ],
    ),
  );
}

/// Bildirimin yerini gösteren küçük harita önizlemesi.
class MapPreview extends StatelessWidget {
  const MapPreview({super.key, required this.point, this.height = 150});

  final LatLng point;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: SizedBox(
      height: height,
      // Konum değişince harita yeni noktada baştan açılır.
      child: CityMap(
        key: ValueKey(point),
        center: point,
        zoom: 16,
        interactive: false,
        layers: [
          MarkerLayer(markers: [pinMarker(point)]),
        ],
      ),
    ),
  );
}

/// Haritanın üstündeki yuvarlak düğme.
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.busy = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    elevation: 3,
    shadowColor: Colors.black38,
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            )
          : Icon(icon, color: AppBrand.primaryDark),
    ),
  );
}

/// Yol tarifini açar; açılamazsa kullanıcıya bildirir.
Future<void> openDirections(BuildContext context, LatLng destination) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await DirectionsService.instance.openTo(destination)) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Harita uygulaması açılamadı.')),
    );
}
