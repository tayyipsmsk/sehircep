import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/screens/transport/transport_stops_screen.dart';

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

  testWidgets('Tek biniş durağı için örnek hatlar gösterilir', (tester) async {
    await openStops(tester);
    expect(find.text('Örnek harita'), findsOneWidget);
    await selectPin(tester, 'Biniş durağı', 'Merkez Meydanı');
    await showResults(tester);
    expect(find.text('Uygun Hatlar'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Uygun Hatlar')).dy, lessThan(844));
    expect(tester.getTopLeft(find.text('Uygun Hatlar')).dy, greaterThanOrEqualTo(0));
    expect(find.text('101 · Merkez – Üniversite'), findsOneWidget);
    expect(find.text('102 · Meydan – Hastane'), findsOneWidget);
    expect(find.text('Canlı veriler bağlantı bekliyor.'), findsOneWidget);
    expect(find.text('-- dk'), findsWidgets);
  });

  testWidgets('İniş durağı seçimi uygun hattı süzer', (tester) async {
    await openStops(tester);
    await selectPin(tester, 'Biniş durağı', 'Merkez Meydanı');
    await selectPin(tester, 'İniş durağı (isteğe bağlı)', 'Üniversite');
    await showResults(tester);
    expect(find.text('101 · Merkez – Üniversite'), findsOneWidget);
    expect(find.text('102 · Meydan – Hastane'), findsNothing);
    expect(find.text('Canlı veriler bağlantı bekliyor.'), findsOneWidget);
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
    expect(find.text('101 · Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Örnek · Dönüş'), findsOneWidget);
    expect(find.text('102 · Meydan – Hastane'), findsNothing);
  });
}
