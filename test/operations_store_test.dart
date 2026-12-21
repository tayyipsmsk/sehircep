import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/infrastructure_requests_store.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';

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

  test('Vatandaş talepleri havuza okunur ve görev döngüsü oturumda ilerler', () {
    addInfrastructureRequest(InfrastructureRequest(
      ownerId: 'citizen-vatandas@demo.com', category: 'Aydınlatma', address: 'Örnek adres', note: 'Lamba yanmıyor',
      createdAt: DateTime(2026, 11, 22),
    ));
    addFuneralRequest(FuneralRequest(
      id: 'test-1', ownerId: 'citizen-vatandas@demo.com', deceasedName: 'Örnek kişi', relationship: 'Yakını',
      locationType: 'Ev Adresi', locationAddress: 'Örnek sokak',
      services: const ['Cenaze nakil aracı'], applicantName: 'Örnek başvuran',
      phone: '00000000000', notes: 'Örnek not', tentAddress: '', tentDetails: '',
      createdAt: DateTime(2026, 11, 22),
    ));
    final store = OperationsStore.instance;
    final fault = store.tickets.firstWhere((t) => !t.isSample && t.kind == OperationKind.infrastructure);
    final funeral = store.tickets.firstWhere((t) => !t.isSample && t.kind == OperationKind.funeral);
    expect(fault.address, 'Örnek adres');
    expect(funeral.services, contains('Cenaze nakil aracı'));
    expect(store.start(fault.id), isFalse);
    expect(store.assign(fault.id, 'Elektrik ve Aydınlatma'), isTrue);
    expect(store.start(fault.id), isTrue);
    expect(store.submitForApproval(fault.id, ''), isFalse);
    expect(store.submitForApproval(fault.id, 'Onarım yapıldı'), isTrue);
    expect(store.approve(fault.id), isTrue);
    expect(store.tickets.firstWhere((t) => t.id == fault.id).status, OperationStatus.completed);
    expect(infrastructureRequests.value.single.note, 'Lamba yanmıyor');
    expect(funeralRequests.value.single.id, 'test-1');
  });

  test('Yönetici incelemeden görevi açıklamayla sahaya döndürebilir', () {
    final store = OperationsStore.instance;
    const id = 'demo-infrastructure-1';
    expect(store.start(id), isTrue);
    expect(store.submitForApproval(id, 'Kontrol edildi'), isTrue);
    expect(store.returnForWork(id, ''), isFalse);
    expect(store.returnForWork(id, 'İşlemi yeniden kontrol edin'), isTrue);
    final ticket = store.tickets.firstWhere((t) => t.id == id);
    expect(ticket.status, OperationStatus.assigned);
    expect(ticket.managerNote, 'İşlemi yeniden kontrol edin');
  });
}
