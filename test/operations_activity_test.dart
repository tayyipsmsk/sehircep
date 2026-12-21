import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/providers/infrastructure_requests_store.dart';
import 'package:sehircep/providers/operations_store.dart';

void main() {
  setUp(() {
    clearInfrastructureRequests();
    clearFuneralRequests();
    OperationsStore.instance.reset();
  });
  tearDown(() {
    clearInfrastructureRequests();
    clearFuneralRequests();
    OperationsStore.instance.reset();
  });

  test('Yeni işlem geçmişi son hareketleri en yeni önce tutar', () {
    final store = OperationsStore.instance;
    final before = store.activities.length;
    expect(store.assign('demo-infrastructure-2', 'Fen İşleri'), isTrue);
    expect(store.start('demo-infrastructure-2'), isTrue);
    expect(store.submitForApproval('demo-infrastructure-2', 'Örnek işlem notu'), isTrue);
    expect(store.approve('demo-infrastructure-2'), isTrue);
    expect(store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isTrue);
    final activities = store.activities;
    expect(activities.length, before + 5);
    expect(activities.first.ticketId, 'demo-funeral-1');
    expect(activities[1].ticketId, 'demo-infrastructure-2');
    expect(activities.take(5).every((item) => item.isSample), isTrue);
    expect(activities.first.time.isBefore(activities[1].time), isFalse);
  });

  test('Vatandaş talep alanları ve gerçek kaynak işareti korunur', () {
    final store = OperationsStore.instance;
    final before = store.activities.length;
    addInfrastructureRequest(InfrastructureRequest(
      ownerId: 'citizen-vatandas@demo.com', category: 'Yol & Kaldırım', address: 'Örnek 1', note: 'Örnek arıza açıklaması',
      previousReportTitle: 'Önceki örnek bildirim', createdAt: DateTime(2026, 11, 23),
    ));
    final infra = store.tickets.firstWhere((t) => !t.isSample && t.kind == OperationKind.infrastructure);
    expect(infra.category, 'Yol & Kaldırım');
    expect(infra.address, 'Örnek 1');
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
      createdAt: DateTime(2026, 11, 23, 0, 0, 1),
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
