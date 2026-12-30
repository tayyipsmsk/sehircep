// Doğrulanan kriterler: AC-15.3

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/transport_stops_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/city_map.dart';

import 'support/fake_backend.dart';

void main() {
  const boarding = 'Biniş durağı';
  const destination = 'İniş durağı (isteğe bağlı)';

  Future<void> openStops(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(home: TransportStopsScreen()));
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester, String field) async {
    await tester.ensureVisible(find.text(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text(field));
    await tester.pumpAndSettle();
  }

  /// Durağı alanın açtığı listeden seçer.
  Future<void> selectFromList(
    WidgetTester tester,
    String field,
    String stop,
  ) async {
    await openList(tester, field);
    await tester.tap(find.widgetWithText(ListTile, stop));
    await tester.pumpAndSettle();
  }

  Future<void> selectPin(WidgetTester tester, String stop) async {
    await tester.ensureVisible(find.byTooltip(stop));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(stop));
    await tester.pumpAndSettle();
  }

  /// Satırı ekrana getirip dokunur.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AC-15.3 Tek biniş durağı için gelen hatlar varış süresiyle gösterilir',
    (tester) async {
      await openStops(tester);
      expect(find.byType(CityMap), findsOneWidget);
      expect(find.text('ŞEHİR'), findsNothing);
      expect(find.text('Gelen Otobüsler'), findsNothing);
      await selectPin(tester, 'Merkez Meydanı');
      // Biniş seçilince sıradaki seçim iniş durağına geçer.
      expect(
        find.text('Listeden veya haritadan iniş durağını seçin.'),
        findsOneWidget,
      );
      expect(find.text('Gelen Otobüsler'), findsOneWidget);
      expect(find.text('Merkez Meydanı durağı'), findsOneWidget);
      // Liste ayrı bir düğmeye basmadan, haritanın hemen altında çıkar.
      expect(
        tester.getTopLeft(find.text('Gelen Otobüsler')).dy,
        greaterThan(tester.getBottomLeft(find.byType(CityMap)).dy),
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('Merkez – Üniversite'), findsOneWidget);
      expect(find.text('Meydan – Hastane'), findsOneWidget);
      expect(find.text('Üniversite yönü'), findsOneWidget);
      expect(find.text('Şehir Hastanesi yönü'), findsOneWidget);
      expect(
        find.textContaining('sefer saatlerinden hesaplanır'),
        findsOneWidget,
      );
      await tapText(tester, 'Yol Tarifi');
      expect(FakeBackend.directions.opened, [meydan.location]);

      // Biniş durağı temizlenince liste de kalkar.
      await tester.ensureVisible(find.byTooltip('$boarding temizle'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('$boarding temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Gelen Otobüsler'), findsNothing);
    },
  );

  testWidgets('AC-15.3 Aradaki durakta hatlar iki yönde listelenir', (
    tester,
  ) async {
    await openStops(tester);
    await selectPin(tester, 'Belediye');
    expect(find.text('Üniversite yönü'), findsOneWidget);
    expect(find.text('Şehir Hastanesi yönü'), findsOneWidget);
    expect(find.text('Merkez Meydanı yönü'), findsNWidgets(2));
  });

  testWidgets(
    'AC-15.3 İniş durağı seçimi uygun hattı süzer, satır hattı açar',
    (tester) async {
      await openStops(tester);
      await selectFromList(tester, boarding, 'Merkez Meydanı');
      await selectFromList(tester, destination, 'Üniversite');
      expect(find.text('Merkez – Üniversite'), findsOneWidget);
      expect(find.text('Meydan – Hastane'), findsNothing);
      await tapText(tester, 'Merkez – Üniversite');
      expect(find.text('Hat Detayı'), findsOneWidget);
      expect(find.text('Merkez Meydanı → Üniversite'), findsOneWidget);
    },
  );

  testWidgets('AC-15.3 Aynı durak reddedilir ve ters yön belirtilir', (
    tester,
  ) async {
    await openStops(tester);
    await selectPin(tester, 'Üniversite');
    await selectPin(tester, 'Üniversite');
    expect(find.text('Biniş ve iniş durakları farklı olmalı.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await selectPin(tester, 'Merkez Meydanı');
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Merkez Meydanı yönü'), findsOneWidget);
    expect(find.text('Meydan – Hastane'), findsNothing);
    await tapText(tester, 'Merkez – Üniversite');
    // Dönüş yönündeki hat, ayrıntıda da dönüş yönüyle açılır.
    expect(find.text('Üniversite → Merkez Meydanı'), findsOneWidget);
  });

  testWidgets(
    'AC-15.3 Alanlar üstte durur, oka dokununca duraklar listelenir',
    (tester) async {
      await openStops(tester);
      final map = tester.getTopLeft(find.byType(CityMap)).dy;
      expect(tester.getBottomLeft(find.text(boarding)).dy, lessThan(map));
      expect(tester.getBottomLeft(find.text(destination)).dy, lessThan(map));

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('Biniş Durağı Seçin'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(testNetwork.stops.length));
      // Her durağın altında oradan geçen hatlar yazar.
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Belediye'),
          matching: find.text('Hatlar: 101, 102'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ListTile, 'Belediye'));
      await tester.pumpAndSettle();
      expect(find.text('Biniş Durağı Seçin'), findsNothing);
      expect(find.text('Belediye'), findsWidgets);

      // Biniş durağı, iniş durağı listesinde çıkmaz.
      await openList(tester, destination);
      expect(find.text('İniş Durağı Seçin'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Belediye'), findsNothing);
      await tester.tap(find.widgetWithText(ListTile, 'Üniversite'));
      await tester.pumpAndSettle();

      // Seçilen durak yeniden açılan listede işaretlidir ve değiştirilebilir.
      await openList(tester, destination);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Üniversite'),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('AC-15.3 Uzun durak listesi kaydırılır, son durak seçilebilir', (
    tester,
  ) async {
    FakeBackend.transit.network = TransitNetwork(
      stops: [
        for (var i = 1; i <= 30; i++)
          TransitStop(
            id: 's$i',
            name: 'Durak $i',
            location: LatLng(39.93 + i / 1000, 32.86),
          ),
      ],
      lines: testNetwork.lines,
    );
    await openStops(tester);
    await openList(tester, boarding);
    final last = find.widgetWithText(ListTile, 'Durak 30');
    expect(last, findsNothing);
    await tester.scrollUntilVisible(
      last,
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.text('Durak 30'), findsWidgets);
  });

  testWidgets(
    'AC-15.3 Listede durak aranır; olmayan durak için bilgi verilir',
    (tester) async {
      await openStops(tester);
      await openList(tester, boarding);
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Bu adla bir durak bulunamadı.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'beled');
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      expect(find.text('Belediye'), findsWidgets);
    },
  );

  testWidgets('AC-15.3 Liste vazgeçilince kapanır, durak haritadan seçilir', (
    tester,
  ) async {
    await openStops(tester);
    await openList(tester, destination);
    await tester.tapAt(const Offset(195, 60));
    await tester.pumpAndSettle();
    expect(find.text('İniş Durağı Seçin'), findsNothing);
    await selectPin(tester, 'Üniversite');
    // Dokunulan alan iniş durağıydı; biniş durağı boş kalır.
    expect(find.byTooltip('$destination temizle'), findsOneWidget);
    expect(find.byTooltip('$boarding temizle'), findsNothing);
  });

  testWidgets('AC-15.3 Küçük ekranda, büyük yazıda ve klavye açıkken taşmaz', (
    tester,
  ) async {
    await openStops(tester, size: const Size(360, 640), textScale: 1.3);
    await openList(tester, boarding);
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ListTile), findsWidgets);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-15.3 Konuma en yakın durak biniş durağı olur', (
    tester,
  ) async {
    FakeBackend.location.point = const LatLng(39.9302, 32.8601);
    await openStops(tester);
    await tester.tap(find.byTooltip('En yakın durağı seç'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Size en yakın durak: Belediye'),
      findsOneWidget,
    );
    expect(find.text('Belediye durağı'), findsOneWidget);
  });

  testWidgets('AC-15.3 Konum alınamazsa nedeni söylenir, durak elle seçilir', (
    tester,
  ) async {
    FakeBackend.location.failure = const LocationFailure(
      'Konum izni verilmedi.',
    );
    await openStops(tester);
    await tester.tap(find.byTooltip('En yakın durağı seç'));
    await tester.pumpAndSettle();
    expect(find.text('Konum izni verilmedi.'), findsOneWidget);
    await selectPin(tester, 'Belediye');
    expect(find.text('Gelen Otobüsler'), findsOneWidget);
  });
}
