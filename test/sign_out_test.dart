import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/providers/transit_card_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';

import 'support/fake_backend.dart';

const _ayse = 'vatandas@demo.com';
const _mehmet = 'mehmet@ornek.com';

String _idOf(String email) => 'citizen-$email';

void _signIn(String email) => SessionStore.instance.signInCitizen(email: email);

Future<void> _addRequestsOf(String email) async {
  await FakeBackend.reports.create(
    ReportDraft(
      categoryId: 'aydinlatma',
      address: 'Deneme sokak 5',
      location: FakeLocationService.phone,
      photo: testPhoto,
      note: 'Lamba yanmıyor',
    ),
    ownerId: _idOf(email),
  );
  FakeBackend.notices.seed('Deneme kişi', ownerId: _idOf(email));
}

void main() {
  tearDown(SessionStore.instance.signOut);

  testWidgets('Vatandaş çıkış yapınca talepleri personel tarafında kalır', (
    tester,
  ) async {
    _signIn(_ayse);
    await _addRequestsOf(_ayse);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış Yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(SessionStore.instance.isGuest, isTrue);

    // Çıkışta canlı izleme kapanır; giriş yapan personel talepleri görür.
    expect(OperationsStore.instance.tickets, isEmpty);
    await SessionStore.instance.signInWithEmail(
      email: 'admin@demo.com',
      password: demoAccountPassword,
    );
    await tester.pump();
    expect(
      OperationsStore.instance.tickets.map((ticket) => ticket.address),
      contains('Deneme sokak 5'),
    );
  });

  testWidgets('İşlemlerim yalnızca talebin sahibine görünür', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _signIn(_ayse);
    await _addRequestsOf(_ayse);

    Future<void> openRequests() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
    }

    Future<void> openFuneralTab() async {
      await tester.tap(find.text('Vefat Bildirimleri'));
      await tester.pumpAndSettle();
    }

    // Başka bir vatandaş, Ayşe'nin taleplerini görmez.
    _signIn(_mehmet);
    await openRequests();
    expect(find.text('Aydınlatma bildirimi'), findsNothing);
    await openFuneralTab();
    expect(find.text('Henüz vefat bildiriminiz yok'), findsOneWidget);

    // Ayşe aynı hesapla dönünce talepleri yerindedir.
    _signIn(_ayse);
    await openRequests();
    expect(find.text('Aydınlatma bildirimi'), findsOneWidget);
    await openFuneralTab();
    expect(find.textContaining('Deneme kişi'), findsOneWidget);
  });

  test('Ulaşım kartı onu ekleyen hesaba aittir', () {
    final card = TransitCardStore.instance;
    var notified = 0;
    void count() => notified++;
    card.addListener(count);
    addTearDown(() {
      card.removeListener(count);
      _signIn(_ayse);
      card.removeCard();
      SessionStore.instance.signOut();
    });

    _signIn(_ayse);
    card.addDemoCard();
    expect(card.hasCard, isTrue);

    SessionStore.instance.signOut();
    expect(card.hasCard, isFalse);
    card.addDemoCard();
    expect(card.hasCard, isFalse, reason: 'Misafir kart ekleyemez');

    _signIn(_mehmet);
    expect(card.hasCard, isFalse);

    _signIn(_ayse);
    expect(card.hasCard, isTrue);
    expect(notified, greaterThanOrEqualTo(4));
  });
}
