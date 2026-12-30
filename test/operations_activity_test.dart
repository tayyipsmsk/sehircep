// Doğrulanan kriterler: AC-11.2

import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

import 'support/fake_backend.dart';

void main() {
  test('AC-11.2 Yeni işlem geçmişi son hareketleri en yeni önce tutar', () async {
    final store = OperationsStore.instance;
    final before = store.activities.length;
    expect(await store.assign('demo-infrastructure-2', 'Fen İşleri'), isNull);
    expect(await store.start('demo-infrastructure-2'), isNull);
    expect(await store.submitForApproval('demo-infrastructure-2', 'Örnek işlem notu'), isNull);
    expect(await store.approve('demo-infrastructure-2'), isNull);
    expect(await store.start('demo-infrastructure-1'), isNull);
    final activities = store.activities;
    expect(activities.length, before + 5);
    expect(activities.first.ticketId, 'demo-infrastructure-1');
    expect(activities.first.label, 'Saha çalışması başlatıldı');
    expect(activities[1].ticketId, 'demo-infrastructure-2');
    expect(activities.first.time.isBefore(activities[1].time), isFalse);
  });

  test('AC-11.2 Son İşlemler her talebi bir kez, son işlemiyle gösterir', () async {
    final store = OperationsStore.instance;
    const id = 'demo-infrastructure-2';
    expect(await store.assign(id, 'Fen İşleri'), isNull);
    expect(await store.start(id), isNull);
    expect(store.activities.where((a) => a.ticketId == id), hasLength(3));

    final recent = store.recentActivities(store.tickets, limit: 100);
    expect(recent.map((a) => a.ticketId).toSet(), hasLength(recent.length));
    expect(recent.first.ticketId, id);
    expect(recent.first.label, 'Saha çalışması başlatıldı');
    expect(store.recentActivities(store.tickets, limit: 2), hasLength(2));
    expect(store.recentActivities(const []), isEmpty);
  });

  test('AC-11.2 Aynı birime yeniden atama kayıt oluşturmaz', () async {
    final store = OperationsStore.instance;
    const id = 'demo-infrastructure-2';
    expect(await store.assign(id, 'Fen İşleri'), isNull);
    final before = store.activities.length;
    expect(
      await store.assign(id, 'Fen İşleri'),
      'Talep zaten Fen İşleri biriminde.',
    );
    expect(store.activities.length, before);
    expect(await store.assign(id, 'Veteriner İşleri'), isNull);
    expect(store.activities.length, before + 1);
  });

  test('AC-11.2 Vatandaşın formda girdiği alanlar personele ulaşır', () async {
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
  });
}
