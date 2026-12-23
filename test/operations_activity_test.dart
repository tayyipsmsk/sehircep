import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    clearFuneralRequests();
    OperationsStore.instance.reset();
  });
  tearDown(() {
    clearFuneralRequests();
    OperationsStore.instance.reset();
  });

  test('Yeni işlem geçmişi son hareketleri en yeni önce tutar', () async {
    final store = OperationsStore.instance;
    final before = store.activities.length;
    expect(await store.assign('demo-infrastructure-2', 'Fen İşleri'), isNull);
    expect(await store.start('demo-infrastructure-2'), isNull);
    expect(await store.submitForApproval('demo-infrastructure-2', 'Örnek işlem notu'), isNull);
    expect(await store.approve('demo-infrastructure-2'), isNull);
    expect(await store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isNull);
    final activities = store.activities;
    expect(activities.length, before + 5);
    expect(activities.first.ticketId, 'demo-funeral-1');
    expect(activities[1].ticketId, 'demo-infrastructure-2');
    expect(activities.first.isSample, isTrue);
    expect(activities[1].isSample, isFalse);
    expect(activities.first.time.isBefore(activities[1].time), isFalse);
  });

  test('Vatandaş talep alanları ve gerçek kaynak işareti korunur', () async {
    final store = OperationsStore.instance;
    final before = store.activities.length;
    final id = await FakeBackend.reports.create(ReportDraft(
      categoryId: 'yol-kaldirim', address: 'Örnek 1', note: 'Örnek arıza açıklaması',
      location: FakeLocationService.phone, photo: testPhoto,
      previousReportTitle: 'Önceki örnek bildirim',
    ), ownerId: 'u-citizen');
    final infra = store.ticketById(id)!;
    expect(infra.category, 'Yol & Kaldırım');
    expect(infra.address, 'Örnek 1');
    expect(infra.location, FakeLocationService.phone);
    expect(infra.hasPhoto, isTrue);
    expect(infra.description, 'Örnek arıza açıklaması');
    expect(infra.previousReportTitle, 'Önceki örnek bildirim');
    expect(store.activities.length, before + 1);
    expect(store.activities.first.ticketId, infra.id);
    expect(store.activities.first.isSample, isFalse);

    addFuneralRequest(FuneralRequest(
      id: 'test-funeral', ownerId: 'citizen-vatandas@demo.com', deceasedName: 'Örnek kişi', relationship: 'Kardeşi',
      locationType: 'Ev Adresi', locationAddress: 'Örnek 2',
      services: const ['Cenaze nakil aracı', 'Taziye çadırı & sandalyesi'],
      applicantName: 'Örnek başvuran', phone: '00000000000', notes: 'Örnek zaman notu',
      tentAddress: 'Örnek çadır adresi', tentDetails: 'Örnek alan',
      createdAt: DateTime.now().add(const Duration(seconds: 1)),
    ));
    final funeral = store.tickets.firstWhere((t) => !t.isSample && t.kind == OperationKind.funeral);
    expect(funeral.deceasedName, 'Örnek kişi');
    expect(funeral.relationship, 'Kardeşi');
    expect(funeral.locationType, 'Ev Adresi');
    expect(funeral.address, 'Örnek 2');
    expect(funeral.services, hasLength(2));
    expect(funeral.contactName, 'Örnek başvuran');
    expect(funeral.contactPhone, '00000000000');
    expect(funeral.description, 'Örnek zaman notu');
    expect(funeral.tentAddress, 'Örnek çadır adresi');
    expect(funeral.tentDetails, 'Örnek alan');
    expect(store.activities.first.ticketId, funeral.id);
    expect(store.activities.first.isSample, isFalse);
  });
}
