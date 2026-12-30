// P-14.5 – Mezar Yeri Bul

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/repositories/cemetery_repository.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';

/// İsimle mezar yeri arama. Giriş yapmadan kullanılabilir.
class GraveSearchScreen extends StatefulWidget {
  const GraveSearchScreen({super.key});

  @override
  State<GraveSearchScreen> createState() => _GraveSearchScreenState();
}

class _GraveSearchScreenState extends State<GraveSearchScreen> {
  /// Yazma bitince aranır; her harfte sorgu gönderilmez.
  static const _typingPause = Duration(milliseconds: 400);

  Timer? _timer;
  String _query = '';

  /// `null`: tüm mezarlıklar.
  String? _cemeteryId;

  List<Cemetery> _cemeteries = const [];
  List<Grave>? _results;
  String? _error;

  /// Yalnızca son başlatılan aramanın sonucu gösterilir.
  int _searchId = 0;

  bool get _searching => graveSearchWords(_query).isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadCemeteries();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Mezarlık listesi okunamazsa arama yine çalışır; yalnızca süzgeç görünmez.
  Future<void> _loadCemeteries() async {
    try {
      final cemeteries = await CemeteryRepository.instance.fetchCemeteries();
      if (mounted) setState(() => _cemeteries = cemeteries);
    } on AppFailure {
      // Aramanın kendi hatası ayrıca gösterilir.
    }
  }

  void _onQueryChanged(String value) {
    _timer?.cancel();
    _searchId++;
    setState(() {
      _query = value;
      _results = null;
      _error = null;
    });
    if (_searching) _timer = Timer(_typingPause, _search);
  }

  void _selectCemetery(String? id) {
    setState(() => _cemeteryId = id);
    if (_searching) _search();
  }

  Future<void> _search() async {
    _timer?.cancel();
    final id = ++_searchId;
    setState(() {
      _results = null;
      _error = null;
    });
    List<Grave>? results;
    String? error;
    try {
      results = await CemeteryRepository.instance.searchGraves(
        _query,
        cemeteryId: _cemeteryId,
      );
    } on AppFailure catch (failure) {
      error = failure.message;
    }
    if (!mounted || id != _searchId) return;
    setState(() {
      _results = results;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Mezar Yeri Bul'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              TextField(
                onChanged: _onQueryChanged,
                onSubmitted: (_) {
                  if (_searching) _search();
                },
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Ad soyad ile arayın',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  filled: true,
                  fillColor: AppBrand.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppBrand.cardBorder),
                  ),
                ),
              ),
              if (_cemeteries.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AppChoiceChip(
                      label: 'Tümü',
                      selected: _cemeteryId == null,
                      onSelected: () => _selectCemetery(null),
                    ),
                    for (final cemetery in _cemeteries)
                      AppChoiceChip(
                        label: cemetery.name,
                        selected: _cemeteryId == cemetery.id,
                        onSelected: () => _selectCemetery(cemetery.id),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              ..._content(),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() {
    if (!_searching) {
      return [
        const EmptyStateView(
          icon: Icons.travel_explore,
          title: 'Aradığınız kişinin adını yazın',
          message:
              'Ad ve soyadın ilk harflerini yazmanız yeterli. Mezarlık '
              'seçerek sonuçları daraltabilirsiniz.',
        ),
        if (_cemeteries.isNotEmpty) _CemeteryList(_cemeteries),
      ];
    }
    if (_error case final message?) {
      return [ErrorRetryView(message: message, onRetry: _search)];
    }
    final results = _results;
    if (results == null) {
      return const [LoadingView(message: 'Kayıtlar aranıyor…')];
    }
    if (results.isEmpty) {
      return [
        EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'Kayıt bulunamadı',
          message:
              'Yazımı kontrol edin ya da bilgi almak için Cenaze Hizmetleri '
              'Hattı’nı arayın.',
          action: TextButton.icon(
            onPressed: () => callFuneralHotline(context),
            icon: const Icon(Icons.call_outlined, size: 18),
            label: const Text('Hattı Ara'),
          ),
        ),
      ];
    }
    final many = results.length >= CemeteryRepository.resultLimit;
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          many
              ? 'İlk ${results.length} kayıt gösteriliyor; soyadı da yazarak '
                    'daraltın.'
              : '${results.length} kayıt bulundu',
          style: const TextStyle(
            color: AppBrand.muted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      for (final grave in results)
        _GraveCard(
          key: ValueKey(grave.id),
          grave: grave,
          showMap: results.length == 1,
        ),
    ];
  }
}

/// Arama başlamadan önce gösterilen mezarlıklar ve yol tarifleri.
class _CemeteryList extends StatelessWidget {
  const _CemeteryList(this.cemeteries);

  final List<Cemetery> cemeteries;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.fromLTRB(14, 14, 8, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mezarlıklar',
          style: TextStyle(
            color: AppBrand.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        for (final cemetery in cemeteries)
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: funeralTeal,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cemetery.name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (cemetery.address.isNotEmpty)
                      Text(
                        cemetery.address,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12.5,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '${cemetery.name} için yol tarifi',
                onPressed: () => openDirections(context, cemetery.location),
                icon: const Icon(Icons.directions_outlined, color: funeralTeal),
              ),
            ],
          ),
      ],
    ),
  );
}

class _GraveCard extends StatefulWidget {
  const _GraveCard({super.key, required this.grave, required this.showMap});

  final Grave grave;

  /// Tek sonuçta harita açık gelir; çok sonuçta dokununca açılır.
  final bool showMap;

  @override
  State<_GraveCard> createState() => _GraveCardState();
}

class _GraveCardState extends State<_GraveCard> {
  late bool _mapOpen = widget.showMap;

  @override
  void didUpdateWidget(_GraveCard old) {
    super.didUpdateWidget(old);
    // Arama daralıp tek sonuç kaldığında harita kendiliğinden açılır.
    if (widget.showMap && !old.showMap) _mapOpen = true;
  }

  @override
  Widget build(BuildContext context) {
    final grave = widget.grave;
    return AppPanel(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            grave.name,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Defin tarihi: ${fullDate(grave.burialDate)}',
            style: const TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: funeralTeal,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  grave.cemetery,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_mapOpen) ...[
            const SizedBox(height: 12),
            MapPreview(point: grave.location, height: 160),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FuneralOutlinedButton(
                  icon: _mapOpen ? Icons.map : Icons.map_outlined,
                  label: _mapOpen ? 'Haritayı Gizle' : 'Haritada Göster',
                  onPressed: () => setState(() => _mapOpen = !_mapOpen),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FuneralOutlinedButton(
                  icon: Icons.directions_outlined,
                  label: 'Yol Tarifi',
                  onPressed: () => openDirections(context, grave.location),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
