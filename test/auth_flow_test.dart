// Doğrulanan kriterler: AC-6.1, AC-6.2, AC-6.4, AC-6.5, AC-17.2, AC-17.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/admin/admin_panel.dart';
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/profile/profile_support_screens.dart';
import 'package:sehircep/services/auth_service.dart';

import 'support/fake_backend.dart';

void main() {
  tearDown(SessionStore.instance.signOut);

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
  }

  testWidgets('AC-6.1 Yanlış şifreyle giriş yapılamaz, hata mesajı görünür', (
    tester,
  ) async {
    useTallPhone(tester);
    await openApp(tester);
    await tester.enterText(field('E-posta adresi'), 'admin@demo.com');
    await tester.enterText(field('Şifre'), 'yanlis-sifre');
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('E-posta adresi veya şifre hatalı.'), findsOneWidget);
    expect(SessionStore.instance.isGuest, isTrue);
  });

  testWidgets('AC-6.1 Doğru şifreyle giriş rolün paneline açılır', (
    tester,
  ) async {
    useTallPhone(tester);
    await openApp(tester);
    await tester.enterText(field('E-posta adresi'), 'Admin@Demo.com ');
    await tester.enterText(field('Şifre'), demoAccountPassword);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminPanel), findsOneWidget);
    expect(SessionStore.instance.user?.id, 'u-admin');
  });

  testWidgets(
    'AC-6.2 Kayıt hesap ve kullanıcı belgesi açar, yeni şifreyle girilir',
    (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const MaterialApp(home: CitizenRegistrationScreen()),
      );
      await tester.enterText(field('Ad ve soyad'), 'Mehmet Kaya');
      await tester.enterText(field('E-posta adresi'), 'Mehmet@Eposta.com');
      await tester.enterText(field('Telefon numarası'), '05551112233');
      await tester.enterText(field('Şifre'), 'sehir2026');
      await tester.enterText(field('Şifre (tekrar)'), 'sehir2026');
      await tester.tap(find.byType(Checkbox));
      await tester.tap(find.text('Hesap oluştur'));
      await tester.pumpAndSettle();

      expect(find.byType(CitizenHomeScreen), findsOneWidget);
      final saved = FakeBackend.users.profiles['citizen-mehmet@eposta.com']!;
      expect(saved.user.name, 'Mehmet Kaya');
      expect(saved.user.email, 'mehmet@eposta.com');
      expect(saved.details.phone, '0 555 111 22 33');
      expect(
        FakeBackend.auth.passwordIs('mehmet@eposta.com', 'sehir2026'),
        isTrue,
      );
    },
  );

  testWidgets('AC-6.2 Kayıtlı e-postayla ikinci hesap açılamaz', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      const MaterialApp(home: CitizenRegistrationScreen()),
    );
    await tester.enterText(field('Ad ve soyad'), 'Ayşe Yılmaz');
    await tester.enterText(field('E-posta adresi'), 'vatandas@demo.com');
    await tester.enterText(field('Telefon numarası'), '05321234567');
    await tester.enterText(field('Şifre'), 'sehir2026');
    await tester.enterText(field('Şifre (tekrar)'), 'sehir2026');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();

    expect(find.byType(CitizenHomeScreen), findsNothing);
    expect(
      find.text(
        'Bu e-posta adresiyle kayıtlı bir hesap var. Giriş yapmayı deneyin.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-6.2 Profil belgesi yazılamazsa yarım hesap silinir', (
    tester,
  ) async {
    FakeBackend.users.failNext = const AppFailure('Bilgiler kaydedilemedi.');
    await expectLater(
      SessionStore.instance.registerCitizen(
        name: 'Deniz Ak',
        email: 'deniz@eposta.com',
        phone: '',
        password: 'sehir2026',
      ),
      throwsA(isA<AppFailure>()),
    );
    expect(SessionStore.instance.isGuest, isTrue);
    expect(FakeBackend.auth.currentUserId, isNull);
  });

  testWidgets('AC-6.4 Şifremi unuttum yenileme bağlantısı gönderir', (
    tester,
  ) async {
    useTallPhone(tester);
    await openApp(tester);
    await tester.enterText(field('E-posta adresi'), 'vatandas@demo.com');
    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();
    expect(find.text('Şifrenizi yenileyin'), findsOneWidget);
    await tester.tap(find.text('Bağlantı gönder'));
    await tester.pumpAndSettle();
    expect(FakeBackend.auth.resetRequests, ['vatandas@demo.com']);
    expect(find.text('E-postanızı kontrol edin'), findsOneWidget);
    await tester.tap(find.text('Giriş ekranına dön'));
    await tester.pumpAndSettle();
    expect(find.text('E-postanızı kontrol edin'), findsNothing);
  });

  testWidgets('AC-17.4 Şifre değiştirme mevcut şifreyi doğrular', (
    tester,
  ) async {
    useTallPhone(tester);
    await SessionStore.instance.signInWithEmail(
      email: 'vatandas@demo.com',
      password: demoAccountPassword,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ChangePasswordScreen(),
                ),
              ),
              child: const Text('Aç'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Mevcut şifre'), 'yanlis-sifre');
    await tester.enterText(field('Yeni şifre'), 'yeniSifre42');
    await tester.enterText(field('Yeni şifre tekrar'), 'yeniSifre42');
    await tester.tap(find.text('Şifreyi Güncelle'));
    await tester.pumpAndSettle();
    expect(find.text('Mevcut şifreniz hatalı.'), findsOneWidget);
    expect(find.byType(ChangePasswordScreen), findsOneWidget);

    await tester.enterText(field('Mevcut şifre'), demoAccountPassword);
    await tester.tap(find.text('Şifreyi Güncelle'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordScreen), findsNothing);
    expect(find.text('Şifreniz güncellendi.'), findsOneWidget);
    expect(
      FakeBackend.auth.passwordIs('vatandas@demo.com', 'yeniSifre42'),
      isTrue,
    );
  });

  testWidgets('AC-6.5 Önceki oturum açılışta hatırlanır', (tester) async {
    FakeBackend.auth.restoredUserId = 'u-admin';
    await openApp(tester);
    expect(find.byType(AdminPanel), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('AC-6.5 Açılışta bağlantı hatası tekrar denenebilir', (
    tester,
  ) async {
    FakeBackend.auth.restoredUserId = 'u-citizen';
    FakeBackend.users.failNext = const AppFailure(
      'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
    );
    await openApp(tester);
    expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);

    // Hata sonrası oturum kapanır; tekrar denemede giriş ekranı açılır.
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('AC-17.2 Bildirim tercihi kaydedilemezse eski hâline döner', (
    tester,
  ) async {
    await SessionStore.instance.signInWithEmail(
      email: 'vatandas@demo.com',
      password: demoAccountPassword,
    );
    final store = ProfileStore.instance;
    final before = store.detailsOf('u-citizen').isOn(NotificationTopic.events);
    FakeBackend.users.failNext = const AppFailure('Bilgiler kaydedilemedi.');
    await expectLater(
      store.setNotification('u-citizen', NotificationTopic.events, !before),
      throwsA(isA<AppFailure>()),
    );
    expect(store.detailsOf('u-citizen').isOn(NotificationTopic.events), before);

    await store.setNotification('u-citizen', NotificationTopic.events, !before);
    expect(
      FakeBackend.users.profiles['u-citizen']!.details.isOn(
        NotificationTopic.events,
      ),
      !before,
    );
  });
}
