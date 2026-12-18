// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:kentbag/app.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/screens/auth/citizen_registration_screen.dart';
import 'package:kentbag/screens/citizen/my_requests_screen.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart';
import 'package:kentbag/screens/citizen/infrastructure_report.dart';
import 'package:kentbag/screens/citizen/citizen_map.dart';
import 'package:kentbag/screens/citizen/map_report_detail.dart';
import 'package:kentbag/providers/funeral_requests_store.dart';
import 'package:kentbag/screens/funeral/funeral_services.dart';
import 'package:kentbag/screens/profile/profile_screen.dart';
import 'package:kentbag/providers/infrastructure_requests_store.dart';
import 'package:kentbag/providers/session_store.dart';

void main() {
  // Bu dosyadaki akışlar giriş yapmış bir vatandaşla çalışır.
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'vatandas@demo.com',
      name: 'Ayşe Yılmaz',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  testWidgets('Ana sayfa hava durumu, haber ve piyasa alanlarını gösterir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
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
  });

  testWidgets('Profil tercihleri ve destek ekranları dar ekranda açılır', (
    tester,
  ) async {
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
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bildirim Tercihleri'));
    await tester.pumpAndSettle();
    final eventSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Etkinlikler'),
    );
    expect(eventSwitch.value, isTrue);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yardım ve Destek'));
    await tester.pumpAndSettle();
    expect(find.text('Canlı Destek'), findsOneWidget);
    expect(find.text('E-posta Gönder'), findsOneWidget);
  });

  testWidgets('Profil bilgileri bu ekran açıkken güncellenir', (tester) async {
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

  testWidgets('İşlemlerim durum filtreleri ve sekmeler dar ekranda çalışır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    expect(find.text('Sokak lambası çalışmıyor'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Çözüldü'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Çözüldü'));
    await tester.pumpAndSettle();
    expect(find.text('Konteyner temizliği'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
    await tester.tap(find.text('Cenaze Talepleri'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz cenaze talebiniz yok'), findsOneWidget);
  });

  testWidgets('İşlemlerim haritadaki ortak detay ekranlarını kullanır', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.tap(find.text('Sokak lambası çalışmıyor'));
    await tester.pumpAndSettle();
    expect(find.byType(MapReportDetailScreen), findsOneWidget);
    expect(find.text('Bildirim Detayı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konteyner temizliği'));
    await tester.pumpAndSettle();
    expect(find.byType(MapReportDetailScreen), findsOneWidget);
    expect(find.text('Çözüm Detayı'), findsOneWidget);
  });

  testWidgets('Giriş ekranı temel öğeleri gösterir', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartCityApp());

    expect(find.text(AppBrand.appName), findsOneWidget);
    expect(find.text(AppBrand.tagline), findsOneWidget);
    expect(find.text('Hoş geldiniz'), findsOneWidget);
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Demo hesaplarıyla hızlı giriş'), findsOneWidget);
    expect(find.text('Kayıt olun'), findsOneWidget);
  });

  testWidgets('Vatandaş kaydı şifre görünürlüğünü ve onayı yönetir', (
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

  testWidgets('Vatandaş kaydı alanları doğrular ve telefonu biçimlendirir', (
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

    await tester.enterText(field('Ad ve soyad'), 'Ayşe');
    await tester.enterText(field('E-posta adresi'), 'ayse@eposta');
    await tester.enterText(field('Telefon numarası'), '05321234567');
    await tester.enterText(field('Şifre'), 'abcdefgh');
    await tester.enterText(field('Şifre (tekrar)'), 'farkli');
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pump();

    expect(find.text('0 532 123 45 67'), findsOneWidget);
    expect(find.text('Adınızı ve soyadınızı birlikte girin.'), findsOneWidget);
    expect(find.text('Geçerli bir e-posta adresi girin.'), findsOneWidget);
    expect(
      find.text('Şifreniz en az bir harf ve bir rakam içermeli.'),
      findsOneWidget,
    );
    expect(find.text('Şifreler birbiriyle aynı değil.'), findsOneWidget);
  });

  testWidgets('Vatandaş kaydı KVKK onayı olmadan tamamlanmaz', (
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
  });

  testWidgets('Vatandaş menüsü ve doğrudan arıza bildirimi açılır', (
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
    expect(find.text('Cenaze, Defin & Vefat Hizmeti'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Arıza Bildir'), findsOneWidget);
    expect(find.text('Fotoğraf ve Konum'), findsOneWidget);
  });

  testWidgets('Harita durum filtreleri ve pin kartı çalışır', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
    expect(find.text('Açık (12)'), findsOneWidget);
    expect(find.text('İnceleniyor (5)'), findsOneWidget);
    expect(find.text('Çözüldü (8)'), findsOneWidget);
    await tester.tap(find.text('Açık (12)'));
    await tester.pump();
    expect(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'), findsNothing);
    await tester.tap(find.text('Açık (12)'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Açık: Kırık kaldırım taşı'));
    await tester.pump();
    expect(find.text('9 destekçi'), findsOneWidget);
    await tester.tap(find.byTooltip('Kartı kapat'));
    await tester.pump();
    expect(find.text('9 destekçi'), findsNothing);
  });

  testWidgets('Harita bildirim ve çözüm detayları seçilen kaydı açar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: CitizenMapScreen()));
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
    await tester.tap(find.bySemanticsLabel('Çözüldü: Sokak lambası onarıldı'));
    await tester.pump();
    await tester.tap(find.text('Çözümü Gör'));
    await tester.pumpAndSettle();
    expect(find.text('Çözüm Detayı'), findsOneWidget);
    expect(find.text('Öncesi'), findsOneWidget);
    expect(find.text('Sonrası'), findsOneWidget);
  });

  testWidgets('Altyapı bildirimi demo akışında benzer kayıt ve özet açılır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(clearInfrastructureRequests);
    await tester.pumpWidget(
      const MaterialApp(home: InfrastructureReportScreen()),
    );
    await tester.tap(find.text('Örnek Fotoğraf Ekle'));
    await tester.pumpAndSettle();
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
    expect(infrastructureRequests.value.length, 1);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Yol & Kaldırım bildirimi'), findsOneWidget);
    await tester.tap(find.text('Yol & Kaldırım bildirimi'));
    await tester.pumpAndSettle();
    expect(find.text('Alındı'), findsOneWidget);
    expect(find.text('Atatürk Cad. No: 28'), findsOneWidget);
    expect(find.text('Bildirim Alındı'), findsOneWidget);
    expect(find.text('Destekle'), findsNothing);
  });

  testWidgets('Devam eden sorun önceki bildirim bilgileriyle açılır', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MapReportDetailScreen(
          title: 'Su arızası giderildi',
          address: 'Güneş Sokak',
          category: 'Su & Kanal',
          status: 'Çözüldü',
          isResolved: true,
          count: 7,
          selected: false,
          onToggle: () {},
          onDirections: () {},
        ),
      ),
    );
    await tester.tap(find.text('Sorun devam ediyorsa bildir'));
    await tester.pumpAndSettle();
    expect(find.text('Önceki çözülmüş bildirim'), findsOneWidget);
    expect(find.text('Su arızası giderildi'), findsOneWidget);
    expect(find.text('Güneş Sokak'), findsNWidgets(2));
    expect(find.text('Sorun devam ediyor.'), findsOneWidget);
    expect(find.text('Adım 1 / 2'), findsOneWidget);
    await tester.tap(find.text('Örnek Fotoğraf Ekle'));
    await tester.pumpAndSettle();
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

  testWidgets('Ana sayfadan bildirim oluşturup İşlemlerim içinde görür', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(clearInfrastructureRequests);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Örnek Fotoğraf Ekle'));
    await tester.pumpAndSettle();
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
  });

  testWidgets('Cenaze talebi özetlenir ve oturumda takip edilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(clearFuneralRequests);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.tap(find.byTooltip('Menüyü aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze, Defin & Vefat Hizmeti'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Vefat edenin adı soyadı *'),
      'Örnek Kişi',
    );
    await tester.tap(find.text('Yakınlık derecesi *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çocuğu').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bulunduğu yer *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hastane').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Adres veya kurum bilgisi *'),
      'Örnek Hastanesi',
    );
    await tester.ensureVisible(find.text('Cenaze nakil aracı'));
    await tester.tap(find.text('Cenaze nakil aracı'));
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Başvuran adı soyadı *'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Başvuran adı soyadı *'),
      'Örnek Başvuran',
    );
    await tester.ensureVisible(
      find.widgetWithText(TextFormField, 'Telefon numarası *'),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Telefon numarası *'),
      '05551234567',
    );
    await tester.tap(find.text('Talep Oluştur'));
    await tester.pumpAndSettle();
    expect(find.text('Talep özeti'), findsOneWidget);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(funeralRequests.value.length, 1);
    await tester.tap(find.text('İşlemlerim').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze Talepleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze ve defin talebi'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek Kişi'), findsOneWidget);
    expect(find.text('Cenaze nakil aracı'), findsOneWidget);
    expect(
      find.text('Demo talep: Belediye sistemine iletilmedi.'),
      findsOneWidget,
    );
  });

  testWidgets('Cenaze ekranı ilan sekmesini ve zorunlu alanları gösterir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: FuneralServicesScreen(onSubmit: (_) {})),
    );
    await tester.tap(find.text('Talep Oluştur'));
    await tester.pumpAndSettle();
    expect(find.text('En az bir hizmet seçin.'), findsWidgets);
    await tester.tap(find.text('Vefat İlanları'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek ilanlar gösterilmektedir.'), findsOneWidget);
    expect(find.text('Örnek ilan 1'), findsOneWidget);
  });
}
