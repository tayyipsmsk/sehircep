// Doğrulanan kriterler: AC-9.2, AC-9.3, AC-9.4, AC-9.5, AC-10.1, AC-10.3,
//   AC-10.4, AC-10.5, AC-10.8

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/services/photo_service.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(
    () => SessionStore.instance.signInCitizen(
      email: 'mehmet@ornek.com',
      name: 'Mehmet Kaya',
    ),
  );
  tearDown(SessionStore.instance.signOut);

  Report ownReport({
    OperationStatus status = OperationStatus.received,
    String title = 'Yol & Kaldırım bildirimi',
  }) => Report(
    id: 'kendi',
    ownerId: 'citizen-mehmet@ornek.com',
    categoryId: 'yol-kaldirim',
    category: 'Yol & Kaldırım',
    title: title,
    address: 'Deneme sokak 5',
    location: const LatLng(39.93, 32.86),
    departmentId: 'fen-isleri',
    createdAt: DateTime(2026, 12, 20),
    status: status,
  );

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'AC-9.5 Gönderilen bildirimden İşlemlerim açılır ve Açık sayılır',
    (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const MaterialApp(home: InfrastructureReportScreen()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotoğraf Çek'));
      await tester.pumpAndSettle();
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
    },
  );

  testWidgets('AC-10.4 Boş durum filtresi açıklayıcı bir mesaj gösterir', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Henüz bildiriminiz yok'), findsOneWidget);
    FakeBackend.reports.seed(
      ownReport(status: OperationStatus.completed, title: 'Çözülen bildirim'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Çözülen bildirim'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Açık'));
    await tester.pumpAndSettle();
    expect(find.text('Bu durumda bildiriminiz yok'), findsOneWidget);
  });

  testWidgets('AC-10.1 Bildirimin durumu personel ilerlettikçe değişir', (
    tester,
  ) async {
    useTallPhone(tester);
    FakeBackend.reports.seed(ownReport());
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Alındı'), findsOneWidget);
    await FakeBackend.reports.apply(
      const ReportTransition(
        reportId: 'kendi',
        from: {OperationStatus.received},
        to: OperationStatus.assigned,
        type: TicketActivityType.assigned,
        actorId: 'u-unit-fen',
        departmentId: 'fen-isleri',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saha ekibine atandı'), findsOneWidget);
  });

  group('Vatandaşın kendi bildirimini iptali', () {
    const assignment = ReportTransition(
      reportId: 'kendi',
      from: {OperationStatus.received},
      to: OperationStatus.assigned,
      type: TicketActivityType.assigned,
      actorId: 'u-unit-fen',
      departmentId: 'fen-isleri',
    );

    Future<void> openDetail(WidgetTester tester, String title) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
    }

    testWidgets('AC-10.3 ekip atanmadan önce onayla yapılır, kayıt silinmez', (
      tester,
    ) async {
      FakeBackend.reports.seed(ownReport());
      await openDetail(tester, 'Yol & Kaldırım bildirimi');

      await tester.tap(find.text('Bildirimi İptal Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(FakeBackend.reports.byId('kendi').canCancel, isTrue);

      await tester.tap(find.text('Bildirimi İptal Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İptal Et'));
      await tester.pumpAndSettle();
      expect(find.text('Bildiriminiz iptal edildi.'), findsOneWidget);
      expect(find.text('Bildirimi siz iptal ettiniz'), findsOneWidget);
      expect(find.text('Bildirimi İptal Et'), findsNothing);
      expect(find.text('Çözüldü'), findsNothing);
      final log = FakeBackend.reports.activities.last;
      expect(log.type, TicketActivityType.cancelled);
      expect(log.actorId, 'citizen-mehmet@ornek.com');

      // İşlemlerim'de iptal edilmiş olarak kalır, haritadan kalkar.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Açık'));
      await tester.pumpAndSettle();
      expect(find.text('Yol & Kaldırım bildirimi'), findsNothing);
      await tester.ensureVisible(
        find.widgetWithText(ChoiceChip, 'İptal Edildi'),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'İptal Edildi'));
      await tester.pumpAndSettle();
      expect(find.text('Yol & Kaldırım bildirimi'), findsOneWidget);
      final onMap = await FakeBackend.reports.watchAll().first;
      expect(onMap.map((report) => report.id), isNot(contains('kendi')));
      final similar = await FakeBackend.reports.fetchUnresolved('yol-kaldirim');
      expect(similar.map((report) => report.id), isNot(contains('kendi')));
    });

    testWidgets('AC-10.3 ekip atandıktan sonra yapılamaz', (tester) async {
      FakeBackend.reports.seed(ownReport());
      await openDetail(tester, 'Yol & Kaldırım bildirimi');
      expect(find.text('Bildirimi İptal Et'), findsOneWidget);
      await FakeBackend.reports.apply(assignment);
      await tester.pumpAndSettle();
      expect(find.text('Bildirimi İptal Et'), findsNothing);
    });

    testWidgets(
      'AC-10.3 onay sırasında ekip atanırsa uygulanmaz, nedeni yazılır',
      (tester) async {
        FakeBackend.reports.seed(ownReport());
        await openDetail(tester, 'Yol & Kaldırım bildirimi');
        await tester.tap(find.text('Bildirimi İptal Et'));
        await tester.pumpAndSettle();
        await FakeBackend.reports.apply(assignment);
        await tester.pumpAndSettle();
        await tester.tap(find.text('İptal Et'));
        await tester.pumpAndSettle();
        expect(
          find.text('Bildiriminize ekip atandığı için iptal edilemedi.'),
          findsOneWidget,
        );
        expect(
          FakeBackend.reports.byId('kendi').status,
          OperationStatus.assigned,
        );
      },
    );

    testWidgets('AC-10.3 bağlantı yoksa bildirim açık kalır', (tester) async {
      FakeBackend.reports.seed(ownReport());
      await openDetail(tester, 'Yol & Kaldırım bildirimi');
      FakeBackend.reports.failNext = const AppFailure('İnternet yok.');
      await tester.tap(find.text('Bildirimi İptal Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İptal Et'));
      await tester.pumpAndSettle();
      expect(find.text('İnternet yok.'), findsOneWidget);
      expect(find.text('Bildirimi İptal Et'), findsOneWidget);
    });

    testWidgets(
      'AC-10.3 başkasının bildiriminde bulunmaz, iptal edilen desteklenemez',
      (tester) async {
        useTallPhone(tester);
        await tester.pumpWidget(
          const MaterialApp(
            home: MapReportDetailScreen(reportId: 'demo-infrastructure-2'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Destekle (9)'), findsOneWidget);
        expect(
          find.text('Bildirimi İptal Et', skipOffstage: false),
          findsNothing,
        );
        await FakeBackend.reports.apply(
          const ReportTransition.cancel(
            reportId: 'demo-infrastructure-2',
            actorId: 'baska-vatandas',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Destekle (9)'), findsNothing);
        expect(find.text('İptal Edildi'), findsWidgets);
      },
    );
  });

  testWidgets(
    'AC-10.5 Bildirimler okunamazsa hata ve tekrar deneme gösterilir',
    (tester) async {
      FakeBackend.reports.streamFailure = const AppFailure('İnternet yok.');
      await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Bilgiler yüklenemedi'), findsOneWidget);
      expect(find.text('İnternet yok.'), findsOneWidget);
      FakeBackend.reports.streamFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Henüz bildiriminiz yok'), findsOneWidget);
    },
  );

  testWidgets('AC-9.2 Konum izni yoksa yer haritadan seçilir', (tester) async {
    useTallPhone(tester);
    FakeBackend.location.failure = const LocationFailure(
      'Konum izni kapalı.',
      needsSettings: true,
    );
    await tester.pumpWidget(
      const MaterialApp(home: InfrastructureReportScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Konum seçilmedi'), findsOneWidget);
    expect(find.text('Konum izni kapalı.'), findsOneWidget);
    await tester.tap(find.text('Ayarları Aç'));
    await tester.pump();
    expect(FakeBackend.location.settingsOpened, 1);

    await tester.tap(find.text('Fotoğraf Çek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam Et'));
    await tester.pump();
    expect(find.text('Sorunun yerini haritadan seçin.'), findsOneWidget);

    await tester.tap(find.text('Haritadan Seç'));
    await tester.pumpAndSettle();
    expect(find.text('Atatürk Caddesi No: 28, Çankaya'), findsOneWidget);
    await tester.tap(find.text('Bu Konumu Kullan'));
    await tester.pumpAndSettle();
    expect(find.text('Sorunun yeri'), findsOneWidget);
    expect(find.text('Atatürk Caddesi No: 28, Çankaya'), findsOneWidget);
  });

  testWidgets('AC-9.3 Fotoğraf alınamazsa nedeni yazılır, form açık kalır', (
    tester,
  ) async {
    useTallPhone(tester);
    FakeBackend.photoPicker.failure = const AppFailure('Kamera izni kapalı.');
    await tester.pumpWidget(
      const MaterialApp(home: InfrastructureReportScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğraf Çek'));
    await tester.pumpAndSettle();
    expect(find.text('Kamera izni kapalı.'), findsOneWidget);
    FakeBackend.photoPicker.failure = null;
    await tester.tap(find.text('Galeriden Seç'));
    await tester.pumpAndSettle();
    expect(find.text('Fotoğraf eklendi'), findsOneWidget);
    expect(FakeBackend.photoPicker.picked, [
      PhotoSource.camera,
      PhotoSource.gallery,
    ]);
  });

  testWidgets(
    'AC-9.3 Gönderilemeyen bildirim formda kalır ve yeniden gönderilir',
    (tester) async {
      useTallPhone(tester);
      await tester.pumpWidget(
        const MaterialApp(home: InfrastructureReportScreen()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotoğraf Çek'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aydınlatma'));
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      final before = FakeBackend.reports.reports.length;
      FakeBackend.reports.failNext = const AppFailure('İnternet yok.');
      await tester.tap(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      expect(find.text('İnternet yok.'), findsOneWidget);
      expect(FakeBackend.reports.reports, hasLength(before));
      await tester.tap(find.text('Bildirimi Gönder'));
      await tester.pumpAndSettle();
      expect(find.text('Bildiriminiz alındı'), findsOneWidget);
      expect(FakeBackend.reports.reports, hasLength(before + 1));
    },
  );

  testWidgets('AC-9.4 Yakındaki bildirim desteklenince yeni kayıt açılmaz', (
    tester,
  ) async {
    useTallPhone(tester);
    final near = FakeBackend.reports.byId('demo-infrastructure-2');
    FakeBackend.location.point = near.location;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const InfrastructureReportScreen(),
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
    await tester.tap(find.text('Fotoğraf Çek'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yol & Kaldırım'));
    await tester.tap(find.text('Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('9 kişi destekliyor'), findsOneWidget);
    final before = FakeBackend.reports.reports.length;
    await tester.tap(find.text('Mevcut Bildirimi Destekle'));
    await tester.pumpAndSettle();
    expect(find.text('Mevcut bildirimi desteklediniz.'), findsOneWidget);
    expect(FakeBackend.reports.reports, hasLength(before));
    expect(FakeBackend.reports.byId(near.id).supportCount, 10);
  });

  testWidgets('AC-10.8 İşlemlerim profil düğmesi giriş yapan kişiyi açar', (
    tester,
  ) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: MyRequestsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    final profile = tester.widget<ProfileScreen>(find.byType(ProfileScreen));
    expect(profile.name, 'Mehmet Kaya');
  });
}
