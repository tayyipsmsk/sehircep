// Doğrulanan kriterler: AC-6.3, AC-9.4, AC-9.5, AC-9.7, AC-10.2, AC-10.5,
//   AC-10.7, AC-10.8, AC-20.2

// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/app.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/citizen_map.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

import 'support/fake_backend.dart';

/// Oturumdaki vatandaşın biri incelenen, biri çözülen iki bildirimi.
void _seedOwnReports() {
  for (final (id, title, status) in [
    ('kendi-1', 'Sönmüş lamba', OperationStatus.inProgress),
    ('kendi-2', 'Konteyner temizliği', OperationStatus.completed),
  ]) {
    FakeBackend.reports.seed(
      Report(
        id: id,
        ownerId: 'citizen-vatandas@demo.com',
        categoryId: 'aydinlatma',
        category: 'Aydınlatma',
        title: title,
        address: 'Atatürk Caddesi',
        location: const LatLng(39.93, 32.86),
        departmentId: 'elektrik-aydinlatma',
        createdAt: DateTime(2026, 12, 20),
        status: status,
      ),
    );
  }
}

final _resolvedReport = Report(
  id: 'cozulen',
  ownerId: 'baska-vatandas',
  categoryId: 'su-kanal',
  category: 'Su & Kanal',
  title: 'Su arızası giderildi',
  address: 'Güneş Sokak',
  location: const LatLng(39.918, 32.8541),
  departmentId: 'su-kanalizasyon',
  createdAt: DateTime(2026, 1, 1, 4),
  status: OperationStatus.completed,
  likeCount: 7,
  resolutionNote: 'Boru değiştirildi.',
  completedAt: DateTime(2026, 1, 3),
);

/// Bildirim formunda fotoğraf ekleyip sonraki adıma geçer.
Future<void> _addPhoto(WidgetTester tester) async {
  await tester.tap(find.text('Fotoğraf Çek'));
  await tester.pumpAndSettle();
}

