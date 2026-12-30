// Doğrulanan kriterler: AC-6.10

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/funeral/death_notice_form.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';

import 'support/fake_backend.dart';

/// Sistem Yöneticisi Vatandaşın bir yetkisini kapattığında ekranlar işlemi
/// başlatmadan bunu söyler; form doldurulup en sonda reddedilmez.
void main() {
  const closed = 'Bu işlem şu anda kapalı';

  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'mehmet@ornek.com',
      name: 'Mehmet Kaya',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  void close(Permission permission) =>
      AccessControl.instance.setPermission(UserRole.citizen, permission, false);

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  /// [target] işlemin kapalı olduğunu söyler; pencere "Tamam" ile kapanır.
  Future<void> expectClosed(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.text(closed), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text(closed), findsNothing);
  }

  group('Bildirim yapma kapalıyken', () {
    for (final (name, screen) in [
      ('ana sayfa', const CitizenHomeScreen()),
      ('İşlemlerim', const MyRequestsScreen()),
      (
        'profil',
        const ProfileScreen(
          name: 'Mehmet Kaya',
          roleLabel: 'Vatandaş hesabı',
          initials: 'MK',
        ),
      ),
    ]) {
      testWidgets('AC-6.10 $name arıza formunu açmaz', (tester) async {
        close(Permission.createRequests);
        await show(tester, screen);
        await expectClosed(tester, find.byIcon(Icons.add_rounded));
        expect(find.byType(InfrastructureReportScreen), findsNothing);
      });
    }

    testWidgets('AC-6.10 vefat bildirimi formu açılmaz', (tester) async {
      close(Permission.createRequests);
      await show(tester, const FuneralServicesScreen());
      await expectClosed(tester, find.text('Vefat Bildir'));
      expect(find.byType(DeathNoticeFormScreen), findsNothing);
    });

    testWidgets('AC-6.10 kendi bildirimi iptal edilmez, duyurusu değişmez', (
      tester,
    ) async {
      final id = await FakeBackend.reports.create(
        ReportDraft(
          categoryId: 'aydinlatma',
          address: 'Örnek adres',
          location: FakeLocationService.phone,
          photo: testPhoto,
        ),
        ownerId: SessionStore.instance.user!.id,
      );
      close(Permission.createRequests);
      await show(tester, MapReportDetailScreen(reportId: id));
      await expectClosed(tester, find.text('Bildirimi İptal Et'));
      expect(FakeBackend.reports.byId(id).canCancel, isTrue);

      final notice = FakeBackend.notices.seed(
        'Deneme Kişi',
        ownerId: SessionStore.instance.user!.id,
      );
      await show(
        tester,
        DeathNoticeDetailScreen(key: UniqueKey(), noticeId: notice.id),
      );
      await expectClosed(tester, find.text('Programı Ekle'));
      await expectClosed(tester, find.text('Duyuruyu Kaldır'));
      expect(FakeBackend.notices.notices, hasLength(1));
    });

    testWidgets('AC-6.10 destekleme açık kalır', (tester) async {
      close(Permission.createRequests);
      await show(
        tester,
        const MapReportDetailScreen(reportId: 'demo-infrastructure-2'),
      );
      await tester.tap(find.text('Destekle (9)'));
      await tester.pumpAndSettle();
      expect(find.text(closed), findsNothing);
      expect(find.text('Desteklendi (10)'), findsOneWidget);
    });
  });

  group('Destekleme kapalıyken', () {
    testWidgets('AC-6.10 bildirim desteklenmez, sayı değişmez', (tester) async {
      close(Permission.supportReports);
      await show(
        tester,
        const MapReportDetailScreen(reportId: 'demo-infrastructure-2'),
      );
      await expectClosed(tester, find.text('Destekle (9)'));
      expect(FakeBackend.reports.byId('demo-infrastructure-2').supportCount, 9);
    });

    testWidgets('AC-6.10 benzer bildirim uyarısı desteklemeyi önermez', (
      tester,
    ) async {
      close(Permission.supportReports);
      FakeBackend.location.point = FakeBackend.reports
          .byId('demo-infrastructure-2')
          .location;
      await show(tester, const InfrastructureReportScreen());
      await tester.tap(find.text('Fotoğraf Çek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yol & Kaldırım'));
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      expect(find.text('Yakınınızda benzer bildirim var'), findsOneWidget);
      expect(find.text('Mevcut Bildirimi Destekle'), findsNothing);
      await tester.tap(find.text('Yine de Yeni Bildirim Oluştur'));
      await tester.pumpAndSettle();
      expect(find.text('Bildirimi Onaylayın'), findsOneWidget);
    });
  });
}
