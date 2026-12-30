// P-7.5 – Kent Rehberi, Şehrimizi Keşfet, Tesisler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/city_guide_screen.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/place_detail_screen.dart';
import 'package:sehircep/screens/citizen/place_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Menüdeki bölümlerin ve sayfalarının adları.
const discoverTitle = 'Şehrimizi Keşfet';
const facilitiesTitle = 'Tesisler';

/// Şehrin kendine has görülecek yerleri ya da belediye tesisleri; türe göre
/// süzülür. Giriş yapmadan görülebilir.
class CityPlacesScreen extends StatefulWidget {
  const CityPlacesScreen(this.group, {super.key});

  final PlaceGroup group;

  @override
  State<CityPlacesScreen> createState() => _CityPlacesScreenState();
}

class _CityPlacesScreenState extends State<CityPlacesScreen> {
  final _places = LiveData(CityContentRepository.instance.watchPlaces);
  PlaceType? _type;

  bool get _sights => widget.group == PlaceGroup.sight;

  @override
  void dispose() {
    _places.dispose();
    super.dispose();
  }

  void _openMap() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CityGuideScreen(group: widget.group),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(
      _sights ? discoverTitle : facilitiesTitle,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextButton.icon(
            onPressed: _openMap,
            icon: const Icon(Icons.map_outlined, size: 19),
            label: const Text('Haritada Gör'),
          ),
        ),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: _places,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: _content(),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() {
    final places = _places.value
        ?.where((place) => place.group == widget.group)
        .toList();
    if (places == null) {
      return [
        if (_places.error case final message?)
          ErrorRetryView(message: message, onRetry: _places.retry)
        else
          const LoadingView(message: 'Yerler yükleniyor…'),
      ];
    }
    if (places.isEmpty) {
      return [
        EmptyStateView(
          icon: widget.group.icon,
          title: _sights ? 'Henüz yer eklenmedi' : 'Henüz tesis eklenmedi',
          message: _sights
              ? 'Şehrin görülecek yerleri burada tanıtılacak.'
              : 'Belediyenin tesisleri burada listelenecek.',
        ),
      ];
    }
    // Yalnızca yeri olan türler süzgeçte görünür.
    final types = [
      for (final type in PlaceType.values)
        if (places.any((place) => place.type == type)) type,
    ];
    final selected = types.contains(_type) ? _type : null;
    return [
      if (_places.error case final message?)
        ErrorBanner(message: message, onRetry: _places.retry),
      if (types.length > 1) ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in [null, ...types])
              AppChoiceChip(
                label: type?.label ?? 'Tümü',
                selected: selected == type,
                onSelected: () => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
      for (final place in places)
        if (selected == null || place.type == selected)
          _sights
              ? _SightCard(place, key: ValueKey(place.id))
              : _FacilityCard(place, key: ValueKey(place.id)),
      if (places.any((place) => place.sample)) ...[
        const SizedBox(height: 4),
        const SampleNote('Örnek kayıtlar gösterilmektedir.'),
      ],
    ];
  }
}

/// Dokununca yerin ayrıntısını açan beyaz kart.
class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.child});

  final CityPlace place;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: AppBrand.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppBrand.cardBorder),
      ),
      child: InkWell(onTap: () => openPlace(context, place), child: child),
    ),
  );
}

/// Görülecek yer: geniş görsel ve kısa tanıtım.
class _SightCard extends StatelessWidget {
  const _SightCard(this.place, {super.key});

  final CityPlace place;

  @override
  Widget build(BuildContext context) => _PlaceCard(
    place: place,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 180, child: PlaceImage(place, iconSize: 48)),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ContentTag(place.type.label),
              const SizedBox(height: 7),
              _PlaceName(place, size: 17),
              PlaceDistrict(place),
              if (place.summary.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  place.summary,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Tesis: simge, adres ve çalışma saati.
class _FacilityCard extends StatelessWidget {
  const _FacilityCard(this.place, {super.key});

  final CityPlace place;

  @override
  Widget build(BuildContext context) => _PlaceCard(
    place: place,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          TintedIcon(place.type.icon, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlaceName(place, size: 15),
                PlaceDistrict(place),
                for (final detail in place.details)
                  if (detail.label == 'Saat')
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 15,
                            color: AppBrand.primary,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              detail.value,
                              style: const TextStyle(
                                color: AppBrand.primaryDark,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
        ],
      ),
    ),
  );
}

class _PlaceName extends StatelessWidget {
  const _PlaceName(this.place, {required this.size});

  final CityPlace place;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    place.name,
    style: TextStyle(
      color: AppBrand.ink,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.25,
    ),
  );
}
