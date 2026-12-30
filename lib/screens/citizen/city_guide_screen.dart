// P-7.5 – Kent Rehberi, Şehrimizi Keşfet, Tesisler

import 'package:flutter/material.dart';

import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/place_detail_screen.dart';
import 'package:sehircep/screens/citizen/place_widgets.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/state_views.dart';

const guideTitle = 'Kent Rehberi';

/// Şehrin haritası: görülecek yerler ve belediye tesisleri konumlarıyla.
/// Giriş yapmadan görülebilir.
class CityGuideScreen extends StatefulWidget {
  const CityGuideScreen({super.key, this.group});

  /// Harita açıldığında seçili bölüm; `null` ise bütün yerler.
  final PlaceGroup? group;

  @override
  State<CityGuideScreen> createState() => _CityGuideScreenState();
}

class _CityGuideScreenState extends State<CityGuideScreen> {
  final _places = LiveData(CityContentRepository.instance.watchPlaces);
  final _map = MapController();
  late PlaceGroup? _group = widget.group;
  String _search = '';
  String? _selectedId;
  LatLng? _userPoint;
  bool _locating = false;
  bool _mapReady = false;

  /// Kullanıcı haritayı kendisi konumlandırdı; artık kendiliğinden kaymaz.
  bool _positioned = false;

  @override
  void initState() {
    super.initState();
    _places.addListener(_positionMap);
  }

  @override
  void dispose() {
    _places.dispose();
    _map.dispose();
    super.dispose();
  }

  List<CityPlace> get _visible {
    final query = searchKey(_search);
    return [
      for (final place in _places.value ?? const <CityPlace>[])
        if ((_group == null || place.group == _group) &&
            (query.isEmpty ||
                searchKey('${place.name} ${place.district} ${place.type.label}')
                    .contains(query)))
          place,
    ];
  }

  void _positionMap() {
    if (!_positioned) _showAll();
  }

