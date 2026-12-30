// Doğrulanan kriterler: AC-4.8, AC-5.2, AC-7.1, AC-7.3

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/city_status.dart';
import 'package:sehircep/repositories/city_content_repository.dart';

import 'support/fake_backend.dart';

void main() {
  /// Halkaların verilen andaki durumları.
  Future<List<CityStory>> storiesAt(StoryChannel channel, DateTime now) async {
    final status = CityStatus();
    addTearDown(status.dispose);
    expect(status.storiesOf(channel, now), isNull, reason: 'yükleniyor');
    await Future<void>.delayed(Duration.zero);
    return status.storiesOf(channel, now)!;
  }

  CityStory outage({required DateTime publishedAt, DateTime? expiresAt}) =>
      CityStory(
        id: 'kesinti',
        channel: StoryChannel.outage,
        headline: 'Su kesintisi',
        publishedAt: publishedAt,
        expiresAt: expiresAt,
      );

  test('AC-7.1 Su kesintisi 1 gün görünür, sonra kalkar', () {
    final story = outage(publishedAt: DateTime(2026, 6, 10, 14));
    expect(story.isLive(DateTime(2026, 6, 10, 13, 59)), isFalse);
    expect(story.isLive(DateTime(2026, 6, 10, 14)), isTrue);
    expect(story.isLive(DateTime(2026, 6, 11, 13, 59)), isTrue);
    expect(story.isLive(DateTime(2026, 6, 11, 14)), isFalse);
  });

  test('AC-7.1 Bitişi yazılmış durum o saatte kalkar', () {
    final story = outage(
      publishedAt: DateTime(2026, 6, 10, 14),
      expiresAt: DateTime(2026, 6, 10, 17),
    );
    expect(story.isLive(DateTime(2026, 6, 10, 16, 59)), isTrue);
    expect(story.isLive(DateTime(2026, 6, 10, 17)), isFalse);
  });

  test('AC-7.1 Toplanma halkası acil durum bildirilene kadar boştur', () async {
    expect(await storiesAt(StoryChannel.assembly, testEvening), isEmpty);
    FakeBackend.content.stories.add(testAssembly);
    final stories = await storiesAt(StoryChannel.assembly, testEvening);
    expect(stories.single.id, testAssembly.id);
    // Kesinti kendi halkasındadır.
    final outages = await storiesAt(StoryChannel.outage, testEvening);
    expect(outages.single.id, testOutage.id);
  });

  test(
    'AC-7.1 Nöbetçi eczaneler mesai bitince görünür, sabah kalkar',
    () async {
      // 10 Haziran 2026 çarşamba.
      Future<List<CityStory>> at(int day, int hour, [int minute = 0]) =>
          storiesAt(
            StoryChannel.pharmacy,
            DateTime(2026, 6, day, hour, minute),
          );
      expect(await at(10, 18, 59), isEmpty);
      final evening = (await at(10, 19)).single;
      expect(
        evening.description,
        '10 Haziran Çarşamba 19.00 – 11 Haziran Perşembe 09.00',
      );
      expect(evening.places, hasLength(3));
      // Gece yarısından sonra dünün nöbeti sürer.
      final night = (await at(11, 2)).single;
      expect(night.publishedAt, evening.publishedAt);
      expect(await at(11, 9), isEmpty);
      // Ertesi akşamın listesi yeniden görülmemiş sayılır.
      final next = (await at(11, 19)).single;
      expect(next.id, evening.id);
      expect(next.publishedAt.isAfter(evening.publishedAt), isTrue);
    },
  );

  test('AC-7.1 Gündüz, eczanelerin kaçta görüneceği yazılır', () async {
    final status = CityStatus();
    addTearDown(status.dispose);
    final noon = DateTime(2026, 6, 10, 12);
    status.storiesOf(StoryChannel.pharmacy, noon);
    await Future<void>.delayed(Duration.zero);
    expect(
      status.emptyText(StoryChannel.pharmacy, noon),
      'Nöbetçi eczaneler bugün saat 19.00 itibarıyla görünür.',
    );
  });

  test('AC-7.3 Programı eklenen duyuru yeni durum sayılır', () async {
    FakeBackend.notices.seed('Programsız Kişi');
    final before = await storiesAt(StoryChannel.notices, testEvening);
    FakeBackend.notices.notices.clear();
    FakeBackend.notices.seed('Programsız Kişi', day: 1);
    final after = await storiesAt(StoryChannel.notices, testEvening);
    expect(before.single.noticeId, after.single.noticeId);
    expect(before.single.id, isNot(after.single.id));
    expect(after.single.details, hasLength(3));
  });

  test(
    'AC-5.2 Kesinti, yol çalışması ve görülecek yerler haberlerde yer almaz',
    () {
      NewsItem? read(String category) =>
          FirestoreCityContentRepository.newsFrom('haber', {
            'title': 'Başlık',
            'category': category,
          });
      expect(read('outage'), isNull);
      expect(read('roadwork'), isNull);
      expect(read('discover'), isNull);
      expect(read('event')?.category, NewsCategory.event);
    },
  );

  testWidgets(
    'AC-4.8 Telefondaki boş kayıt sunucu cevap verene kadar sayılmaz',
    (tester) async {
      final source = StreamController<({List<int> items, bool unsure})>();
      final lists = <List<int>>[];
      final errors = <Object>[];
      final subscription = confirmedLists(source.stream)
          .listen(lists.add, onError: errors.add);
      source.add((items: [], unsure: true));
      await tester.pump(const Duration(seconds: 7));
      expect(lists, isEmpty);
      expect(errors, isEmpty);
      // Sunucu "gerçekten boş" derse boş liste gelir, hata verilmez.
      source.add((items: [], unsure: false));
      await tester.pump(const Duration(seconds: 10));
      expect(lists, [isEmpty]);
      expect(errors, isEmpty);
      // Cevap hiç gelmezse bağlantı hatası verilir; sonra gelen liste geçerlidir.
      source.add((items: [], unsure: true));
      await tester.pump(const Duration(seconds: 9));
      expect(errors.single, isA<AppFailure>());
      source.add((items: [1], unsure: false));
      await tester.pump();
      expect(lists.last, [1]);
      unawaited(subscription.cancel());
      unawaited(source.close());
      await tester.pump();
    },
  );
}
