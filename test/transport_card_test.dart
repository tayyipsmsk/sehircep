import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/transit_card_store.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';
import 'package:sehircep/providers/session_store.dart';

void main() {
  // Bu dosyadaki akışlar giriş yapmış bir vatandaşla çalışır.
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  testWidgets('Kart eklenince ulaşım ana ekranında bakiye özeti görünür', (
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
    expect(find.text('Giriş gerekir'), findsNothing);
    expect(find.text('125,00 ₺'), findsNothing);
    await tester.ensureVisible(find.text('Ulaşım Kartım'));
    await tester.tap(find.text('Ulaşım Kartım'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz kart eklenmedi'), findsOneWidget);
    await tester.ensureVisible(find.text('Kart Ekle'));
    await tester.tap(find.text('Kart Ekle'));
    await tester.pumpAndSettle();
    expect(store.hasCard, isTrue);
    expect(find.text('Örnek kart'), findsOneWidget);
    expect(find.text('125,00 ₺'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kart, bakiye ve işlemler örnektir.'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Son İşlemler'), findsOneWidget);
    expect(find.text('+100,00 ₺'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('125,00 ₺'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kart •••• 1234'), findsOneWidget);
    await tester.ensureVisible(find.text('125,00 ₺'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('125,00 ₺'));
    await tester.pumpAndSettle();
    expect(find.text('Kartı Yönet'), findsOneWidget);

    await tester.tap(find.text('Bakiye Yükle'));
    await tester.pump();
    expect(
      find.textContaining('ödeme altyapısı bağlandığında'),
      findsOneWidget,
    );
    expect(store.balanceLabel, '125,00 ₺');
    await tester.tap(find.text('Kartı Yönet'));
    await tester.pumpAndSettle();
    expect(find.text('Kartı kaldır'), findsOneWidget);
    await tester.tap(find.text('Kartı Kaldır'));
    await tester.pumpAndSettle();
    expect(store.hasCard, isFalse);
    expect(find.text('Henüz kart eklenmedi'), findsOneWidget);
  });
}
