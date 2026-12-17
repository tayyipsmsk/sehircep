import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/screens/transport/transport_screen.dart';

void main() {
  testWidgets('Ulaşım giriş ekranı üç hizmeti dar ekranda gösterir', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: TransportScreen(
      onMap: () {}, onReport: () {}, onRequests: () {}, onProfile: () {},
    )));
    expect(find.text('Ulaşım & Akıllı Durak'), findsOneWidget);
    expect(find.text('Hatlar'), findsOneWidget);
    expect(find.text('Duraklar'), findsOneWidget);
    expect(find.text('Ulaşım Kartım'), findsOneWidget);
    expect(find.byWidgetPredicate((widget) => widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/images/transport_hero.png'), findsOneWidget);
    await tester.tap(find.text('Hatlar'));
    await tester.pumpAndSettle();
    expect(find.text('101 · Merkez – Üniversite'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '102');
    await tester.pumpAndSettle();
    expect(find.text('101 · Merkez – Üniversite'), findsNothing);
    await tester.tap(find.text('102 · Meydan – Hastane'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek gösterim'), findsOneWidget);
    expect(find.text('Canlı takip için bağlantı gerekli'), findsOneWidget);
    await tester.tap(find.text('Dönüş'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1. Şehir Hastanesi'));
    expect(find.text('1. Şehir Hastanesi'), findsOneWidget);
    await tester.ensureVisible(find.text('Sefer Saatleri'));
    await tester.tap(find.text('Sefer Saatleri'));
    await tester.pumpAndSettle();
    expect(find.text('Sefer saatleri için ulaşım verisi bağlantısı gerekli.'), findsOneWidget);
  });
}
