// Doğrulanan kriterler: AC-6.11, AC-10.8, AC-15.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';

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

  testWidgets(
    'AC-6.11 Vatandaş çıkış yapınca talepleri personel tarafında kalır',
    (tester) async {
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
    },
  );

  testWidgets('AC-10.8 İşlemlerim yalnızca talebin sahibine görünür', (
    tester,
  ) async {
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

  testWidgets('AC-15.4 Ulaşım kartı onu ekleyen hesaba aittir', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FakeBackend.transitCards.seed(_idOf(_ayse));
    _signIn(_ayse);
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
    await tester.pumpAndSettle();
    expect(find.text('125,00 ₺'), findsOneWidget);

    // Çıkış yapılınca ve başka hesapla girilince bakiye görünmez.
    SessionStore.instance.signOut();
    await tester.pumpAndSettle();
    expect(find.text('125,00 ₺'), findsNothing);
    expect(find.text('Giriş gerekir'), findsOneWidget);
    _signIn(_mehmet);
    await tester.pumpAndSettle();
    expect(find.text('125,00 ₺'), findsNothing);

    _signIn(_ayse);
    await tester.pumpAndSettle();
    expect(find.text('125,00 ₺'), findsOneWidget);
  });
}
