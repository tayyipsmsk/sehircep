import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';

void main() {
  tearDown(() {
    SessionStore.instance.signOut();
    clearFuneralRequests();
  });

  void usePhone(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openService(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(find.text(title), 200);
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  void signIn() => SessionStore.instance.signInCitizen(
    email: 'vatandas@demo.com',
    name: 'Ayşe Yılmaz',
  );

  testWidgets('Cenaze ekranı üç hizmeti ve hattı gösterir', (tester) async {
    usePhone(tester, size: const Size(320, 740));
    await tester.pumpWidget(
      MaterialApp(home: FuneralServicesScreen(onSubmit: (_) {})),
    );
    expect(find.text('Cenaze Hizmetleri Hattı'), findsOneWidget);
    expect(find.text('Cenaze ve Defin Talebi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mezar Yeri Bul'), 200);
    expect(find.text('Vefat İlanları'), findsOneWidget);
    expect(find.text('Mezar Yeri Bul'), findsOneWidget);
    expect(find.text('Giriş gerekir'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Misafir cenaze talebi için giriş penceresini görür', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(
      MaterialApp(home: FuneralServicesScreen(onSubmit: (_) {})),
    );
    await tester.tap(find.text('Cenaze ve Defin Talebi'));
    await tester.pumpAndSettle();
    expect(find.text('Bu işlem için giriş yapın'), findsOneWidget);
    expect(find.text('Vefat Eden Kişi'), findsNothing);
  });

  testWidgets('Talep üç adımda oluşturulur ve İşlemlerim’de izlenir', (
    tester,
  ) async {
    signIn();
    usePhone(tester, size: const Size(360, 800));
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze, Defin & Vefat Hizmeti'));
    await tester.pumpAndSettle();
    expect(find.text('Giriş gerekir'), findsNothing);
    await tester.tap(find.text('Cenaze ve Defin Talebi'));
    await tester.pumpAndSettle();

    // 1. adım: seçim yapılmadan ilerlenemez.
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan zorunludur.'), findsWidgets);
    expect(find.text('Lütfen bir seçim yapın.'), findsNWidgets(2));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Vefat edenin adı soyadı *'),
      'Örnek Kişi',
    );
    await tester.tap(find.text('Çocuğu'));
    await tester.tap(find.text('Hastane'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Adres veya kurum bilgisi *'),
      'Örnek Hastanesi',
    );
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();

    // 2. adım: yıkama hizmeti listede yok, çadır seçilince adres istenir.
    expect(find.text('İstenen Hizmetler'), findsOneWidget);
    expect(find.textContaining('yıkama'), findsNothing);
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('En az bir hizmet seçin.'), findsWidgets);
    await tester.tap(find.text('Cenaze nakil aracı'));
    await tester.tap(find.text('Taziye çadırı & sandalyesi'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Taziye çadırı adresi *'),
      'Örnek Sok. No: 5',
    );
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();

    // 3. adım: başvuran adı oturumdan gelir; ilan onayı ve özet görünür.
    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Telefon numarası *'),
      '05551234567',
    );
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Talep özeti'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Örnek Kişi'), findsOneWidget);
    await tester.tap(find.text('Talebi Gönder'));
    await tester.pumpAndSettle();

    expect(find.text('Talebiniz alındı'), findsOneWidget);
    final request = funeralRequests.value.single;
    expect(request.publishNotice, isTrue);
    expect(request.services, [
      'Cenaze nakil aracı',
      'Taziye çadırı & sandalyesi',
    ]);
    expect(request.tentAddress, 'Örnek Sok. No: 5');
    expect(request.id, startsWith('CNZ-'));

    await tester.tap(find.text('İşlemlerime Git'));
    await tester.pumpAndSettle();
    expect(find.text('Cenaze ve defin talebi'), findsOneWidget);
    expect(find.text('Alındı'), findsOneWidget);
    await tester.tap(find.text('Cenaze ve defin talebi'));
    await tester.pumpAndSettle();
    expect(find.text('Cenaze Talebi Detayı'), findsOneWidget);
    expect(find.text('Örnek Kişi'), findsOneWidget);
    expect(find.text('Hastane · Örnek Hastanesi'), findsOneWidget);
    expect(find.text('Onaydan sonra yayımlanacak'), findsOneWidget);
    expect(find.text('Talep Alındı'), findsOneWidget);
  });

  testWidgets('Vefat ilanları tarihe ve aramaya göre süzülür', (tester) async {
    usePhone(tester, size: const Size(320, 740));
    await tester.pumpWidget(
      MaterialApp(home: FuneralServicesScreen(onSubmit: (_) {})),
    );
    await openService(tester, 'Vefat İlanları');
    expect(find.text('Örnek ilan 1'), findsOneWidget);
    expect(find.text('Örnek ilan 3'), findsNothing);
    await tester.tap(find.text('Dün'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek ilan 3'), findsOneWidget);
    expect(find.text('Örnek ilan 1'), findsNothing);
    await tester.tap(find.text('Son 7 gün'));
    await tester.enterText(find.byType(TextField), 'güven');
    await tester.pumpAndSettle();
    expect(find.text('Örnek ilan 3'), findsOneWidget);
    expect(find.text('Örnek ilan 2'), findsNothing);
    await tester.enterText(find.byType(TextField), 'bulunmayan');
    await tester.pumpAndSettle();
    expect(find.text('İlan bulunamadı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mezar yeri isimle ve mezarlıkla aranır', (tester) async {
    usePhone(tester, size: const Size(320, 740));
    await tester.pumpWidget(
      MaterialApp(home: FuneralServicesScreen(onSubmit: (_) {})),
    );
    await openService(tester, 'Mezar Yeri Bul');
    expect(find.text('Aradığınız kişinin adını yazın'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ornek');
    await tester.pumpAndSettle();
    expect(find.text('4 kayıt bulundu'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Şehir Mezarlığı'));
    await tester.pumpAndSettle();
    expect(find.text('2 kayıt bulundu'), findsOneWidget);
    expect(find.text('Örnek kayıt 2'), findsOneWidget);
    expect(find.text('Ada'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Yok Böyle');
    await tester.pumpAndSettle();
    expect(find.text('Kayıt bulunamadı'), findsOneWidget);
    expect(find.text('Hattı Ara'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
