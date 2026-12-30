// Doğrulanan kriterler: AC-17.1, AC-17.2, AC-17.3, AC-17.4, AC-17.5

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/screens/profile/profile_support_screens.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    ProfileStore.instance.clear();
    SessionStore.instance.signInCitizen(
      email: 'ayse@demo.com',
      name: 'Ayşe Yılmaz',
    );
  });
  tearDown(SessionStore.instance.signOut);

  void useNarrowPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget profile() => const MaterialApp(
    home: ProfileScreen(
      name: 'Ayşe Yılmaz',
      roleLabel: 'Vatandaş hesabı',
      initials: 'A',
    ),
  );

  testWidgets('AC-17.1 Profil gruplu ayarları ve hesap bilgisini gösterir', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(profile());

    expect(find.text('ŞEHİR'), findsNothing);
    expect(find.text('ayse@demo.com'), findsOneWidget);
    expect(find.text('Vatandaş hesabı'), findsOneWidget);
    expect(find.text('Hesap'), findsOneWidget);
    expect(find.text('Tercihler'), findsOneWidget);
    expect(find.text('3 bildirim türü açık'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Destek'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.text('Çıkış Yap'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Çıkış Yap'), findsOneWidget);
  });

  testWidgets('AC-17.1 Kişisel bilgiler kaydedilir ve hesaba yansır', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(profile());
    await tester.tap(find.text('Kişisel Bilgiler'));
    await tester.pumpAndSettle();

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    expect(find.text('ayse@demo.com'), findsOneWidget);
    await tester.enterText(field('Ad ve soyad'), 'Ayşe Demir');
    await tester.enterText(field('Telefon numarası'), '0532');
    await tester.enterText(field('Mahalle'), 'Cumhuriyet Mahallesi');
    await tester.ensureVisible(find.text('Değişiklikleri Kaydet'));
    await tester.tap(find.text('Değişiklikleri Kaydet'));
    await tester.pump();
    expect(
      find.text('0 5XX XXX XX XX biçiminde bir cep telefonu girin.'),
      findsOneWidget,
    );

    await tester.enterText(field('Telefon numarası'), '05321234567');
    await tester.ensureVisible(find.text('Değişiklikleri Kaydet'));
    await tester.tap(find.text('Değişiklikleri Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Ayşe Demir'), findsOneWidget);
    expect(find.text('Bilgileriniz güncellendi.'), findsOneWidget);
    final user = SessionStore.instance.user!;
    expect(user.name, 'Ayşe Demir');
    final details = ProfileStore.instance.detailsOf(user.id);
    expect(details.phone, '0 532 123 45 67');
    expect(details.district, 'Cumhuriyet Mahallesi');

    // Ekran yeniden açıldığında kayıtlı bilgiler gelir.
    await tester.tap(find.text('Kişisel Bilgiler'));
    await tester.pumpAndSettle();
    expect(find.text('0 532 123 45 67'), findsOneWidget);
  });

  testWidgets('AC-17.1 Değişen ad ana sayfaya ve menüye hemen yansır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Ayşe'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kişisel Bilgiler'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ad ve soyad'),
      'Zehra Demir',
    );
    await tester.ensureVisible(find.text('Değişiklikleri Kaydet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Değişiklikleri Kaydet'));
    await tester.pumpAndSettle();

    // Telefonun geri tuşuyla, açık duran ana sayfaya dönülür.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining(', Zehra'), findsOneWidget);
    expect(find.textContaining('Ayşe'), findsNothing);
    expect(find.text('Z'), findsOneWidget);

    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    expect(find.text('Zehra Demir'), findsOneWidget);

    // Çıkışta ekran kapanırken misafir görünümüne dönmez.
    await tester.tap(find.text('Çıkış Yap'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Misafir'), findsNothing);
    expect(find.textContaining(', Zehra'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('AC-17.2 Bildirim tercihleri profilden çıkınca da korunur', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(profile());
    await tester.tap(find.text('Bildirim Tercihleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Talep durumu'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 bildirim türü açık'), findsOneWidget);

    // Profil kapanıp yeniden açılsa da tercih aynı kalır.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(profile());
    expect(find.text('2 bildirim türü açık'), findsOneWidget);
  });

  testWidgets('AC-17.3 Çıkış yapınca oturum kapanır ve giriş ekranı açılır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(profile());
    await tester.ensureVisible(find.text('Çıkış Yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış Yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(SessionStore.instance.isGuest, isTrue);
  });

  testWidgets('AC-17.4 Şifre değiştirme yeni şifrenin farklı olmasını ister', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: ChangePasswordScreen()));
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Mevcut şifre'), 'sehir2026');
    await tester.enterText(field('Yeni şifre'), 'sehir2026');
    await tester.enterText(field('Yeni şifre tekrar'), 'sehir2026');
    await tester.ensureVisible(find.text('Şifreyi Güncelle'));
    await tester.tap(find.text('Şifreyi Güncelle'));
    await tester.pump();
    expect(
      find.text('Yeni şifre mevcut şifreden farklı olmalı.'),
      findsOneWidget,
    );
  });

  testWidgets('AC-17.5 Gizlilik ekranı yasal metinleri açar', (tester) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyPermissionsScreen()),
    );
    await tester.tap(find.text('Konum'));
    await tester.pump();
    expect(find.textContaining('Konum iznini telefonunuzun'), findsOneWidget);

    await tester.ensureVisible(find.text('KVKK Aydınlatma Metni'));
    await tester.tap(find.text('KVKK Aydınlatma Metni'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6698 sayılı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Anladım'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Anladım'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6698 sayılı'), findsNothing);
  });

  testWidgets('AC-17.5 Yardım soruları yüklenemezse yeniden denenir', (
    tester,
  ) async {
    useNarrowPhone(tester);
    FakeBackend.content.streamFailure = const AppFailure('Bağlantı yok.');
    await tester.pumpWidget(const MaterialApp(home: HelpSupportScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı yok.'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsNothing);

    FakeBackend.content.streamFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsNWidgets(3));

    FakeBackend.content
      ..articles.clear()
      ..changed();
    await tester.pumpAndSettle();
    expect(find.text('Henüz soru eklenmedi'), findsOneWidget);
  });

  testWidgets('AC-17.5 Yardım araması Türkçe harf farkını önemsemez', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: HelpSupportScreen()));
    expect(find.text('Sorular yükleniyor…'), findsOneWidget);
    expect(find.text('Belediye Çağrı Merkezi'), findsOneWidget);
    await tester.pump();
    expect(find.byType(ExpansionTile), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'ulasim kartimi');
    await tester.pump();
    expect(find.byType(ExpansionTile), findsOneWidget);
    expect(find.text('Ulaşım kartımı nasıl eklerim?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('Sonuç bulunamadı'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pump();
    expect(find.byType(ExpansionTile), findsNWidgets(3));
  });

  testWidgets('AC-17.5 Yardım ekranından belediyenin çağrı merkezi aranır', (
    tester,
  ) async {
    useNarrowPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: HelpSupportScreen()));
    await tester.pump();
    final call = find.text('Çağrı Merkezini Ara (153)');
    await tester.scrollUntilVisible(
      call,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(call);
    await tester.pump();
    expect(FakeBackend.phone.dialed, ['153']);

    FakeBackend.phone.works = false;
    await tester.tap(call);
    await tester.pump();
    expect(
      find.text('Arama ekranı açılamadı. Belediye Çağrı Merkezi: 153'),
      findsOneWidget,
    );
  });
}
