import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';
import 'package:sehircep/widgets/city_map.dart';

import 'support/fake_backend.dart';

/// Tüm personel panellerinin ortak kullandığı talep listesi ve talep detayı.
/// Atama ve onay yetkisi olan Sistem Yöneticisiyle denenir.
void main() {
  setUp(() {
    OperationsStore.instance.reset();
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  AppUser admin() => OrganizationStore.instance.userByEmail('admin@demo.com')!;

  Future<void> show(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  Future<void> showDetail(WidgetTester tester, String id) =>
      show(tester, ManagerTicketDetail(id: id, user: admin()));

  Future<void> showRecords(
    WidgetTester tester, {
    OperationStatus? status,
    bool onlyOpen = false,
  }) => show(
    tester,
    ManagerRecordsPage(
      title: 'Kayıtlar',
      status: status,
      onlyOpen: onlyOpen,
      user: admin(),
    ),
  );

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  String newestId() => OperationsStore.instance.activities.first.ticketId;

  testWidgets('Yönetici kategoriden önerilen birimi değiştirebilir', (
    tester,
  ) async {
    await showDetail(tester, 'demo-infrastructure-2');
    await tester.tap(find.text('Ekip Görevlendir'));
    await tester.pumpAndSettle();
    expect(find.text('Fen İşleri'), findsOneWidget);
    await tester.tap(find.text('Fen İşleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veteriner İşleri').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekip Ata'));
    await tester.pumpAndSettle();
    final ticket = OperationsStore.instance.ticketById(
      'demo-infrastructure-2',
    )!;
    expect(ticket.assignedTeam, 'Veteriner İşleri');
    expect(ticket.status, OperationStatus.assigned);
  });

  testWidgets('Atama sonrası bilgi verilir ve düğme ekibi değiştirmeye döner', (
    tester,
  ) async {
    await showDetail(tester, 'demo-infrastructure-2');
    expect(find.text('Ekibi Değiştir'), findsNothing);
    await tester.tap(find.text('Ekip Görevlendir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekip Ata'));
    await tester.pumpAndSettle();
    expect(find.text('Talep Fen İşleri birimine atandı.'), findsOneWidget);
    expect(find.text('Ekibi Değiştir'), findsOneWidget);
    expect(find.text('Ekip Görevlendir'), findsNothing);
  });

  testWidgets('Yönetici saha notunu görür ve tamamlanmayı onaylar', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    expect(await store.start('demo-infrastructure-1'), isNull);
    expect(
      await store.submitForApproval('demo-infrastructure-1', 'Örnek ekip notu'),
      isNull,
    );
    await showDetail(tester, 'demo-infrastructure-1');
    await scrollTo(tester, find.text('Örnek ekip notu'));
    expect(find.text('Örnek ekip notu'), findsOneWidget);
    await tester.tap(find.text('Tamamlanmayı Onayla'));
    await tester.pumpAndSettle();
    expect(
      store.ticketById('demo-infrastructure-1')!.status,
      OperationStatus.completed,
    );
  });

  testWidgets(
    'Kayıt aramasında Türkçe harf farkı gözetilmez ve ekip adı da aranır',
    (tester) async {
      await showRecords(tester);
      await tester.enterText(find.byType(TextField), 'YAGMUR');
      await tester.pumpAndSettle();
      expect(find.text('1 talep'), findsOneWidget);
      expect(find.text('Yağmur ızgarası temizliği'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'elektrik');
      await tester.pumpAndSettle();
      expect(find.text('Sokak lambası çalışmıyor'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'bulunmayan kayit');
      await tester.pumpAndSettle();
      expect(find.text('Talep bulunamadı'), findsOneWidget);
      await tester.tap(find.byTooltip('Aramayı temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Talep bulunamadı'), findsNothing);
      expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    },
  );

  testWidgets('Kayıt sayfasında yalnızca arama ve tür seçimi bulunur', (
    tester,
  ) async {
    await showRecords(tester, status: OperationStatus.received);
    expect(find.text('Duruma göre filtrele'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(3));
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
  });

  testWidgets('Durum listesi işlemler ilerledikçe güncellenir', (tester) async {
    final store = OperationsStore.instance;
    await showRecords(tester, status: OperationStatus.inProgress);
    expect(find.text('3 talep'), findsOneWidget);
    expect(await store.start('demo-infrastructure-1'), isNull);
    expect(await store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isNull);
    expect(await store.start('demo-funeral-1'), isNull);
    await tester.pumpAndSettle();
    expect(find.text('5 talep'), findsOneWidget);
    expect(find.text('Kırık kaldırım taşı'), findsNothing);
    final funeral = find.widgetWithText(ChoiceChip, 'Cenaze');
    await tester.tap(funeral);
    await tester.pumpAndSettle();
    expect(find.text('1 talep'), findsOneWidget);
    expect(find.text('Cenaze ve defin hizmeti'), findsOneWidget);
    expect(
      await store.submitForApproval('demo-funeral-1', 'Çalışma tamamlandı'),
      isNull,
    );
    await tester.pumpAndSettle();
    expect(find.text('0 talep'), findsOneWidget);
  });

  testWidgets(
    'Cenaze talebinde seçilen hizmetler ve iletişim alanları yer alır',
    (tester) async {
      await showDetail(tester, 'demo-funeral-1');
      expect(find.text('Örnek kişi'), findsOneWidget);
      expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
      await scrollTo(tester, find.text('Örnek başvuran'));
      expect(find.text('Örnek başvuran'), findsOneWidget);
    },
  );

  testWidgets('Vatandaş arıza ayrıntısındaki kaydedilen alanlar görünür', (
    tester,
  ) async {
    await FakeBackend.reports.create(
      ReportDraft(
        categoryId: 'yol-kaldirim',
        address: 'Deneme adresi 17',
        location: FakeLocationService.phone,
        photo: testPhoto,
        note: 'Deneme arıza açıklaması',
        previousReportTitle: 'Deneme önceki bildirim',
      ),
      ownerId: 'u-citizen',
    );
    await showDetail(tester, newestId());
    expect(find.text('Yol & Kaldırım bildirimi'), findsOneWidget);
    expect(find.text('Deneme adresi 17'), findsOneWidget);
    for (final value in [
      'Deneme arıza açıklaması',
      'Deneme önceki bildirim',
      'Bildirim fotoğrafı',
      'Yol Tarifi',
    ]) {
      await scrollTo(tester, find.text(value));
      expect(find.text(value), findsOneWidget, reason: '$value eksik');
    }
    expect(find.byType(MapPreview), findsOneWidget);
    await tester.tap(find.text('Yol Tarifi'));
    await tester.pumpAndSettle();
    expect(FakeBackend.directions.opened, [FakeLocationService.phone]);
  });

  testWidgets('Vatandaş cenaze talebinin form alanları ayrıntıda görünür', (
    tester,
  ) async {
    addTearDown(clearFuneralRequests);
    addFuneralRequest(
      FuneralRequest(
        id: 'CEN-TEST',
        ownerId: 'citizen-vatandas@demo.com',
        deceasedName: 'Deneme kişi',
        relationship: 'Kardeşi',
        locationType: 'Hastane',
        locationAddress: 'Deneme hastane adresi',
        services: const ['Cenaze nakil aracı', 'Taziye çadırı & sandalyesi'],
        applicantName: 'Deneme başvuran',
        phone: '00000000000',
        notes: 'Deneme oda ve zaman notu',
        tentAddress: 'Deneme çadır adresi',
        tentDetails: 'Deneme 30 sandalye',
        createdAt: DateTime.now(),
      ),
    );
    await showDetail(tester, newestId());
    for (final value in [
      'CEN-TEST',
      'Deneme hastane adresi',
      'Deneme oda ve zaman notu',
      'Deneme kişi',
      'Kardeşi',
      'Hastane',
      'Deneme çadır adresi',
      'Deneme 30 sandalye',
      'Deneme başvuran',
      '00000000000',
    ]) {
      await scrollTo(tester, find.text(value));
      expect(find.text(value), findsOneWidget, reason: '$value eksik');
    }
    expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
    expect(find.textContaining('Taziye çadırı & sandalyesi'), findsOneWidget);
  });
}
