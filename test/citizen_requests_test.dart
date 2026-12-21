import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/infrastructure_requests_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';

void main() {
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'mehmet@ornek.com',
      name: 'Mehmet Kaya',
    ),
  );
  tearDown(() {
    SessionStore.instance.signOut();
    clearInfrastructureRequests();
  });

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('Gönderilen bildirimden İşlemlerim açılır ve Açık sayılır', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      const MaterialApp(home: InfrastructureReportScreen()),
    );
    await tester.tap(find.text('Örnek Fotoğraf Ekle'));
    await tester.pump();
    expect(find.text('Fotoğraf eklendi'), findsOneWidget);
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('Yanmayan sokak lambası'), findsOneWidget);
    await tester.tap(find.text('Aydınlatma'));
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('Bildirimi Onaylayın'), findsOneWidget);
    await tester.tap(find.text('Bildirimi Gönder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İşlemlerime Git'));
    await tester.pumpAndSettle();

    expect(find.byType(MyRequestsScreen), findsOneWidget);
    expect(find.text('Aydınlatma bildirimi'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Açık'));
    await tester.pumpAndSettle();
    expect(find.text('Aydınlatma bildirimi'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
  });

  testWidgets('Boş durum filtresi açıklayıcı bir mesaj gösterir', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Açık'));
    await tester.pumpAndSettle();
    expect(find.text('Bu durumda bildiriminiz yok'), findsOneWidget);
  });

  testWidgets('İşlemlerim profil düğmesi giriş yapan kişiyi açar', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    final profile = tester.widget<ProfileScreen>(find.byType(ProfileScreen));
    expect(profile.name, 'Mehmet Kaya');
  });
}
