import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/screens/transport/transport_stops_screen.dart';

void main() {
  Future<void> openStops(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: TransportStopsScreen()));
    await tester.pumpAndSettle();
  }

  Future<void> selectPin(WidgetTester tester, String field, String stop) async {
    await tester.ensureVisible(find.text(field));
    await tester.tap(find.text(field));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip(stop));
    await tester.tap(find.byTooltip(stop));
    await tester.pumpAndSettle();
  }

  Future<void> showResults(WidgetTester tester) async {
    final button = find.text('Durağa Gelen Otobüsleri Gör');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Tek biniş durağı için gelen hatlar varış süresiyle gösterilir', (
    tester,
  ) async {
    await openStops(tester);
    expect(find.text('Örnek harita'), findsOneWidget);
    expect(find.text('ŞEHİR'), findsNothing);
    await selectPin(tester, 'Biniş durağı', 'Merkez Meydanı');
    // Biniş seçilince sıradaki seçim iniş durağına geçer.
    expect(
      find.text('Haritadan veya aramadan iniş durağını seçin.'),
      findsOneWidget,
    );
    await showResults(tester);
    expect(find.text('Gelen Otobüsler'), findsOneWidget);
    expect(find.text('Merkez Meydanı durağı'), findsOneWidget);
    final title = tester.getTopLeft(find.text('Gelen Otobüsler')).dy;
    expect(title, inInclusiveRange(0, 844));
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Meydan – Hastane'), findsOneWidget);
    expect(find.text('Üniversite yönü'), findsOneWidget);
    expect(find.text('4 dk'), findsOneWidget);
    expect(find.text('9 dk'), findsOneWidget);
    // En yakın varış önce listelenir.
    expect(
      tester.getTopLeft(find.text('4 dk')).dy,
      lessThan(tester.getTopLeft(find.text('9 dk')).dy),
    );
  });

  testWidgets('Aradaki durakta hatlar iki yönde listelenir', (tester) async {
    await openStops(tester);
    await selectPin(tester, 'Biniş durağı', 'Belediye');
    await showResults(tester);
    expect(find.text('Üniversite yönü'), findsOneWidget);
    expect(find.text('Şehir Hastanesi yönü'), findsOneWidget);
    expect(find.text('Merkez Meydanı yönü'), findsNWidgets(2));
  });

  testWidgets('İniş durağı seçimi uygun hattı süzer, satır hattı açar', (
    tester,
  ) async {
    await openStops(tester);
    await selectPin(tester, 'Biniş durağı', 'Merkez Meydanı');
    await selectPin(tester, 'İniş durağı (isteğe bağlı)', 'Üniversite');
    await showResults(tester);
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Meydan – Hastane'), findsNothing);
    await tester.tap(find.text('Merkez – Üniversite'));
    await tester.pumpAndSettle();
    expect(find.text('Hat Detayı'), findsOneWidget);
    expect(find.text('Merkez Meydanı → Üniversite'), findsOneWidget);
  });

  testWidgets('Aynı durak reddedilir ve ters yön belirtilir', (tester) async {
    await openStops(tester);
    await selectPin(tester, 'Biniş durağı', 'Üniversite');
    await selectPin(tester, 'İniş durağı (isteğe bağlı)', 'Üniversite');
    expect(find.text('Biniş ve iniş durakları farklı olmalı.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await selectPin(tester, 'İniş durağı (isteğe bağlı)', 'Merkez Meydanı');
    await showResults(tester);
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Merkez Meydanı yönü'), findsOneWidget);
    expect(find.text('Meydan – Hastane'), findsNothing);
    await tester.tap(find.text('Merkez – Üniversite'));
    await tester.pumpAndSettle();
    // Dönüş yönündeki hat, ayrıntıda da dönüş yönüyle açılır.
    expect(find.text('Üniversite → Merkez Meydanı'), findsOneWidget);
  });

  testWidgets('Arama ile durak seçilir; olmayan durak için bilgi verilir', (
    tester,
  ) async {
    await openStops(tester);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Bu adla bir durak bulunamadı.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'beled');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biniş durağı olarak seç'));
    await tester.pumpAndSettle();
    expect(find.text('Belediye'), findsWidgets);
    expect(find.text('Biniş durağı olarak seç'), findsNothing);
  });
}
