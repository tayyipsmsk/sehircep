import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/city_story_store.dart';

export 'package:sehircep/providers/city_story_store.dart';

class _Story {
  const _Story(
    this.title,
    this.image,
    this.headline,
    this.description,
    this.icon,
    this.details,
  );
  final String title;
  final String image;
  final String headline;
  final String description;
  final IconData icon;
  final List<(String, String)> details;
}

// Tüm ad ve bilgiler arayüz göstermek için hazırlanmış kurgusal örneklerdir.
const _stories = <_Story>[
  _Story(
    'Su Kesintisi',
    'assets/images/story_water.png',
    'Örnek su kesintisi duyurusu',
    'Planlı bakım çalışması nedeniyle örnek su kesintisi.',
    Icons.water_drop_outlined,
    [
      ('Mahalle', 'Örnek Mahalle'),
      ('Saat', '09.00 – 12.00'),
      ('Sebep', 'Planlı bakım çalışması'),
    ],
  ),
  _Story(
    'Nöbetçi Eczane',
    'assets/images/story_pharmacy.png',
    'Örnek nöbetçi eczane',
    'Nöbetçi eczane listesi örnek gösterimidir.',
    Icons.medical_services_outlined,
    [],
  ),
  _Story(
    'Toplanma',
    'assets/images/story_meeting.png',
    'Örnek toplanma alanı',
    'Afet durumları için örnek toplanma alanı bilgileri.',
    Icons.groups_outlined,
    [
      ('Alan', 'Örnek Park Toplanma Alanı'),
      ('Mahalle', 'Örnek Mahalle'),
      ('Adres', 'Örnek Park, Örnek Sokak'),
    ],
  ),
  _Story(
    'Vefat İlanı',
    'assets/images/story_memorial.png',
    'Örnek vefat ilanı',
    'Örnek vefat ve cenaze ilanı bilgileri.',
    Icons.volunteer_activism_outlined,
    [
      ('Ad Soyad', 'Örnek Kişi'),
      ('Cenaze Namazı', 'Öğle namazı · Örnek Cami'),
      ('Defin Yeri', 'Örnek Mezarlık'),
    ],
  ),
];

/// Ana sayfa halkaları için, yalnızca örnek verileri gösteren hikâye ekranı.
class CityStoryViewer extends StatefulWidget {
  const CityStoryViewer({super.key, required this.initialIndex});
  final int initialIndex;

  @override
  State<CityStoryViewer> createState() => _CityStoryViewerState();
}

