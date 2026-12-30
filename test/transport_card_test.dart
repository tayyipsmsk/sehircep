// Doğrulanan kriterler: AC-3.3, AC-15.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/screens/transport/transit_card_screen.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';

import 'support/fake_backend.dart';

const _owner = 'citizen-vatandas@demo.com';

void main() {
  // Bu dosyadaki akışlar giriş yapmış bir vatandaşla çalışır.
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  Future<void> pump(WidgetTester tester, Widget screen, {Size? size}) async {
    tester.view.physicalSize = size ?? const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AC-15.4 Kart eklenir, bakiye yüklenir, kart kaldırılıp geri eklenir',
    (tester) async {
      await pump(
        tester,
        TransportScreen(
          onMap: () {},
          onReport: () {},
          onRequests: () {},
          onProfile: () {},
        ),
        size: const Size(320, 740),
      );
      expect(find.text('Bakiye'), findsNothing);
      await tapText(tester, 'Ulaşım Kartım');
      expect(find.text('Henüz kart eklenmedi'), findsOneWidget);

      // Eksik numara kabul edilmez.
      await tapText(tester, 'Kart Ekle');
      await tester.enterText(find.byType(TextField), '54061');
      await tapText(tester, 'Kartı Ekle');
      expect(find.text('Kart numarası 10 haneli olmalıdır.'), findsOneWidget);
      // Banka kartı numarası girilemez: fazla haneler alınmaz.
      await tester.enterText(find.byType(TextField), '4111 1111 1111 1111');
      expect(find.text('4111111111'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '5406127788');
      await tapText(tester, 'Kartı Ekle');
      expect(find.text('•••• 7788'), findsOneWidget);
      expect(find.text('0,00 ₺'), findsOneWidget);
      expect(find.text('Henüz işlem yok'), findsOneWidget);

      await tapText(tester, 'Bakiye Yükle');
      expect(find.textContaining('Gerçek ödeme alınmaz'), findsOneWidget);
      await tapText(tester, '200 ₺');
      await tapText(tester, '200,00 ₺ Yükle');
      expect(find.text('Kartınıza 200,00 ₺ yüklendi.'), findsOneWidget);
      expect(find.text('200,00 ₺'), findsOneWidget);
      expect(find.text('+200,00 ₺'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Kart •••• 7788'), findsOneWidget);
      expect(find.text('200,00 ₺'), findsOneWidget);

      await tapText(tester, 'Ulaşım Kartım');
      await tapText(tester, 'Kartı Kaldır');
      await tester.tap(find.widgetWithText(TextButton, 'Kartı Kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz kart eklenmedi'), findsOneWidget);

      // Aynı numara yeniden eklenince bakiye geri gelir.
      await tapText(tester, 'Kart Ekle');
      await tester.enterText(find.byType(TextField), '5406127788');
      await tapText(tester, 'Kartı Ekle');
      expect(find.text('200,00 ₺'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AC-15.4 Başka tutar yazılır, sınır dışındaki tutar yüklenmez', (
    tester,
  ) async {
    FakeBackend.transitCards.seed(_owner);
    await pump(tester, const TransitCardScreen(ownerId: _owner));
    expect(find.text('−17,50 ₺'), findsOneWidget);
    await tapText(tester, 'Bakiye Yükle');
    await tester.enterText(find.byType(TextField), '5');
    await tester.pumpAndSettle();
    await tapText(tester, '5,00 ₺ Yükle');
    expect(find.textContaining('10 ₺ ile 1.000 ₺ arasında'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Tutar Seçin'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '75');
    await tester.pumpAndSettle();
    await tapText(tester, '75,00 ₺ Yükle');
    expect(find.text('200,00 ₺'), findsOneWidget);
  });

  testWidgets(
    'AC-15.4 Yükleme kaydedilemezse pencere açık kalır, bakiye değişmez',
    (tester) async {
      FakeBackend.transitCards.seed(_owner);
      await pump(tester, const TransitCardScreen(ownerId: _owner));
      await tapText(tester, 'Bakiye Yükle');
      FakeBackend.transitCards.failNext = const AppFailure(
        'Sunucuya ulaşılamadı.',
      );
      await tapText(tester, '100,00 ₺ Yükle');
      expect(find.text('Sunucuya ulaşılamadı.'), findsOneWidget);
      expect(FakeBackend.transitCards.cardOf(_owner)?.balance, 12500);
      await tapText(tester, '100,00 ₺ Yükle');
      expect(FakeBackend.transitCards.cardOf(_owner)?.balance, 22500);
    },
  );

  testWidgets('AC-15.4 Kart okunamazsa hata ve tekrar deneme gösterilir', (
    tester,
  ) async {
    FakeBackend.transitCards
      ..seed(_owner)
      ..streamFailure = const AppFailure('Bilgiler yüklenemedi.');
    await pump(tester, const TransitCardScreen(ownerId: _owner));
    expect(find.text('Henüz kart eklenmedi'), findsNothing);
    FakeBackend.transitCards.streamFailure = null;
    await tapText(tester, 'Tekrar dene');
    expect(find.text('125,00 ₺'), findsOneWidget);
  });

  test('AC-3.3 Tutar yazımı ve yükleme sınırları', () {
    expect(liraText(0), '0,00 ₺');
    expect(liraText(1750), '17,50 ₺');
    expect(liraText(123456789), '1.234.567,89 ₺');
    expect(liraText(-5), '−0,05 ₺');
    const card = TransitCard(
      id: 'k',
      ownerId: _owner,
      number: '5406121234',
      balance: 450000,
    );
    expect(card.maskedNumber, '•••• 1234');
    expect(card.topUpProblem(50000), isNull);
    expect(card.topUpProblem(50100), contains('5.000 ₺'));
    expect(card.topUpProblem(999), contains('10 ₺'));
  });
}