  /// Haritayı görünen bütün yerleri kapsayacak biçimde konumlandırır.
  void _showAll() {
    final places = _visible;
    if (!_mapReady || places.isEmpty) return;
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final place in places) place.location],
        padding: const EdgeInsets.fromLTRB(40, 48, 40, 40),
        maxZoom: 16,
      ),
    );
  }

  void _showGroup(PlaceGroup? group) {
    setState(() {
      _group = group;
      _selectedId = null;
    });
    _showAll();
  }

  void _searchDone() {
    if (_visible.isEmpty) {
      _message('Aramanıza uyan yer bulunamadı.');
    } else {
      _showAll();
    }
  }

  /// Seçilen iğneyi, alttan açılan kartın örtmeyeceği yere kaydırır.
  void _select(CityPlace place) {
    _positioned = true;
    setState(() => _selectedId = place.id);
    const cardHeight = 210.0;
    final camera = _map.camera;
    final bottom = camera.nonRotatedSize.height - cardHeight;
    if (camera.latLngToScreenOffset(place.location).dy > bottom) {
      _map.move(
        place.location,
        camera.zoom,
        offset: const Offset(0, -cardHeight / 2),
      );
    }
  }

  Future<void> _goToUser() async {
    setState(() => _locating = true);
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      setState(() => _userPoint = point);
      _positioned = true;
      _map.move(point, 15);
    } on AppFailure catch (failure) {
      if (mounted) _message(failure.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(guideTitle),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: _places,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFilters(),
            if (_places.loading)
              const LinearProgressIndicator(
                minHeight: 3,
                color: AppBrand.primary,
                backgroundColor: AppBrand.softTint,
                semanticsLabel: 'Yerler yükleniyor',
              ),
            if (_places.error case final message?)
              ErrorBanner(message: message, onRetry: _places.retry),
            Expanded(child: _buildMap()),
          ],
        ),
      ),
    ),
  );

  Widget _buildFilters() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() {
            _search = value;
            _selectedId = null;
          }),
          onSubmitted: (_) => _searchDone(),
          decoration: InputDecoration(
            hintText: 'Yer, tesis veya mahalle ara',
            hintStyle: const TextStyle(fontSize: 14, color: AppBrand.muted),
            prefixIcon: const Icon(Icons.search_rounded, color: AppBrand.muted),
            isDense: true,
            filled: true,
            fillColor: AppBrand.card,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppBrand.cardBorder),
            ),
          ),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        child: Row(
          spacing: 8,
          children: [
            for (final group in [null, ...PlaceGroup.values])
              AppChoiceChip(
                label: group?.label ?? 'Tümü',
                icon: group?.icon,
                iconColor: group?.color,
                selected: _group == group,
                onSelected: () => _showGroup(group),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _buildMap() {
    final visible = _visible;
    CityPlace? selected;
    for (final place in visible) {
      if (place.id == _selectedId) selected = place;
    }
    return Stack(
      children: [
        Positioned.fill(
          child: CityMap(
            controller: _map,
            center: AppBrand.mapCenter,
            zoom: 12.5,
            onReady: () {
              _mapReady = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _positionMap();
              });
            },
            onTap: () => setState(() => _selectedId = null),
            onMoved: (_) => _positioned = true,
            layers: [
              MarkerLayer(
                markers: [
                  if (_userPoint case final point?) userMarker(point),
                  // Seçilen iğne en üstte kalsın diye en son çizilir.
                  for (final place in visible)
                    if (place != selected) _marker(place, selected: false),
                  if (selected != null) _marker(selected, selected: true),
                ],
              ),
            ],
          ),
        ),
        if (_places.value?.isEmpty ?? false)
          const Align(
            alignment: Alignment(0, -.6),
            child: _MapMessage('Haritaya henüz yer eklenmedi.'),
          ),
        if (selected case final place?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _PlaceSheet(
              place: place,
              onClose: () => setState(() => _selectedId = null),
            ),
          )
        else
          Positioned(
            right: 12,
            bottom: 12,
            child: Column(
              spacing: 10,
              children: [
                MapRoundButton(
                  icon: Icons.zoom_out_map_rounded,
                  tooltip: 'Tüm yerleri göster',
                  onPressed: _showAll,
                ),
                MapRoundButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Konumuma git',
                  busy: _locating,
                  onPressed: _goToUser,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Marker _marker(CityPlace place, {required bool selected}) => Marker(
    key: ValueKey('place-${place.id}'),
    point: place.location,
    width: 44,
    height: 44,
    child: Semantics(
      button: true,
      label: '${place.type.label}: ${place.name}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(place),
        child: Center(
          child: Container(
            width: selected ? 42 : 32,
            height: selected ? 42 : 32,
            decoration: BoxDecoration(
              color: place.group.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              place.type.icon,
              size: selected ? 22 : 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}

class _MapMessage extends StatelessWidget {
  const _MapMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    elevation: 3,
    shadowColor: Colors.black38,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(text, style: const TextStyle(color: AppBrand.ink)),
    ),
  );
}

/// Haritada seçilen yerin kısa bilgisi.
class _PlaceSheet extends StatelessWidget {
  const _PlaceSheet({required this.place, required this.onClose});

  final CityPlace place;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    elevation: 10,
    shadowColor: Colors.black26,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(dimension: 84, child: PlaceImage(place)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ContentTag(place.type.label),
                    const SizedBox(height: 6),
                    Text(
                      place.name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    PlaceDistrict(place),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Kartı kapat',
                visualDensity: VisualDensity.compact,
                onPressed: onClose,
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openDirections(context, place.location),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    foregroundColor: AppBrand.primaryDark,
                    side: const BorderSide(color: AppBrand.cardBorder),
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 18),
                  label: const FittedBox(child: Text('Yol Tarifi')),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => openPlace(context, place),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: AppBrand.primaryDark,
                  ),
                  child: const Text('Ayrıntılar'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
