import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/funeral_request.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    clearFuneralRequests();
    OperationsStore.instance.reset();
  });
  tearDown(clearFuneralRequests);

  final store = OperationsStore.instance;
  AppUser account(String id) => demoAccounts.firstWhere((u) => u.id == id);

  Future<String> sendReport() => FakeBackend.reports.create(
    ReportDraft(
      categoryId: 'aydinlatma',
      address: 'Örnek adres',
      location: FakeLocationService.phone,
      photo: testPhoto,
      note: 'Lamba yanmıyor',
    ),
    ownerId: 'u-citizen',
  );

  test('Vatandaşın bildirimi atanır, yapılır ve onaylanır', () async {
    final id = await sendReport();
    expect(store.ticketById(id)!.address, 'Örnek adres');
    expect(store.ticketById(id)!.assignedTeam, isEmpty);
    expect(await store.start(id), isNotNull);
    expect(await store.assign(id, 'Elektrik ve Aydınlatma'), isNull);
    expect(store.ticketById(id)!.assignedTeam, 'Elektrik ve Aydınlatma');
    expect(await store.start(id), isNull);
    expect(await store.submitForApproval(id, ''), isNotNull);
    expect(
      await store.submitForApproval(
        id,
        'Onarım yapıldı',
        afterPhoto: testPhoto,
      ),
      isNull,
    );
    expect(store.ticketById(id)!.staffNote, 'Onarım yapıldı');
    expect(FakeBackend.reports.byId(id).resolutionNote, isEmpty);
    expect(await store.approve(id), isNull);

    final report = FakeBackend.reports.byId(id);
    expect(report.status, OperationStatus.completed);
    expect(report.resolutionNote, 'Onarım yapıldı');
    expect(report.hasAfterPhoto, isTrue);
    expect(report.completedAt, isNotNull);
  });

  test('Durum değiştikçe bildirimin sahibine bildirim gider', () async {
    final id = await sendReport();
    await store.assign(id, 'Elektrik ve Aydınlatma');
    await store.start(id);
    await store.submitForApproval(id, 'Yapıldı');
    await store.returnForWork(id, 'Direği de boyayın');
    await store.start(id);
    await store.submitForApproval(id, 'Boyandı');
    await store.approve(id);
    final sent = FakeBackend.reports.notifications.sent;
    expect(sent.map((entry) => entry.$1).toSet(), {'u-citizen'});
    // Onaya gönderme ve geri gönderme birimin iç işidir; bildirilmez.
    expect(sent.map((entry) => entry.$2.title), [
      'Saha ekibi atandı',
      'Çalışma başladı',
      'Çalışma başladı',
      'Bildiriminiz çözüldü',
    ]);
    expect(sent.every((entry) => entry.$2.reportId == id), isTrue);
  });

  test('Yönetici incelemeden görevi açıklamayla sahaya döndürebilir', () async {
    const id = 'demo-infrastructure-1';
    expect(await store.start(id), isNull);
    expect(await store.submitForApproval(id, 'Kontrol edildi'), isNull);
    expect(await store.returnForWork(id, ''), isNotNull);
    expect(
      await store.returnForWork(id, 'İşlemi yeniden kontrol edin'),
      isNull,
    );
    final ticket = store.ticketById(id)!;
    expect(ticket.status, OperationStatus.assigned);
    expect(ticket.managerNote, 'İşlemi yeniden kontrol edin');
  });

  test(
    'Kaydedilemeyen işlem durumu değiştirmez ve nedenini bildirir',
    () async {
      FakeBackend.reports.failNext = const AppFailure('Bağlantı yok.');
      expect(
        await store.assign('demo-infrastructure-2', 'Fen İşleri'),
        'Bağlantı yok.',
      );
      expect(
        store.ticketById('demo-infrastructure-2')!.status,
        OperationStatus.received,
      );
    },
  );

  test('Personel yalnızca yetkisinin olduğu bildirimleri izler', () async {
    Future<Set<String>> departmentsOf(String userId) async {
      store.connect(account(userId));
      expect(store.loading, isTrue);
      await pumpEventQueue();
      expect(store.loading, isFalse);
      return {
        for (final ticket in store.tickets)
          if (ticket.kind == OperationKind.infrastructure) ticket.department,
      };
    }

    expect(await departmentsOf('u-unit-fen'), {'Fen İşleri'});
    expect(await departmentsOf('u-field-elektrik'), {'Elektrik ve Aydınlatma'});
    expect((await departmentsOf('u-observer')).length, 4);
    store.connect(account('u-citizen'));
    await pumpEventQueue();
    expect(store.tickets.where((t) => !t.isSample), isEmpty);
    store.disconnect();
    expect(store.activities.every((a) => a.isSample), isTrue);
  });

  test('Okuma hatası bildirilir, tekrar denenince talepler gelir', () async {
    FakeBackend.reports.streamFailure = const AppFailure('İnternet yok.');
    store.connect(account('u-admin'));
    await pumpEventQueue();
    expect(store.error, 'İnternet yok.');
    FakeBackend.reports.streamFailure = null;
    store.retry();
    await pumpEventQueue();
    expect(store.error, isNull);
    expect(store.ticketById('demo-pavement'), isNotNull);
  });

  test('Cenaze talebi personel tarafında görünür ve süreci ilerler', () async {
    addFuneralRequest(
      FuneralRequest(
        id: 'test-1',
        ownerId: 'u-citizen',
        deceasedName: 'Örnek kişi',
        relationship: 'Yakını',
        locationType: 'Ev Adresi',
        locationAddress: 'Örnek sokak',
        services: const ['Cenaze nakil aracı'],
        applicantName: 'Örnek başvuran',
        phone: '00000000000',
        notes: 'Örnek not',
        tentAddress: '',
        tentDetails: '',
        createdAt: DateTime(2026, 11, 22),
      ),
    );
    final funeral = store.ticketById('funeral-test-1')!;
    expect(funeral.services, contains('Cenaze nakil aracı'));
    expect(await store.assign(funeral.id, 'Cenaze Hizmetleri'), isNull);
    expect(await store.start(funeral.id), isNull);
    expect(store.ticketById(funeral.id)!.status, OperationStatus.inProgress);
    expect(FakeBackend.reports.notifications.sent, isEmpty);
  });
}
