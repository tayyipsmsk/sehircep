// Doğrulanan kriterler: AC-6.6, AC-6.11

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';

void main() {
  setUp(SessionStore.instance.signOut);
  tearDown(SessionStore.instance.signOut);

  Future<void> enterAsGuest(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Misafir olarak devam et'));
    await tester.pumpAndSettle();
  }

  testWidgets('AC-6.6 Misafir giriş yapmadan ana sayfaya girer', (
    tester,
  ) async {
    await enterAsGuest(tester);
    expect(find.byType(CitizenHomeScreen), findsOneWidget);
    expect(SessionStore.instance.isGuest, isTrue);
    expect(find.text('Hoş geldiniz'), findsOneWidget);
  });

  testWidgets(
    'AC-6.6 Misafir arıza bildirimi yapamaz, giriş penceresi açılır',
    (tester) async {
      await enterAsGuest(tester);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için giriş yapın'), findsOneWidget);
      expect(find.byType(InfrastructureReportScreen), findsNothing);

      await tester.tap(find.text('Şimdi değil'));
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için giriş yapın'), findsNothing);
      expect(find.byType(CitizenHomeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'AC-6.6 Misafir İşlemlerim yerine giriş ekranına yönlendirilebilir',
    (tester) async {
      await enterAsGuest(tester);
      await tester.tap(find.text('İşlemlerim'));
      await tester.pumpAndSettle();
      expect(find.byType(MyRequestsScreen), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets('AC-6.6 Giriş penceresinden kayıt ekranı açılır', (tester) async {
    await enterAsGuest(tester);
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(find.byType(CitizenRegistrationScreen), findsOneWidget);
  });

  testWidgets(
    'AC-6.6 Misafir herkese açık ulaşım bilgilerini görür, kartını göremez',
    (tester) async {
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
      await tester.tap(find.text('Ulaşım Kartım'));
      await tester.pumpAndSettle();
      expect(find.text('Bu işlem için giriş yapın'), findsOneWidget);
    },
  );

  testWidgets('AC-6.6 Giriş yapan vatandaş korunan işlemleri doğrudan açar', (
    tester,
  ) async {
    SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    expect(find.textContaining(', Ayşe'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Bu işlem için giriş yapın'), findsNothing);
    expect(find.byType(InfrastructureReportScreen), findsOneWidget);
  });

  testWidgets('AC-6.11 Çıkış yapınca oturum kapanır', (tester) async {
    SessionStore.instance.signInCitizen(email: 'vatandas@demo.com');
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış Yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(SessionStore.instance.isGuest, isTrue);
  });
}
