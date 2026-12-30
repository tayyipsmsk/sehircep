// P-7.6 – Yakındaki yerler listesi ve Acil Toplanma Alanları

import 'package:flutter/material.dart';

import 'package:sehircep/core/distance_text.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/phone_call.dart';

/// Yerleri (ör. eczaneler) kullanıcıya uzaklığına göre, en yakından başlayarak
/// listeler; her yerin uzaklığı, yol tarifi ve varsa telefonu vardır. Konum
/// izni verilmemişse liste yine görünür, izin düğmeyle istenir.
class NearbyPlaceList extends StatefulWidget {
  const NearbyPlaceList(this.places, {super.key, this.query = ''});

  final List<ContentPlace> places;

  /// Doluysa yalnızca adında ya da adresinde geçen yerler gösterilir.
  final String query;

  @override
  State<NearbyPlaceList> createState() => _NearbyPlaceListState();
}

class _NearbyPlaceListState extends State<NearbyPlaceList> {
  late final AppLifecycleListener _lifecycle;
  LatLng? _userPoint;
  LocationFailure? _failure;
  bool _locating = false;

  bool get _hasLocations =>
      widget.places.any((place) => place.location != null);

  @override
  void initState() {
    super.initState();
    // Ayarlardan izin verip dönen kullanıcı yeniden düğmeye basmasın.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_userPoint == null) _locate(ask: false);
      },
    );
    _locate(ask: false);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Konumu bulur; [ask] yanlışsa izin istemez, izin yoksa sessizce bırakır.
  Future<void> _locate({required bool ask}) async {
    if (_locating || !_hasLocations) return;
    setState(() => _locating = true);
    final service = LocationService.instance;
    LatLng? point;
    LocationFailure? failure;
    try {
      point = ask ? await service.current() : await service.currentIfAllowed();
    } on LocationFailure catch (error) {
      failure = error;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _userPoint = point ?? _userPoint;
      if (ask || point != null) _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = searchKey(widget.query);
    final cards = [
      for (final (index, item) in placesByDistance(
        widget.places,
        _userPoint,
      ).indexed)
        if (searchKey('${item.place.name} ${item.place.address}')
            .contains(query))
          _PlaceCard(
            place: item.place,
            meters: item.meters,
            nearest: index == 0 && item.meters != null,
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasLocations) _buildLocation(),
        ...cards,
        if (cards.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Aramanıza uyan sonuç bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppBrand.muted, fontSize: 13.5),
            ),
          ),
      ],
    );
  }

  Widget _buildLocation() {
    if (_locating) {
      return const _LocationLine(
        leading: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppBrand.primary,
          ),
        ),
        text: 'Konumunuz bulunuyor…',
      );
    }
    if (_userPoint != null) {
      return _LocationLine(
        leading: const Icon(
          Icons.near_me_rounded,
          size: 18,
          color: AppBrand.primaryDark,
        ),
        text: _failure == null
            ? 'Size en yakından uzağa sıralandı. Uzaklıklar kuş uçuşudur.'
            : 'Konumunuz yenilenemedi. Son bulunan konuma göre sıralı.',
        trailing: IconButton(
          tooltip: 'Konumumu yenile',
          onPressed: () => _locate(ask: true),
          icon: const Icon(Icons.refresh_rounded, color: AppBrand.primaryDark),
        ),
      );
    }
    final needsSettings = _failure?.needsSettings ?? false;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppBrand.softTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _failure == null
                ? 'Size en yakın olanı üstte görmek için konumunuzu kullanın. '
                      'Konumunuz kaydedilmez.'
                : needsSettings
                ? 'Konum izni kapalı. Ayarlardan izin verirseniz liste size '
                      'yakınlığa göre sıralanır.'
                : 'Konumunuz alınamadı. Telefonunuzun konumunu açıp izin '
                      'verdikten sonra tekrar deneyin.',
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: needsSettings
                ? LocationService.instance.openSettings
                : () => _locate(ask: true),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              backgroundColor: AppBrand.primaryDark,
            ),
            icon: Icon(
              needsSettings ? Icons.settings_outlined : Icons.near_me_rounded,
              size: 19,
            ),
            label: Text(
              needsSettings
                  ? 'Ayarları Aç'
                  : _failure == null
                  ? 'Konumumu Kullan'
                  : 'Tekrar Dene',
            ),
          ),
        ],
      ),
    );
  }
}

/// Listenin hangi konuma göre sıralandığını söyleyen satır.
class _LocationLine extends StatelessWidget {
  const _LocationLine({
    required this.leading,
    required this.text,
    this.trailing,
  });

  final Widget leading;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Row(
      children: [
        leading,
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppBrand.muted,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.place,
    required this.meters,
    required this.nearest,
  });

  final ContentPlace place;
  final double? meters;
  final bool nearest;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
    decoration: BoxDecoration(
      color: AppBrand.background,
      borderRadius: BorderRadius.circular(14),
      border: nearest ? Border.all(color: AppBrand.primary, width: 1.4) : null,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (nearest) ...[
                const ContentTag('Size en yakın'),
                const SizedBox(height: 5),
              ],
              Text(
                place.name,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                // Kapı numarası satır sonunda ikiye bölünmesin.
                place.address.replaceAll('No: ', 'No:\u00A0'),
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              if (meters case final meters?) ...[
                const SizedBox(height: 4),
                Text(
                  '${distanceLabel(meters)} uzağınızda',
                  style: const TextStyle(
                    color: AppBrand.primaryDark,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (place.phone case final phone?)
          _RoundAction(
            icon: Icons.call_rounded,
            label: 'Ara',
            onPressed: () => callPhone(context, phone, name: place.name),
          ),
        if (place.location case final location?)
          _RoundAction(
            icon: Icons.directions_rounded,
            label: 'Yol Tarifi',
            onPressed: () => openDirections(context, location),
          ),
      ],
    ),
  );
}

/// Kartın sağındaki yuvarlak düğme ve altındaki adı.
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: AppBrand.primaryDark,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: AppBrand.primaryDark,
          child: Icon(icon, size: 20, color: Colors.white),
        ),
        const SizedBox(height: 4),
        // Büyük yazıda iki satıra bölünür, yerin adını sıkıştırmaz.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 58),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
