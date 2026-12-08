import 'dart:async';

import 'package:flutter/material.dart';

/// Görülme bilgisi bu uygulama oturumu boyunca saklanır.
class CityStoryStore extends ChangeNotifier {
  CityStoryStore._();
  static final CityStoryStore instance = CityStoryStore._();

  final Set<int> _viewed = <int>{};

  bool isViewed(int index) => _viewed.contains(index);

  void markViewed(int index) {
    if (_viewed.add(index)) notifyListeners();
  }

  void reset() {
    if (_viewed.isEmpty) return;
    _viewed.clear();
    notifyListeners();
  }
}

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
                                        const Text(
                                          'Örnek içerik',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2D5),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Text(
                                'KURGUSAL · GERÇEK DUYURU DEĞİLDİR',
                                style: TextStyle(
                                  color: Color(0xFF7A5100),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              story.headline,
                              style: const TextStyle(
                                color: Color(0xFF082E30),
                                fontSize: 23,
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
                              const _PharmacyTable()
                            else
                              for (final item in story.details)
                                _DetailRow(label: item.$1, value: item.$2),
                            const SizedBox(height: 14),
                            const Text(
                              'Tüm bilgiler kurgusaldır; gerçek bilgiler için kullanılamaz.',
                              style: TextStyle(
                                color: Color(0xFF687C7D),
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Basılı tutarak duraklat',
                              style: TextStyle(
                                color: Color(0xFF687C7D),
                                fontSize: 12,
                              ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 115,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF66797A), fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF113C3D),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PharmacyTable extends StatelessWidget {
  const _PharmacyTable();
  static const rows = [
    ('Örnek Eczanesi', 'Örnek Mahalle', 'Örnek Sokak No: 1'),
    ('Demo Eczanesi', 'Demo Mahallesi', 'Demo Caddesi No: 2'),
    ('Şehir Örnek Eczanesi', 'Merkez Örnek', 'Örnek Cadde No: 3'),
  ];
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFD7E5E1)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        _row('Eczane', 'Mahalle', 'Adres', heading: true),
        for (final row in rows) _row(row.$1, row.$2, row.$3),
      ],
    ),
  );
  Widget _row(
    String pharmacy,
    String district,
    String address, {
    bool heading = false,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
    decoration: BoxDecoration(
      color: heading ? const Color(0xFFE6F4EF) : Colors.white,
      border: heading
          ? null
          : const Border(top: BorderSide(color: Color(0xFFE1EBE8))),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cell(pharmacy, heading),
        _cell(district, heading),
        _cell(address, heading),
      ],
    ),
  );
  Widget _cell(String text, bool heading) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Text(
        text,
        style: TextStyle(
          color: const Color(0xFF163E3E),
          fontSize: 12,
          fontWeight: heading ? FontWeight.w800 : FontWeight.w400,
          height: 1.3,
        ),
      ),
    ),
  );
}
