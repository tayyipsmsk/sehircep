import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/providers/transit_card_store.dart';
import 'package:kentbag/screens/transport/transport_screen.dart';
import 'package:kentbag/providers/session_store.dart';

void main() {
  // Bu dosyadaki akışlar giriş yapmış bir vatandaşla çalışır.
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  testWidgets('Demo kart eklenince ulaşım ana ekranında bakiye görünür', (
    tester,
  ) async {
    final store = TransitCardStore.instance;
    store.removeCard();
    addTearDown(store.removeCard);
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TransportScreen(
          onMap: () {},
          onReport: () {},
          onRequests: () {},
          onProfile: () {},
        ),
      ),
    );
    expect(store.hasCard, isFalse);
    expect(find.text('125,00 ₺'), findsNothing);
    await tester.ensureVisible(find.text('Ulaşım Kartım'));
    await tester.tap(find.text('Ulaşım Kartım'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz kart eklenmedi'), findsOneWidget);
    await tester.ensureVisible(find.text('Kart Ekle'));
    await tester.tap(find.text('Kart Ekle'));
    await tester.pumpAndSettle();
    expect(store.hasCard, isTrue);
    expect(find.text('Örnek kart · Demo'), findsWidgets);
    expect(find.text('125,00 ₺'), findsWidgets);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('125,00 ₺'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('125,00 ₺'), findsOneWidget);
    expect(find.text('Örnek kart · Demo'), findsWidgets);
    await tester.tap(find.text('Ulaşım Kartım').first);
    await tester.pumpAndSettle();
    expect(find.text('Kartı Yönet'), findsOneWidget);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Örnek kart · Demo'));
    await tester.tap(find.text('Örnek kart · Demo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Bakiye Yükle'));
    await tester.tap(find.text('Bakiye Yükle'));
    await tester.pump();
    expect(find.textContaining('Demo bakiyesi değişmez.'), findsOneWidget);
    expect(store.balanceLabel, '125,00 ₺');
    await tester.tap(find.text('Kartı Yönet'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek kartı kaldır'), findsOneWidget);
    await tester.tap(find.text('Kartı Kaldır'));
    await tester.pumpAndSettle();
    expect(store.hasCard, isFalse);
    expect(find.text('Henüz kart eklenmedi'), findsOneWidget);
  });
}
