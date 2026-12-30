// Doğrulanan kriterler: AC-7.2, AC-7.3, AC-7.4, AC-7.10, AC-8.2

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/city_stories.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

void main() {
  late DateTime now;

  setUp(() {
    now = testEvening;
    NowBuilder.clock = () => now;
    CityStoryStore.instance.reset();
  });
  tearDown(() {
    NowBuilder.clock = DateTime.now;
    CityStoryStore.instance.reset();
  });

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.pump();
  }

  Future<void> openRing(WidgetTester tester, String label) async {
    await openHome(tester);
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Kapat'));
    await tester.pumpAndSettle();
  }

  /// Ekranın sağına ya da soluna dokunur: sonraki ya da önceki durum.
  Future<void> tapSide(WidgetTester tester, double x) async {
    await tester.tapAt(Offset(x, 250));
    await tester.pump();
  }

  Finder ring(StoryChannel channel, String state) =>
      find.byKey(ValueKey('story_ring_${channel.name}_$state'));

  double progress(WidgetTester tester, int index) => tester
      .widget<LinearProgressIndicator>(find.byKey(Key('story-progress-$index')))
      .value!;

  /// Halkanın adı ana sayfada var mı?
  Finder label(StoryChannel channel) => find.text(channel.label);

  testWidgets('AC-8.2 Yalnızca durumu olan halkalar görünür', (tester) async {
    await openRing(tester, 'Su Kesintisi');
    expect(find.text('Örnek veri'), findsOneWidget);
    expect(find.text('2 saat önce'), findsOneWidget);
    await close(tester);
    expect(ring(StoryChannel.outage, 'seen'), findsOneWidget);
    expect(ring(StoryChannel.pharmacy, 'unseen'), findsOneWidget);
    expect(label(StoryChannel.assembly), findsNothing);
    expect(label(StoryChannel.notices), findsNothing);
    // Az sayıda halka soldan dizilir, sayfaya yayılmaz.
    expect(
      tester.getCenter(label(StoryChannel.pharmacy)).dx,
      lessThan(390 / 2),
    );
  });

  testWidgets('AC-8.2 Durum yayımlanınca halka oluşur, süresi dolunca kalkar', (
    tester,
  ) async {
    await openHome(tester);
    expect(label(StoryChannel.assembly), findsNothing);
    FakeBackend.content
      ..stories.add(testAssembly)
      ..changed();
    await tester.pump();
    await tester.pump();
    expect(ring(StoryChannel.assembly, 'unseen'), findsOneWidget);
    now = testAssembly.publishedAt.add(const Duration(days: 1));
    await tester.pump(const Duration(seconds: 15));
    expect(label(StoryChannel.assembly), findsNothing);
  });

  testWidgets('AC-8.2 Elektrik kesintisi ve yol çalışması da halka olur', (
    tester,
  ) async {
    FakeBackend.content.stories.addAll([testPowerCut, testRoadwork]);
    await openRing(tester, 'Elektrik Kesintisi');
    expect(find.text(testPowerCut.headline), findsOneWidget);
    // Durum bitince sıradaki halkaya geçilir.
    await tapSide(tester, 350);
    expect(find.text('Nöbetçi eczaneler'), findsOneWidget);
    await close(tester);
    expect(ring(StoryChannel.power, 'seen'), findsOneWidget);
    expect(ring(StoryChannel.outage, 'unseen'), findsOneWidget);
    expect(ring(StoryChannel.roadwork, 'unseen'), findsOneWidget);
  });

  testWidgets('AC-8.2 Sığmayan halkalar yana kaydırılınca açılır', (
    tester,
  ) async {
    FakeBackend.content.stories.addAll([
      testPowerCut,
      testRoadwork,
      testAssembly,
    ]);
    FakeBackend.notices.seed('Deneme Kişi');
    await openHome(tester);
    final last = label(StoryChannel.notices);
    expect(tester.getCenter(last).dx, greaterThan(390));
    // Beşinci halkanın yalnızca bir bölümü görünür.
    final fifth = tester.getRect(ring(StoryChannel.roadwork, 'unseen'));
    expect(fifth.left, lessThan(390));
    await tester.drag(
      ring(StoryChannel.outage, 'unseen'),
      const Offset(-300, 0),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.getCenter(last).dx, lessThan(390));
    await tester.tap(last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const Key('story-viewer')), findsOneWidget);
    expect(find.text('Deneme Kişi'), findsOneWidget);
    await close(tester);
  });

  testWidgets('AC-8.2 Yüklenirken soluk daireler yer tutar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    for (final channel in StoryChannel.values) {
      expect(ring(channel, 'pending'), findsOneWidget);
      expect(label(channel), findsNothing);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('AC-7.2 Basılı tutunca ilerleme durur ve bırakınca devam eder', (
    tester,
  ) async {
    await openRing(tester, 'Su Kesintisi');
    await tester.pump(const Duration(milliseconds: 400));
    final before = progress(tester, 0);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('story-viewer'))),
    );
    await tester.pump(const Duration(milliseconds: 700));
    final paused = progress(tester, 0);
    await tester.pump(const Duration(seconds: 2));
    expect(progress(tester, 0), closeTo(paused, .01));
    expect(paused, greaterThanOrEqualTo(before));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(progress(tester, 0), greaterThan(paused));
    await close(tester);
  });

  testWidgets('AC-7.2 Uygulama arka plana geçince durum ilerlemez', (
    tester,
  ) async {
    await openRing(tester, 'Su Kesintisi');
    await tester.pump(const Duration(milliseconds: 400));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final paused = progress(tester, 0);
    await tester.pump(const Duration(seconds: 3));
    expect(progress(tester, 0), closeTo(paused, .01));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(progress(tester, 0), greaterThan(paused));
    await close(tester);
  });

  testWidgets('AC-7.2 Süre sonunda görülmemiş halkaya geçer, bitince kapanır', (
    tester,
  ) async {
    await openRing(tester, 'Su Kesintisi');
    await tester.pump(const Duration(seconds: 11));
    await tester.pump();
    expect(find.text('Nöbetçi eczaneler'), findsOneWidget);
    expect(find.text('Örnek Mahalle · Örnek Sokak No: 1'), findsOneWidget);
    expect(find.byIcon(Icons.local_pharmacy_outlined), findsNWidgets(3));
    // Uzaklık ve yol tarifi yalnızca menüdeki sayfadadır.
    expect(find.text('Yol Tarifi'), findsNothing);
    expect(find.text('Konumumu Kullan'), findsNothing);
    await tester.pump();
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('story-viewer')), findsNothing);
    expect(ring(StoryChannel.pharmacy, 'seen'), findsOneWidget);
  });

  testWidgets('AC-7.3 Her cenaze duyurusu ayrı bir durumdur', (tester) async {
    FakeBackend.notices
      ..seed('Geçmiş Kişi', day: -2)
      ..seed('Programsız Kişi')
      ..seed('Yarınki Kişi', day: 1)
      ..seed('Bugünkü Kişi', day: 0);
    await openRing(tester, 'Cenaze Duyuruları');
    // Halkada üç duyuru var; yakın tören önce, geçmiş tören hiç gösterilmez.
    expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
    expect(find.text('Örnek veri'), findsNothing);
    expect(find.text('Bugünkü Kişi'), findsOneWidget);
    expect(find.text('Yarınki Kişi'), findsNothing);
    expect(find.text('Öğle namazı · Merkez Camii'), findsOneWidget);

    await tapSide(tester, 350);
    expect(find.text('Yarınki Kişi'), findsOneWidget);
    expect(find.text('Bugünkü Kişi'), findsNothing);
    expect(progress(tester, 0), 1);

    await tapSide(tester, 350);
    expect(find.text('Programsız Kişi'), findsOneWidget);
    expect(find.textContaining('henüz belli değil'), findsOneWidget);

    // Sola dokununca önceki duyuruya döner.
    await tapSide(tester, 40);
    expect(find.text('Yarınki Kişi'), findsOneWidget);
    await close(tester);
    expect(ring(StoryChannel.notices, 'seen'), findsOneWidget);
  });

  testWidgets('AC-8.2 Yeni duyuru gelince halka renklenir ve ondan başlar', (
    tester,
  ) async {
    FakeBackend.notices.seed('Bugünkü Kişi', day: 0);
    await openRing(tester, 'Cenaze Duyuruları');
    await close(tester);
    expect(ring(StoryChannel.notices, 'seen'), findsOneWidget);

    FakeBackend.notices.seed('Yeni Kişi', day: 1);
    await tester.pumpAndSettle();
    expect(ring(StoryChannel.notices, 'unseen'), findsOneWidget);
    await tester.tap(find.text('Cenaze Duyuruları'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Yeni Kişi'), findsOneWidget);
    await close(tester);
  });

  testWidgets(
    'AC-7.10 Toplanma durumundan alanlar sayfası açılır, dönünce durum sürer',
    (tester) async {
      FakeBackend.content.stories.add(testAssembly);
      await openRing(tester, StoryChannel.assembly.label);
      final open = find.text('Yol Tarifi');
      await tester.ensureVisible(open);
      await tester.pump();
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.text('Acil Toplanma Alanları'), findsOneWidget);
      expect(find.text('Yol Tarifi'), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 12));
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('story-viewer')), findsOneWidget);
      expect(open, findsOneWidget);
      await close(tester);
    },
  );

  testWidgets('AC-7.3 Duyuruyu Aç ayrıntıyı açar, dönünce durum sürer', (
    tester,
  ) async {
    FakeBackend.notices.seed('Bugünkü Kişi', day: 0);
    await openRing(tester, 'Cenaze Duyuruları');
    final open = find.text('Duyuruyu Aç');
    await tester.ensureVisible(open);
    await tester.pump();
    await tester.tap(open);
    await tester.pumpAndSettle();
    expect(find.byType(DeathNoticeDetailScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('story-viewer')), findsOneWidget);
    expect(find.text('Bugünkü Kişi'), findsOneWidget);
    await close(tester);
  });

  testWidgets('AC-8.2 Yüklenemeyen halka dokununca yeniden denenir', (
    tester,
  ) async {
    FakeBackend.notices
      ..seed('Bugünkü Kişi', day: 0)
      ..streamFailure = const AppFailure('Bağlantı yok.');
    await openHome(tester);
    expect(ring(StoryChannel.notices, 'failed'), findsOneWidget);
    expect(ring(StoryChannel.outage, 'unseen'), findsOneWidget);
    FakeBackend.notices.streamFailure = null;
    await tester.tap(find.text('Cenaze Duyuruları'));
    await tester.pumpAndSettle();
    expect(ring(StoryChannel.notices, 'unseen'), findsOneWidget);
  });

  testWidgets('AC-8.2 Ekran okuyucu halkanın durumunu söyler', (tester) async {
    final semantics = tester.ensureSemantics();
    await openHome(tester);
    expect(
      find.bySemanticsLabel('Su Kesintisi, 1 durum, yenisi var'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test(
    'AC-7.4 Görülen durum hesapta saklanır, yenilenince yeniden açılır',
    () async {
      final store = CityStoryStore.instance;
      Future<void> signIn() => SessionStore.instance.signInWithEmail(
        email: 'vatandas@demo.com',
        password: demoAccountPassword,
      );
      await signIn();
      store
        ..markSeen(testOutage)
        ..markSeen(testAssembly);
      SessionStore.instance.signOut();
      expect(store.isSeen(testOutage), isFalse);

      await signIn();
      expect(store.isSeen(testOutage), isTrue);
      expect(store.isSeen(testAssembly), isTrue);
      final renewed = CityStory(
        id: testOutage.id,
        channel: testOutage.channel,
        headline: testOutage.headline,
        publishedAt: testOutage.publishedAt.add(const Duration(days: 1)),
      );
      expect(store.isSeen(renewed), isFalse);

      // Kaydedilemese de durum bu oturumda görülmüş sayılır.
      FakeBackend.users.failNext = const AppFailure('Bağlantı yok.');
      store.markSeen(renewed);
      await Future<void>.delayed(Duration.zero);
      expect(store.isSeen(renewed), isTrue);
      SessionStore.instance.signOut();
    },
  );

  test('AC-7.4 Hesapta en fazla 100 kayıt tutulur, en eskisi silinir', () {
    final store = CityStoryStore.instance;
    CityStory story(int index) => CityStory(
      id: 'durum-$index',
      channel: StoryChannel.outage,
      headline: 'Kesinti',
      publishedAt: DateTime(2026).add(Duration(days: index)),
    );
    for (var i = 0; i <= 100; i++) {
      store.markSeen(story(i));
    }
    expect(store.isSeen(story(0)), isFalse);
    expect(store.isSeen(story(1)), isTrue);
    expect(store.isSeen(story(100)), isTrue);
  });
}