class _CityStoryViewerState extends State<CityStoryViewer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _progress;
  late int _index;
  final List<int> _history = <int>[];
  Timer? _holdTimer;
  bool _holding = false;
  bool _pressed = false;
  bool _active = true;
  Offset? _down;
  final _store = CityStoryStore.instance;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, _stories.length - 1);
    WidgetsBinding.instance.addObserver(this);
    _progress =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _next();
          });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _store.markViewed(_index);
      if (_active && !_pressed) _progress.forward();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (!_active) {
      _progress.stop();
    } else if (!_pressed && _progress.value < 1) {
      _progress.forward();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _holdTimer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  void _show(int index) {
    _progress.stop();
    _progress.value = 0;
    setState(() => _index = index);
    _store.markViewed(index);
    if (_active && !_pressed) _progress.forward();
  }

  void _next() {
    // Açılan hikâyeden başlayarak henüz görülmemiş diğer halkaları dolaşır.
    for (var offset = 1; offset < _stories.length; offset++) {
      final candidate = (_index + offset) % _stories.length;
      if (!_store.isViewed(candidate)) {
        _history.add(_index);
        _show(candidate);
        return;
      }
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  void _previous() {
    if (_history.isEmpty) {
      if (_active && !_pressed) _progress.forward();
      return;
    }
    _show(_history.removeLast());
  }

  void _pointerDown(PointerDownEvent event) {
    // Kapat düğmesi kendi işlevini yapsın; hikâyeyi de değiştirmesin.
    if (event.localPosition.dx > MediaQuery.sizeOf(context).width - 65 &&
        event.localPosition.dy < MediaQuery.paddingOf(context).top + 85) {
      _down = null;
      return;
    }
    _holdTimer?.cancel();
    _pressed = true;
    _holding = false;
    _down = event.localPosition;
    _progress.stop();
    _holdTimer = Timer(
      const Duration(milliseconds: 250),
      () => _holding = true,
    );
  }

  void _pointerUp(PointerUpEvent event, double width) {
    if (_down == null) return;
    _holdTimer?.cancel();
    final dx = event.localPosition.dx - (_down?.dx ?? event.localPosition.dx);
    final dy = event.localPosition.dy - (_down?.dy ?? event.localPosition.dy);
    _pressed = false;
    _down = null;
    if (dy.abs() > 20 && dy.abs() >= dx.abs()) {
      if (_active && _progress.value < 1) _progress.forward();
    } else if (dx.abs() > 60) {
      if (dx < 0) {
        _next();
      } else {
        _previous();
      }
    } else if (!_holding) {
      if (event.localPosition.dx < width / 2) {
        _previous();
      } else {
        _next();
      }
    } else if (_active && _progress.value < 1) {
      _progress.forward();
    }
    _holding = false;
  }

  void _pointerCancel(PointerCancelEvent event) {
    _holdTimer?.cancel();
    _pressed = false;
    _holding = false;
    _down = null;
    if (_active && _progress.value < 1) _progress.forward();
  }

  @override
  Widget build(BuildContext context) {
    final story = _stories[_index];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F6),
      body: LayoutBuilder(
        builder: (context, bounds) => Semantics(
          label: '${story.title}. Hikâyeyi duraklatmak için basılı tutun.',
          onIncrease: _next,
          onDecrease: _previous,
          child: Listener(
            key: const Key('story-viewer'),
            behavior: HitTestBehavior.translucent,
            onPointerDown: _pointerDown,
            onPointerUp: (event) => _pointerUp(event, bounds.maxWidth),
            onPointerCancel: _pointerCancel,
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        story.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFF174E51)),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [Color(0xBF001516), Color(0x00001516)],
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedBuilder(
                                animation: _progress,
                                builder: (context, _) => Row(
                                  children: [
                                    for (var i = 0; i < _stories.length; i++)
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            right: i == _stories.length - 1
                                                ? 0
                                                : 5,
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            child: LinearProgressIndicator(
                                              key: Key('story-progress-$i'),
                                              value: i == _index
                                                  ? _progress.value
                                                  : (_store.isViewed(i)
                                                        ? 1
                                                        : 0),
                                              minHeight: 3,
                                              backgroundColor: Colors.white38,
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                    Color
                                                  >(Colors.white),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFD8F2EA),
                                    child: Icon(
                                      story.icon,
                                      color: const Color(0xFF07575E),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          story.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white24,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Text(
                                            'Örnek veri',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Kapat',
                                    color: Colors.white,
                                    onPressed: () =>
                                        Navigator.of(context).maybePop(),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      key: ValueKey('story-details-$_index'),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x12053132),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              story.headline,
                              style: const TextStyle(
                                color: AppBrand.ink,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              story.description,
                              style: const TextStyle(
                                color: Color(0xFF526365),
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (_index == 1)
                              const _PharmacyList()
                            else
                              _DetailList(items: story.details),
                            const SizedBox(height: 16),
                            const Row(
                              children: [
                                Icon(
                                  Icons.touch_app_outlined,
                                  size: 16,
                                  color: AppBrand.muted,
                                ),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Duraklatmak için basılı tutun, geçmek için dokunun.',
                                    style: TextStyle(
                                      color: AppBrand.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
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

/// Hikâyedeki bilgi satırları; her satır kendi simgesiyle.
class _DetailList extends StatelessWidget {
  const _DetailList({required this.items});
  final List<(String, String)> items;

  static IconData _iconFor(String label) => switch (label) {
    'Mahalle' => Icons.location_on_outlined,
    'Saat' => Icons.schedule_rounded,
    'Sebep' => Icons.info_outline_rounded,
    'Alan' => Icons.park_outlined,
    'Adres' => Icons.place_outlined,
    'Ad Soyad' => Icons.person_outline_rounded,
    'Cenaze Namazı' => Icons.access_time_rounded,
    'Defin Yeri' => Icons.location_city_outlined,
    _ => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppBrand.background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, indent: 48, color: Color(0xFFDCE7E5)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(_iconFor(items[i].$1), size: 20, color: AppBrand.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].$1,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        items[i].$2,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

/// Nöbetçi eczaneler; dar ekranda okunması zor tablo yerine kart listesi.
class _PharmacyList extends StatelessWidget {
  const _PharmacyList();
  static const rows = [
    ('Örnek Eczanesi', 'Örnek Mahalle', 'Örnek Sokak No: 1'),
    ('Demo Eczanesi', 'Demo Mahallesi', 'Demo Caddesi No: 2'),
    ('Şehir Örnek Eczanesi', 'Merkez Örnek', 'Örnek Cadde No: 3'),
  ];
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (name, district, address) in rows)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppBrand.background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_pharmacy_outlined,
                  size: 20,
                  color: AppBrand.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$district · $address',
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
