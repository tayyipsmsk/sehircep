import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/city_stories.dart';

void main() {
  setUp(() => CityStoryStore.instance.reset());
  tearDown(() => CityStoryStore.instance.reset());

  Future<void> openFromHome(WidgetTester tester, String label) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('Görülen ve görülmeyen halkalar farklı gösterilir', (
    tester,
  ) async {
    await openFromHome(tester, 'Su Kesintisi');
    expect(find.text('Örnek veri'), findsWidgets);
    expect(CityStoryStore.instance.isViewed(0), isTrue);
    expect(CityStoryStore.instance.isViewed(1), isFalse);
    await tester.tap(find.byTooltip('Kapat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('story_ring_0_seen')), findsOneWidget);
    expect(find.byKey(const ValueKey('story_ring_1_unseen')), findsOneWidget);
  });

  testWidgets('Basılı tutunca ilerleme durur ve bırakınca devam eder', (
    tester,
  ) async {
    await openFromHome(tester, 'Su Kesintisi');
    final progress = find.byKey(const Key('story-progress-0'));
    double value() => tester.widget<LinearProgressIndicator>(progress).value!;
    await tester.pump(const Duration(milliseconds: 400));
    final before = value();
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('story-viewer'))),
    );
    await tester.pump(const Duration(milliseconds: 700));
    final paused = value();
    await tester.pump(const Duration(seconds: 2));
    expect(value(), closeTo(paused, .01));
    expect(paused, greaterThanOrEqualTo(before));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(value(), greaterThan(paused));
    await tester.tap(find.byTooltip('Kapat'));
    await tester.pump(const Duration(milliseconds: 350));
  });

  testWidgets('Süre sonunda açılmamış hikâyelere geçer ve kapanır', (
    tester,
  ) async {
    CityStoryStore.instance.markViewed(1);
    CityStoryStore.instance.markViewed(3);
    await openFromHome(tester, 'Su Kesintisi');
    expect(CityStoryStore.instance.isViewed(2), isFalse);
    await tester.pump(const Duration(seconds: 11));
    await tester.pump();
    expect(CityStoryStore.instance.isViewed(2), isTrue);
    expect(find.byKey(const Key('story-progress-2')), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(seconds: 11));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('story-viewer')), findsNothing);
  });

  testWidgets(
    'Eczane bilgileri örnek veri etiketiyle kart listesinde görünür',
    (tester) async {
      await openFromHome(tester, 'Nöbetçi Eczane');
      expect(find.text('Örnek veri'), findsWidgets);
      expect(find.text('Örnek Eczanesi'), findsOneWidget);
      expect(find.text('Örnek Mahalle · Örnek Sokak No: 1'), findsOneWidget);
      expect(find.byIcon(Icons.local_pharmacy_outlined), findsNWidgets(3));
      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Uygulama arka plana geçince hikâye ilerlemez', (tester) async {
    await openFromHome(tester, 'Su Kesintisi');
    final progress = find.byKey(const Key('story-progress-0'));
    double value() => tester.widget<LinearProgressIndicator>(progress).value!;
    await tester.pump(const Duration(milliseconds: 400));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final paused = value();
    await tester.pump(const Duration(seconds: 3));
    expect(value(), closeTo(paused, .01));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(value(), greaterThan(paused));
    await tester.tap(find.byTooltip('Kapat'));
    await tester.pumpAndSettle();
  });
}
