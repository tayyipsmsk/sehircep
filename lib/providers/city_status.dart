// P-7.2 – Şehir durumu ve görülen durumlar

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';

/// Ana sayfadaki halkaların içeriği. Halka, gösterilecek durumu varken görünür:
///
/// - Su ve elektrik kesintisi, yol çalışması ve acil toplanma yeri paylaşılınca
///   görünür, süresi (genelde 1 gün) dolunca kalkar.
/// - Nöbetçi eczaneler her gün mesai bitince görünür, sabah kalkar.
/// - Yayındaki her cenaze duyurusu ayrı bir durumdur.
///
/// Veriler ilk istendiğinde izlenmeye başlar; [dispose] izlemeyi bitirir.
class CityStatus extends ChangeNotifier {
  /// Bir halkada gösterilen en fazla durum; cenaze duyurularının tamamı kendi
  /// ekranındadır.
  static const _limit = 10;

  final _opened = <LiveData<Object?>>[];

  late final _stories = _open(
    LiveData(CityContentRepository.instance.watchStories),
  );
  late final _rosters = _open(
    LiveData(CityContentRepository.instance.watchDutyRosters),
  );
  late final _notices = _open(
    LiveData(() {
      final now = DateTime.now();
      return DeathNoticeRepository.instance.watchRecent(
        since: DateTime(now.year, now.month, now.day - 7),
      );
    }),
  );

  LiveData<T> _open<T>(LiveData<T> source) {
    _opened.add(source);
    return source..addListener(notifyListeners);
  }

  LiveData<Object?> _sourceOf(StoryChannel channel) => switch (channel) {
    StoryChannel.pharmacy => _rosters,
    StoryChannel.notices => _notices,
    _ => _stories,
  };

  /// Halkada şu an gösterilecek durumlar; henüz yüklenmediyse `null`.
  List<CityStory>? storiesOf(StoryChannel channel, DateTime now) {
    final stories = switch (channel) {
      StoryChannel.pharmacy => _dutyStories(now),
      StoryChannel.notices => switch (_notices.value) {
        null => null,
        final notices => currentNotices(notices, now).map(_noticeStory),
      },
      _ => _stories.value?.where(
        (story) => story.channel == channel && story.isLive(now),
      ),
    };
    return stories?.take(_limit).toList();
  }

  /// Yüklenemeyen halkanın hata açıklaması; önceden gelmiş veri varsa `null`.
  String? errorOf(StoryChannel channel) {
    final source = _sourceOf(channel);
    return source.value == null ? source.error : null;
  }

  void retry(StoryChannel channel) => _sourceOf(channel).retry();

  /// Yüklenemeyen bütün halkaları yeniden dener.
  void retryFailed() {
    for (final source in _opened) {
      if (source.error != null) source.retry();
    }
  }

  /// Menüdeki bilgi sayfası boşken gösterilen açıklama.
  String emptyText(StoryChannel channel, DateTime now) => switch (channel) {
    StoryChannel.pharmacy => switch (_rosterOf(now)?.shiftOn(now)) {
      (final start, _) when now.isBefore(start) =>
        'Nöbetçi eczaneler bugün saat ${clockTime(start)} itibarıyla görünür.',
      _ => 'Nöbetçi eczane listesi henüz yayımlanmadı.',
    },
    StoryChannel.assembly =>
      'Şu an bildirilen acil durum yok. Toplanma yerleri acil durumda burada '
          've ana sayfada görünür.',
    _ => 'Şu an yayında durum yok.',
  };

  DutyRoster? _rosterOf(DateTime day) => _rosters.value
      ?.where((roster) => roster.weekday == day.weekday)
      .firstOrNull;

  /// Süren nöbet: bugün başlayan ya da dün başlayıp bu sabah bitecek olan.
  List<CityStory>? _dutyStories(DateTime now) {
    if (_rosters.value == null) return null;
    for (final day in [now, DateTime(now.year, now.month, now.day - 1)]) {
      final roster = _rosterOf(day);
      if (roster == null || roster.pharmacies.isEmpty) continue;
      final (start, end) = roster.shiftOn(day);
      final story = CityStory(
        id: 'nobetci-eczane',
        channel: StoryChannel.pharmacy,
        headline: 'Nöbetçi eczaneler',
        description:
            '${longDate(start)} ${clockTime(start)} – '
            '${longDate(end)} ${clockTime(end)}',
        places: roster.pharmacies,
        publishedAt: start,
        expiresAt: end,
        sample: roster.sample,
      );
      if (story.isLive(now)) return [story];
    }
    return const [];
  }

  static CityStory _noticeStory(DeathNotice notice) {
    final plan = notice.plan;
    return CityStory(
      // Program sonradan eklenince duyuru yeniden görülmemiş olur.
      id: plan == null ? notice.id : '${notice.id}-program',
      channel: StoryChannel.notices,
      headline: notice.name,
      description: plan == null
          ? 'Cenaze programı henüz belli değil. Belli olunca burada yazacak.'
          : 'Yakınlarının yayımladığı cenaze duyurusu.',
      details: [
        if (plan != null) ...[
          (label: 'Tarih', value: dateAndTime(plan.at)),
          (label: 'Cenaze Namazı', value: plan.prayerText),
          (label: 'Defin Yeri', value: plan.cemetery.name),
        ],
        if (notice.condolence.isNotEmpty)
          (label: 'Taziye', value: notice.condolence),
      ],
      publishedAt: notice.createdAt,
      noticeId: notice.id,
    );
  }

  @override
  void dispose() {
    for (final source in _opened) {
      source.dispose();
    }
    super.dispose();
  }
}
