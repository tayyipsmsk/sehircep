// Doğrulanan kriterler: AC-7.5, AC-7.9, AC-8.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/city_info_screen.dart';
import 'package:sehircep/screens/citizen/news_detail_screen.dart';
import 'package:sehircep/screens/citizen/news_screen.dart';
import 'package:sehircep/screens/citizen/pharmacies_screen.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() => NowBuilder.clock = () => testEvening);
  tearDown(() => NowBuilder.clock = DateTime.now);

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester, String item) async {
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, item));
    await tester.pumpAndSettle();
  }

  testWidgets('AC-7.5 Ana sayfadaki habere dokununca haberin tamamı açılır', (
    tester,
  ) async {
    await show(tester, const CitizenHomeScreen());
    await tester.tap(find.text(testNews.first.title));
    await tester.pumpAndSettle();
    expect(find.byType(NewsDetailScreen), findsOneWidget);
    expect(find.text('24 Mart 2026'), findsOneWidget);
    expect(find.text('Her gün açık'), findsOneWidget);
    expect(find.text('Yol baştan sona yenilendi.'), findsOneWidget);
    expect(find.text('Bisiklet yolu da açıldı.'), findsOneWidget);
    expect(
      find.text('Örnek haberdir; yer ve tarihler kurgudur.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-7.5 Haber listesi konuya göre süzülür', (tester) async {
    await show(tester, const CitizenHomeScreen());
    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsScreen), findsOneWidget);
    for (final news in testNews) {
      expect(find.text(news.title), findsOneWidget);
    }
    // Haberi olmayan konu süzgeçte yer almaz.
    expect(find.widgetWithText(ChoiceChip, 'Etkinlik'), findsNothing);

    expect(find.widgetWithText(ChoiceChip, 'Şehrimizi Keşfet'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Şehir Projesi'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni köprü ulaşıma açılıyor'), findsOneWidget);
    expect(find.text('Yeni otobüs terminali hizmete açıldı'), findsNothing);
  });

  testWidgets('AC-7.5 Konsoldan eklenen haber açık ekranda hemen görünür', (
    tester,
  ) async {
    await show(tester, const NewsScreen());
    FakeBackend.content
      ..news.insert(
        0,
        NewsItem(
          id: 'yeni',
          title: 'Yeni kütüphane',
          category: NewsCategory.project,
          publishedAt: DateTime.now(),
        ),
      )
      ..changed();
    await tester.pumpAndSettle();
    expect(find.text('Yeni kütüphane'), findsOneWidget);
    expect(find.text('Bugün'), findsOneWidget);
  });

  testWidgets(
    'AC-8.4 Menüdeki haber, eczane ve toplanma alanı sayfaları açılır',
    (tester) async {
      await show(tester, const CitizenHomeScreen());
      await openMenu(tester, 'Şehirdeki Gelişmeler');
      expect(find.byType(NewsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await openMenu(tester, 'Eczaneler');
      expect(find.byType(PharmaciesScreen), findsOneWidget);
      // Durum ekranından farklı olarak kendiliğinden kapanmaz.
      await tester.pump(const Duration(seconds: 15));
      expect(find.text('Örnek Eczanesi'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await openMenu(tester, 'Acil Toplanma Alanları');
      expect(
        find.textContaining('Şu an bildirilen acil durum yok.'),
        findsOneWidget,
      );
      // Acil durum bildirilince açık sayfada hemen görünür.
      FakeBackend.content
        ..stories.add(testAssembly)
        ..changed();
      await tester.pumpAndSettle();
      expect(find.text('Örnek Park toplanma yeri açıldı'), findsOneWidget);
      expect(find.text('Örnek Park'), findsOneWidget);
    },
  );

  testWidgets('AC-7.5 İçerik yüklenemezse ana sayfa kullanılabilir kalır', (
    tester,
  ) async {
    FakeBackend.content.streamFailure = const AppFailure('Bağlantı yok.');
    await show(tester, const CitizenHomeScreen());
    expect(find.text('Bağlantı yok.'), findsOneWidget);
    expect(find.text('Arıza Bildir'), findsOneWidget);
    expect(find.text('Döviz & Değerli Madenler'), findsOneWidget);

    FakeBackend.content.streamFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('story_ring_outage_unseen')),
      findsOneWidget,
    );
    expect(find.text(testNews.first.title), findsOneWidget);
  });

  testWidgets('AC-7.5 Yükleniyor, hata ve boş durumları gösterilir', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NewsScreen()));
    expect(find.text('Haberler yükleniyor…'), findsOneWidget);
    await tester.pumpAndSettle();

    FakeBackend.content
      ..news.clear()
      ..stories.clear()
      ..pharmacies.clear()
      ..rosters.clear()
      ..changed();
    await tester.pumpAndSettle();
    expect(find.text('Henüz haber yok'), findsOneWidget);

    await show(tester, const CitizenHomeScreen());
    expect(find.textContaining('Henüz haber yok.'), findsOneWidget);
    // Yayında durum yokken halka satırı yer kaplamaz.
    for (final channel in StoryChannel.values) {
      expect(find.text(channel.label), findsNothing);
    }

    await tester.pumpWidget(const MaterialApp(home: PharmaciesScreen()));
    await tester.pumpAndSettle();
    expect(
      find.text('Nöbetçi eczane listesi henüz yayımlanmadı.'),
      findsOneWidget,
    );
  });

  for (final screen in <(String, Widget)>[
    ('Haber listesi', const NewsScreen()),
    ('Haber detayı', NewsDetailScreen(testNews.first)),
    (
      'Bilgi sayfası',
      const CityInfoScreen(channel: StoryChannel.outage, title: 'Su Kesintisi'),
    ),
  ]) {
    testWidgets('AC-7.9 ${screen.$1} dar ekranda ve büyük yazıda taşmaz', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: screen.$2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
