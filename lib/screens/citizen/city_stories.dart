// P-7.3 – Durum görüntüleyici

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/providers/city_story_store.dart';
import 'package:sehircep/screens/citizen/city_info_screen.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/widgets/now_builder.dart';

export 'package:sehircep/providers/city_story_store.dart';

/// Ana sayfadaki halkaların durum ekranı. Açılan halkanın durumlarını sırayla
/// gösterir, bitince görülmemiş durumu olan diğer halkalara geçer.
class CityStoryViewer extends StatefulWidget {
  const CityStoryViewer({
    super.key,
    required this.rings,
    required this.initialRing,
  });

  /// Her halkanın durumları; boş halka bulunmaz.
  final List<List<CityStory>> rings;
  final int initialRing;

  @override
  State<CityStoryViewer> createState() => _CityStoryViewerState();
}

class _CityStoryViewerState extends State<CityStoryViewer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _progress;
  late int _ring;
  late int _index;

  /// Bitirilip geçilen halkalar.
  final List<int> _history = <int>[];
  Timer? _holdTimer;
  bool _holding = false;
  bool _pressed = false;
  bool _active = true;

  /// Durumdan başka bir sayfa açıkken süre ilerlemez.
  bool _away = false;

  /// Dokunuş durumdaki bir düğmenin üzerinde başladı; durum değişmez.
  bool _onButton = false;
  Offset? _down;
  final _store = CityStoryStore.instance;

  List<CityStory> get _stories => widget.rings[_ring];

  /// Halkanın ilk görülmemiş durumu; hepsi görüldüyse baştan başlanır.
  int _firstUnseen(int ring) {
    final index = widget.rings[ring].indexWhere((s) => !_store.isSeen(s));
    return index < 0 ? 0 : index;
  }

  @override
  void initState() {
    super.initState();
    _ring = widget.initialRing;
    _index = _firstUnseen(_ring);
    WidgetsBinding.instance.addObserver(this);
    _progress =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _next();
          });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _store.markSeen(_stories[_index]);
      _resume();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _active ? _resume() : _progress.stop();
  }

  void _resume() {
    if (_active && !_pressed && !_away && _progress.value < 1) {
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

  void _show(int ring, int index) {
    _progress.stop();
    _progress.value = 0;
    setState(() {
      _ring = ring;
      _index = index;
    });
    _store.markSeen(_stories[index]);
    _resume();
  }

  void _next() {
    if (_index + 1 < _stories.length) {
      _show(_ring, _index + 1);
      return;
    }
    final rings = widget.rings;
    for (var offset = 1; offset < rings.length; offset++) {
      final candidate = (_ring + offset) % rings.length;
      if (rings[candidate].any((story) => !_store.isSeen(story))) {
        _history.add(_ring);
        _show(candidate, _firstUnseen(candidate));
        return;
      }
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  void _previous() {
    if (_index > 0) {
      _show(_ring, _index - 1);
    } else if (_history.isNotEmpty) {
      final ring = _history.removeLast();
      _show(ring, widget.rings[ring].length - 1);
    } else {
      _resume();
    }
  }

  /// Durumun ayrıntı sayfası; dönünce durum kaldığı yerden sürer.
  Future<void> _open(Widget page) async {
    _away = true;
    _progress.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    _away = false;
    if (mounted) _resume();
  }

  /// Düğmeye dokununca yalnızca düğme çalışır, durum değişmez.
  Widget _button(Widget child) =>
      Listener(onPointerDown: (_) => _onButton = true, child: child);

  /// Durumdan [page] sayfasını açan düğme.
  Widget _pageButton(String label, Widget page) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: _button(
      OutlinedButton(
        onPressed: () => _open(page),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppBrand.primaryDark,
          side: const BorderSide(color: AppBrand.cardBorder),
          minimumSize: const Size.fromHeight(46),
        ),
        child: Text(label),
      ),
    ),
  );

  void _pointerDown(PointerDownEvent event) {
    // İçteki düğmenin dinleyicisi bundan önce çalışır.
    if (_onButton) {
      _onButton = false;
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
      _resume();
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
    } else {
      _resume();
    }
    _holding = false;
  }

  void _pointerCancel(PointerCancelEvent event) {
    _holdTimer?.cancel();
    _pressed = false;
    _holding = false;
    _down = null;
    _resume();
  }

  @override
  Widget build(BuildContext context) {
    final story = _stories[_index];
    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F6),
      body: LayoutBuilder(
        builder: (context, bounds) => Semantics(
          label:
              '${story.channel.label}, ${_index + 1} / ${_stories.length}. '
              'Duraklatmak için basılı tutun.',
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
                      ContentImage(
                        story.channel.image,
                        fallback: const ColoredBox(color: Color(0xFF174E51)),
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
                              // Kaçıncı durum olduğu ekranın adında okunur.
                              ExcludeSemantics(
                                child: AnimatedBuilder(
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
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              child: LinearProgressIndicator(
                                                key: Key('story-progress-$i'),
                                                value: i == _index
                                                    ? _progress.value
                                                    : (i < _index ? 1 : 0),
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
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFD8F2EA),
                                    child: Icon(
                                      story.channel.icon,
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
                                          story.channel.label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        // Eczane nöbetinin saatleri zaten
                                        // açıklamasında yazar.
                                        if (story.channel !=
                                            StoryChannel.pharmacy)
                                          Text(
                                            relativeTime(
                                              story.publishedAt,
                                              NowBuilder.now(),
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        if (story.sample) ...[
                                          const SizedBox(height: 2),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white24,
                                              borderRadius:
                                                  BorderRadius.circular(6),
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
                                      ],
                                    ),
                                  ),
                                  _button(
                                    IconButton(
                                      tooltip: 'Kapat',
                                      color: Colors.white,
                                      onPressed: () =>
                                          Navigator.of(context).maybePop(),
                                      icon: const Icon(Icons.close_rounded),
                                    ),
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
                      key: ValueKey('story-details-$_ring-$_index'),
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
                            if (story.description.isNotEmpty) ...[
                              const SizedBox(height: 9),
                              Text(
                                story.description,
                                style: const TextStyle(
                                  color: Color(0xFF526365),
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                            // Uzaklık ve yol tarifi o sayfadadır; düğme acil durumda
                            // kaydırmadan görünsün diye listenin üstündedir.
                            if (story.channel == StoryChannel.assembly &&
                                story.places.isNotEmpty)
                              _pageButton(
                                'Yol Tarifi',
                                const CityInfoScreen(
                                  channel: StoryChannel.assembly,
                                  title: 'Acil Toplanma Alanları',
                                ),
                              ),
                            if (story.places.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              ContentPlaceList(
                                story.places,
                                pharmacy:
                                    story.channel == StoryChannel.pharmacy,
                              ),
                            ],
                            if (story.details.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              ContentDetailList(story.details),
                            ],
                            if (story.noticeId case final noticeId?)
                              _pageButton(
                                'Duyuruyu Aç',
                                DeathNoticeDetailScreen(noticeId: noticeId),
                              ),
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
