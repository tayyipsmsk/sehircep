// Doğrulanan kriterler: AC-15.2

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/live_buses.dart';
import 'package:sehircep/screens/transport/transport_line_detail.dart';
import 'package:sehircep/screens/transport/transport_stops_screen.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

/// 5 dakikada bir kalkan, yolu 14 dakika süren hat.
const _busy = TransitLine(
  id: '7',
  number: '7',
  name: 'Sık Hat',
  route: [
    (stop: meydan, minutes: 0),
    (stop: belediye, minutes: 6),
    (stop: hastane, minutes: 14),
  ],
  firstDeparture: 480,
  lastDeparture: 1380,
  headwayMinutes: 5,
);

void main() {
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 6, 10, 9, 1);
    NowBuilder.clock = () => now;
    FakeBackend.transit.network = const TransitNetwork(
      stops: [meydan, belediye, hastane],
      lines: [_busy],
    );
  });
  tearDown(() => NowBuilder.clock = DateTime.now);

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  /// Saati ilerletir ve ekranın yenilenmesini bekler.
  Future<void> pass(WidgetTester tester, Duration time) async {
    now = now.add(time);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Finder bus(DateTime departure, {bool returnTrip = false}) =>
      find.byKey(ValueKey('bus-7-$returnTrip-${departure.toIso8601String()}'));
  DateTime at(int hour, int minute) => DateTime(2026, 6, 10, hour, minute);
  LatLng cameraCenter(WidgetTester tester) =>
      MapCamera.of(tester.element(find.byType(MarkerLayer).first)).center;

  testWidgets(
    'AC-15.2 Hattaki bütün otobüsler haritada ve duraklarda görünür',
    (tester) async {
      await pump(tester, const TransportLineDetailScreen(line: _busy));
      // 08.50, 08.55 ve 09.00 seferleri yolda.
      for (final departure in [at(8, 50), at(8, 55), at(9, 0)]) {
        expect(bus(departure), findsOneWidget);
      }
      expect(find.text('3 otobüs yolda'), findsOneWidget);
      expect(find.text('Şehir Hastanesi durağına 3 dk'), findsOneWidget);
      expect(find.text('Şehir Hastanesi durağına 8 dk'), findsOneWidget);
      expect(find.text('Belediye durağına 5 dk'), findsOneWidget);

      // Geriden gelen otobüs listede öndekinden önce, duraklar arasında yazar.
      double top(String text) => tester.getTopLeft(find.text(text).last).dy;
      expect(top('Belediye durağına 5 dk'), lessThan(top('Belediye')));
      expect(top('Belediye'), lessThan(top('Şehir Hastanesi durağına 8 dk')));
      expect(
        top('Şehir Hastanesi durağına 8 dk'),
        lessThan(top('Şehir Hastanesi durağına 3 dk')),
      );
    },
  );

  testWidgets('AC-15.2 Otobüsler zamanla ilerler, varan iner, kalkan eklenir', (
    tester,
  ) async {
    await pump(tester, const TransportLineDetailScreen(line: _busy));
    final before = tester.getCenter(bus(at(9, 0)));
    await pass(tester, const Duration(minutes: 1));
    expect(tester.getCenter(bus(at(9, 0))), isNot(before));
    expect(find.text('Belediye durağına 4 dk'), findsOneWidget);

    await pass(tester, const Duration(minutes: 3));
    expect(bus(at(8, 50)), findsNothing);
    expect(bus(at(9, 5)), findsOneWidget);
  });

  testWidgets('AC-15.2 Otobüse dokununca bir şey olmaz, harita yerinde kalır', (
    tester,
  ) async {
    await pump(tester, const TransportLineDetailScreen(line: _busy));
    final center = cameraCenter(tester);
    await tester.tapAt(tester.getCenter(bus(at(9, 0))));
    await tester.pumpAndSettle();
    await pass(tester, const Duration(minutes: 1));
    expect(cameraCenter(tester), center);
    expect(find.text('3 otobüs yolda'), findsOneWidget);
    expect(find.textContaining('dokunun'), findsNothing);
  });

  testWidgets(
    'AC-15.2 Harita kaydırılır, düğme hattın tamamını yeniden gösterir',
    (tester) async {
      await pump(tester, const TransportLineDetailScreen(line: _busy));
      final center = cameraCenter(tester);
      await tester.drag(find.byType(FlutterMap), const Offset(60, 40));
      await tester.pumpAndSettle();
      expect(cameraCenter(tester), isNot(center));
      await tester.tap(find.byTooltip('Hattın tamamını göster'));
      await tester.pumpAndSettle();
      expect(cameraCenter(tester).latitude, closeTo(center.latitude, 1e-6));
      expect(cameraCenter(tester).longitude, closeTo(center.longitude, 1e-6));
    },
  );

  testWidgets('AC-15.2 Yön değişince öbür yöndeki otobüsler görünür', (
    tester,
  ) async {
    await pump(tester, const TransportLineDetailScreen(line: _busy));
    await tester.tap(find.text('Dönüş'));
    await tester.pumpAndSettle();
    expect(bus(at(9, 0)), findsNothing);
    expect(bus(at(9, 0), returnTrip: true), findsOneWidget);
    expect(find.text('3 otobüs yolda'), findsOneWidget);
  });

  testWidgets('AC-15.2 Gece yolda otobüs yoksa bu yazar, ilk sefer görünür', (
    tester,
  ) async {
    now = DateTime(2026, 6, 10, 3);
    await pump(tester, const TransportLineDetailScreen(line: _busy));
    expect(find.text('Şu anda yolda otobüs yok'), findsOneWidget);
    expect(find.byType(BusIcon), findsOneWidget);
    expect(find.text('08.00'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AC-15.2 Duraklarda biniş durağına yaklaşan bütün otobüsler görünür',
    (tester) async {
      await pump(tester, const TransportStopsScreen());
      expect(find.textContaining('durağa gelen otobüsler'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('stop-belediye')));
      await tester.pumpAndSettle();
      // Gidişte 09.00; dönüşte 08.55 ve 09.00 seferleri Belediye'ye geliyor.
      expect(find.text('3 otobüs yaklaşıyor'), findsOneWidget);
      expect(bus(at(9, 0)), findsOneWidget);
      expect(bus(at(8, 55), returnTrip: true), findsOneWidget);
      expect(bus(at(9, 0), returnTrip: true), findsOneWidget);
      // Durağı geçmiş otobüs gösterilmez.
      expect(bus(at(8, 50)), findsNothing);

      final approaching = find.text('Sıradaki durak: Belediye');
      expect(approaching, findsNWidgets(3));

      // Otobüs durağa varınca haritadan ve listeden çıkar: 9 dakika sonra
      // yolda yeni kalkan otobüsler vardır, 08.55 seferi yoktur.
      await pass(tester, const Duration(minutes: 9));
      expect(bus(at(8, 55), returnTrip: true), findsNothing);
      expect(bus(at(9, 0)), findsNothing);
      expect(bus(at(9, 10)), findsOneWidget);

      // Otobüsün satırı da hattın ayrıntısını açar.
      final row = find.textContaining('Sıradaki durak:').first;
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Hat Detayı'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AC-15.2 Uzaktan gelen otobüs de haritaya sığar', (tester) async {
    const far = TransitStop(
      id: 'uzak',
      name: 'Uzak Köy',
      location: LatLng(40.2, 32.4),
    );
    FakeBackend.transit.network = const TransitNetwork(
      stops: [belediye, far],
      lines: [
        TransitLine(
          id: '7',
          number: '7',
          name: 'Köy Hattı',
          route: [
            (stop: far, minutes: 0),
            (stop: belediye, minutes: 60),
            (stop: hastane, minutes: 70),
          ],
          firstDeparture: 480,
          lastDeparture: 1380,
          headwayMinutes: 20,
        ),
      ],
    );
    now = DateTime(2026, 6, 10, 9, 1);
    await pump(tester, const TransportStopsScreen());
    await tester.tap(find.byKey(const ValueKey('stop-belediye')));
    await tester.pumpAndSettle();
    final map = tester.getRect(find.byType(FlutterMap));
    for (final departure in [at(8, 20), at(8, 40), at(9, 0)]) {
      // İşaret kenarda kesilmez.
      final marker = tester.getRect(bus(departure));
      expect(map.contains(marker.topLeft), isTrue);
      expect(map.contains(marker.bottomRight), isTrue);
    }
  });

  testWidgets('AC-15.2 Otobüsün altında kalan durak yine seçilebilir', (
    tester,
  ) async {
    // 09.06'da gidiş otobüsü tam Belediye durağındadır.
    now = DateTime(2026, 6, 10, 9, 5, 59);
    await pump(tester, const TransportStopsScreen());
    await tester.tap(find.byKey(const ValueKey('stop-belediye')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Biniş durağı temizle'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stop-hastane')));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('stop-belediye'))),
    );
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('İniş durağı (isteğe bağlı) temizle'),
      findsOneWidget,
    );
  });

  testWidgets('AC-15.2 Küçük ekranda ve büyük yazıda taşmaz', (tester) async {
    await pump(
      tester,
      const TransportLineDetailScreen(line: _busy),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Belediye durağına 5 dk'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await pump(
      tester,
      const TransportStopsScreen(),
      size: const Size(360, 640),
      textScale: 1.3,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('stop-belediye')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stop-belediye')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