void main() {
  // Bu dosyadaki akışlar giriş yapmış bir vatandaşla çalışır.
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  testWidgets(
    'AC-20.2 Ana sayfa hava durumu, haber ve piyasa alanlarını gösterir',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Şehriniz'), findsOneWidget);
      expect(find.text('Şehirdeki Gelişmeler'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/city_park.png',
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Döviz & Değerli Madenler'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Döviz & Değerli Madenler'), findsOneWidget);
      expect(find.text('Hızlı Erişim'), findsNothing);
      expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
    },
  );

  testWidgets(
    'AC-20.2 Profil tercihleri ve destek ekranları dar ekranda açılır',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfileScreen(
            name: 'Ayşe Yılmaz',
            roleLabel: 'Vatandaş hesabı',
            initials: 'A',
          ),
        ),
      );
      await tester.tap(find.text('Bildirim Tercihleri'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Etkinlikler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Etkinlikler'));
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Tüm bildirimler açık'), findsOneWidget);
      await tester.tap(find.text('Bildirim Tercihleri'));
      await tester.pumpAndSettle();
      final eventSwitch = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Etkinlikler'),
      );
      expect(eventSwitch.value, isTrue);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Yardım ve Destek'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // Alt menünün altında kalmaması için satırı tamamen görünür yap.
      await tester.ensureVisible(find.text('Yardım ve Destek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yardım ve Destek'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Çağrı Merkezini Ara (153)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Çağrı Merkezini Ara (153)'), findsOneWidget);
    },
  );

  testWidgets('AC-20.2 Profil bilgileri bu ekran açıkken güncellenir', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(
          name: 'Ayşe Yılmaz',
          roleLabel: 'Vatandaş hesabı',
          initials: 'A',
        ),
      ),
    );
    await tester.tap(find.text('Kişisel Bilgiler'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ad ve soyad'),
      'Ayşe Demir',
    );
    await tester.ensureVisible(find.text('Değişiklikleri Kaydet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Değişiklikleri Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Ayşe Demir'), findsOneWidget);
  });

  testWidgets(
    'AC-10.8 İşlemlerim durum filtreleri ve sekmeler dar ekranda çalışır',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      _seedOwnReports();
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Sönmüş lamba'), findsOneWidget);
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Çözüldü'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Çözüldü'));
      await tester.pumpAndSettle();
      expect(find.text('Konteyner temizliği'), findsOneWidget);
      expect(find.text('Sönmüş lamba'), findsNothing);
      await tester.tap(find.text('Vefat Bildirimleri'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz vefat bildiriminiz yok'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-10.8 İşlemlerim haritadaki ortak detay ekranlarını kullanır',
    (tester) async {
      _seedOwnReports();
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sönmüş lamba'));
      await tester.pumpAndSettle();
      expect(find.byType(MapReportDetailScreen), findsOneWidget);
      expect(find.text('Bildirim Detayı'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konteyner temizliği'));
      await tester.pumpAndSettle();
      expect(find.byType(MapReportDetailScreen), findsOneWidget);
      expect(find.text('Çözüm Detayı'), findsOneWidget);
    },
  );

  testWidgets('AC-20.2 Giriş ekranı temel öğeleri gösterir', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();

    expect(find.text(AppBrand.appName), findsOneWidget);
    expect(find.text(AppBrand.tagline), findsOneWidget);
    expect(find.text('Hoş geldiniz'), findsOneWidget);
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Demo hesaplarıyla hızlı giriş'), findsOneWidget);
    expect(find.text('Kayıt olun'), findsOneWidget);
  });

  testWidgets('AC-6.3 Vatandaş kaydı şifre görünürlüğünü ve onayı yönetir', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CitizenRegistrationScreen()),
    );
    expect(find.text('Hesap oluşturun'), findsOneWidget);
    expect(find.text('Ad ve soyad'), findsOneWidget);
    expect(find.text('Şifre (tekrar)'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Şifreyi göster'));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets(
    'AC-6.3 Vatandaş kaydı alanları doğrular ve telefonu biçimlendirir',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: CitizenRegistrationScreen()),
      );
      Finder field(String label) => find.widgetWithText(TextFormField, label);

      await tester.enterText(field('Ad ve soyad'), 'Ayşe');
      await tester.enterText(field('E-posta adresi'), 'ayse@eposta');
      await tester.enterText(field('Telefon numarası'), '05321234567');
      await tester.enterText(field('Şifre'), 'abcdefgh');
      await tester.enterText(field('Şifre (tekrar)'), 'farkli');
      await tester.tap(find.text('Hesap oluştur'));
      await tester.pump();

      expect(find.text('0 532 123 45 67'), findsOneWidget);
      expect(
        find.text('Adınızı ve soyadınızı birlikte girin.'),
        findsOneWidget,
      );
      expect(find.text('Geçerli bir e-posta adresi girin.'), findsOneWidget);
      expect(
        find.text('Şifreniz en az bir harf ve bir rakam içermeli.'),
        findsOneWidget,
      );
      expect(find.text('Şifreler birbiriyle aynı değil.'), findsOneWidget);
    },
  );

  testWidgets('AC-6.3 Vatandaş kaydı KVKK onayı olmadan tamamlanmaz', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CitizenRegistrationScreen()),
    );
    Finder field(String label) => find.widgetWithText(TextFormField, label);

    await tester.enterText(field('Ad ve soyad'), 'Ayşe Yılmaz');
    await tester.enterText(field('E-posta adresi'), 'ayse@eposta.com');
    await tester.enterText(field('Telefon numarası'), '05321234567');
    await tester.enterText(field('Şifre'), 'sehir2026');
    await tester.enterText(field('Şifre (tekrar)'), 'sehir2026');
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pump();
    expect(
      find.textContaining('KVKK Aydınlatma Metni ve Kullanım Koşullarını'),
      findsOneWidget,
    );
    expect(find.byType(CitizenHomeScreen), findsNothing);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(find.byType(CitizenHomeScreen), findsOneWidget);
    expect(find.text('Hesabınız oluşturuldu, hoş geldiniz!'), findsOneWidget);
    // Kayıtta girilen telefon profildeki Kişisel Bilgiler'e taşınır.
    final user = SessionStore.instance.user!;
    expect(user.email, 'ayse@eposta.com');
    expect(ProfileStore.instance.detailsOf(user.id).phone, '0 532 123 45 67');
  });

  testWidgets('AC-20.2 Vatandaş menüsü ve doğrudan arıza bildirimi açılır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    expect(find.text('Acil Toplanma Alanları'), findsOneWidget);
    expect(find.text('Cenaze Hizmetleri'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Arıza Bildir'), findsOneWidget);
    expect(find.text('Fotoğraf ve Konum'), findsOneWidget);
  });

  testWidgets('AC-10.7 Harita durum filtreleri ve pin kartı çalışır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Açık (1)'), findsOneWidget);
    expect(find.text('İnceleniyor (4)'), findsOneWidget);
    expect(find.text('Çözüldü (0)'), findsOneWidget);
    await tester.tap(find.text('Açık (1)'));
    await tester.pump();
    expect(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'), findsNothing);
    await tester.tap(find.text('Açık (1)'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'));
    await tester.pump();
    expect(find.text('9 destekçi'), findsOneWidget);
    await tester.tap(find.byTooltip('Kartı kapat'));
    await tester.pump();
    expect(find.text('9 destekçi'), findsNothing);
  });

  testWidgets('AC-10.7 Harita bildirim ve çözüm detayları seçilen kaydı açar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FakeBackend.reports.seed(_resolvedReport);
    await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'));
    await tester.pump();
    await tester.tap(find.text('Detaylar'));
    await tester.pumpAndSettle();
    expect(find.text('Bildirim Detayı'), findsOneWidget);
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    await tester.tap(find.text('Destekle (9)'));
    await tester.pump();
    expect(find.text('Desteklendi (10)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('10 destekçi'), findsOneWidget);
    await tester.tap(find.byTooltip('Kartı kapat'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Çözüldü: Su arızası giderildi'));
    await tester.pump();
    await tester.tap(find.text('Çözümü Gör'));
    await tester.pumpAndSettle();
    expect(find.text('Çözüm Detayı'), findsOneWidget);
    expect(find.text('Öncesi'), findsOneWidget);
    expect(find.text('Sonrası'), findsOneWidget);
  });

  testWidgets(
    'AC-10.5 Harita bildirimleri okuyamazsa hata gösterir ve yeniden dener',
    (tester) async {
      FakeBackend.reports.streamFailure = const AppFailure('İnternet yok.');
      await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
      await tester.pumpAndSettle();
      expect(find.text('İnternet yok.'), findsOneWidget);
      expect(find.text('Açık (0)'), findsOneWidget);
      FakeBackend.reports.streamFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('İnternet yok.'), findsNothing);
      expect(find.text('Açık (1)'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-10.7 Harita, kullanıcı kaydırana kadar tüm bildirimleri gösterir',
    (tester) async {
      Report far(String id, double latitude) => Report(
        id: id,
        ownerId: 'baska-vatandas',
        categoryId: 'aydinlatma',
        category: 'Aydınlatma',
        title: id,
        address: 'Uzak Sokak',
        location: LatLng(latitude, 32.8541),
        departmentId: 'elektrik-aydinlatma',
        createdAt: DateTime(2026),
      );
      LatLngBounds shown() => tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera
          .visibleBounds;

      await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
      await tester.pumpAndSettle();
      expect(shown().contains(const LatLng(40.1, 32.8541)), isFalse);

      // Bildirimlerin kalanı sonradan gelirse harita onları da kapsar.
      FakeBackend.reports.seed(far('uzak', 40.1));
      await tester.pumpAndSettle();
      expect(shown().contains(const LatLng(40.1, 32.8541)), isTrue);

      await tester.drag(find.byType(FlutterMap), const Offset(120, 60));
      await tester.pumpAndSettle();
      final moved = shown();
      FakeBackend.reports.seed(far('daha-uzak', 41));
      await tester.pumpAndSettle();
      expect(shown(), moved);
    },
  );

  testWidgets(
    'AC-10.7 Haritada arama sonuçları süzer, yol tarifi konumla açılır',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'KALDIRIM TASI');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('^İnceleniyor:')), findsNothing);
      await tester.tap(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'));
      await tester.pump();
      await tester.tap(find.text('Yol Tarifi'));
      await tester.pumpAndSettle();
      expect(FakeBackend.directions.opened, [
        FakeBackend.reports.byId('demo-infrastructure-2').location,
      ]);
      await tester.enterText(find.byType(TextField), 'olmayan yer');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Aramanıza uyan bildirim bulunamadı.'), findsOneWidget);
    },
  );

  testWidgets('AC-10.2 Destek kaydedilemezse sayı değişmez ve nedeni yazılır', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MapReportDetailScreen(reportId: 'demo-infrastructure-2'),
      ),
    );
    await tester.pumpAndSettle();
    FakeBackend.reports.failNext = const AppFailure('İnternet yok.');
    await tester.tap(find.text('Destekle (9)'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet yok.'), findsOneWidget);
    expect(find.text('Destekle (9)'), findsOneWidget);
  });

  testWidgets(
    'AC-9.4 Yakındaki benzer kayıt uyarısından sonra bildirim gönderilir',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      // Telefon, hazır "Kırık kaldırım taşı" bildiriminin birkaç metre yanında.
      FakeBackend.location.point = FakeBackend.reports
          .byId('demo-infrastructure-2')
          .location;
      await tester.pumpWidget(
        const MaterialApp(home: InfrastructureReportScreen()),
      );
      await tester.pumpAndSettle();
      await _addPhoto(tester);
      await tester.scrollUntilVisible(
        find.text('Devam Et'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yol & Kaldırım'));
      await tester.scrollUntilVisible(
        find.text('Devam Et'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      expect(find.text('Yakınınızda benzer bildirim var'), findsOneWidget);
      await tester.ensureVisible(find.text('Yine de Yeni Bildirim Oluştur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yine de Yeni Bildirim Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Adım 3 / 3'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Bildirimi Gönder'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      expect(find.text('Bildiriminiz alındı'), findsOneWidget);
      final sent = FakeBackend.reports.reports.last;
      expect(sent.ownerId, 'citizen-vatandas@demo.com');
      expect(sent.departmentId, 'fen-isleri');
      expect(sent.location, FakeBackend.location.point);
      expect(FakeBackend.reports.photos.saved, isNotEmpty);
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Yol & Kaldırım bildirimi'), findsOneWidget);
      await tester.tap(find.text('Yol & Kaldırım bildirimi'));
      await tester.pumpAndSettle();
      expect(find.text('Alındı'), findsOneWidget);
      expect(find.text('Atatürk Caddesi No: 28, Çankaya'), findsOneWidget);
      // Kişi kendi açık bildirimini destekleyemez.
      expect(find.textContaining('Destekle'), findsNothing);
      await tester.scrollUntilVisible(find.text('Bildirim Alındı'), 200);
      expect(find.text('Bildirim Alındı'), findsOneWidget);
    },
  );

  testWidgets('AC-9.7 Devam eden sorun önceki bildirim bilgileriyle açılır', (
    tester,
  ) async {
    FakeBackend.reports.seed(_resolvedReport);
    await tester.pumpWidget(
      const MaterialApp(home: MapReportDetailScreen(reportId: 'cozulen')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beğen (7)'), findsOneWidget);
    await tester.tap(find.text('Sorun devam ediyorsa bildir'));
    await tester.pumpAndSettle();
    expect(find.text('Önceki çözülmüş bildirim'), findsOneWidget);
    expect(find.text('Su arızası giderildi'), findsOneWidget);
    expect(find.text('Güneş Sokak'), findsNWidgets(2));
    expect(find.text('Sorun devam ediyor.'), findsOneWidget);
    expect(find.text('Adım 1 / 2'), findsOneWidget);
    await _addPhoto(tester);
    await tester.scrollUntilVisible(
      find.text('Devam Et'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Devam Et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('Adım 2 / 2'), findsOneWidget);
    expect(find.text('Sorun Kategorisini Seçin'), findsNothing);
    expect(find.text('Su & Kanal'), findsOneWidget);
  });

  testWidgets(
    'AC-9.5 Ana sayfadan bildirim oluşturup İşlemlerim içinde görür',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      await _addPhoto(tester);
      await tester.scrollUntilVisible(
        find.text('Devam Et'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aydınlatma'));
      await tester.scrollUntilVisible(
        find.text('Devam Et'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Bildirimi Gönder'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      expect(find.textContaining(', Ayşe'), findsOneWidget);
      await tester.tap(find.text('İşlemlerim').last);
      await tester.pumpAndSettle();
      expect(find.text('Aydınlatma bildirimi'), findsOneWidget);
    },
  );
}
