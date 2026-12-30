// Doğrulanan kriterler: AC-6.8, AC-6.9, AC-18.2, AC-18.3, AC-18.5, AC-19.3

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';

void main() {
  final store = OperationsStore.instance;
  final org = OrganizationStore.instance;
  final access = AccessControl.instance;
  AppUser user(String email) => org.userByEmail(email)!;

  setUp(() {
    access.reset();
    org.reset();
  });

  group('Görünürlük', () {
    test('AC-6.8 Sistem Yöneticisi ve Gözlemci tüm talepleri görür', () {
      final all = store.tickets.length;
      expect(store.ticketsFor(user('admin@demo.com')).length, all);
      expect(store.ticketsFor(user('gozlemci@demo.com')).length, all);
    });

    test(
      'AC-6.8 Birim Yöneticisi yalnızca kendi biriminin taleplerini görür',
      () {
        final fen = store.ticketsFor(user('yonetici@demo.com'));
        final elektrik = store.ticketsFor(user('elektrik.yonetici@demo.com'));
        expect(fen.map((t) => t.id), contains('demo-infrastructure-2'));
        expect(fen.map((t) => t.id), isNot(contains('demo-infrastructure-1')));
        expect(elektrik.map((t) => t.id), contains('demo-infrastructure-1'));
      },
    );

    test(
      'AC-6.8 Saha Ekibi yalnızca kendi ekibine atanan görevleri görür',
      () async {
        final fen = store.ticketsFor(user('usta@demo.com'));
        expect(fen.every((t) => t.assignedTeam == 'Fen İşleri'), isTrue);
        expect(fen.map((t) => t.id), isNot(contains('demo-infrastructure-2')));
        expect(
          await store.assign('demo-infrastructure-2', 'Fen İşleri'),
          isNull,
        );
        expect(
          store.ticketsFor(user('usta@demo.com')).map((t) => t.id),
          contains('demo-infrastructure-2'),
        );
      },
    );

    test('AC-6.8 Vatandaş operasyon taleplerini göremez', () {
      expect(store.ticketsFor(user('vatandas@demo.com')), isEmpty);
    });
  });

  group('İşlem bazında yetki', () {
    test('AC-6.8 Gözlemci atama ve onay yapamaz', () async {
      final observer = user('gozlemci@demo.com');
      expect(
        await store.assign('demo-infrastructure-2', 'Fen İşleri', by: observer),
        isNotNull,
      );
    });

    test(
      'AC-6.8 Birim Yöneticisi başka birimin talebinde işlem yapamaz',
      () async {
        final fen = user('yonetici@demo.com');
        expect(
          await store.assign('demo-infrastructure-1', 'Fen İşleri', by: fen),
          isNotNull,
        );
        expect(
          await store.assign('demo-infrastructure-2', 'Fen İşleri', by: fen),
          isNull,
        );
      },
    );

    test('AC-6.8 Saha Ekibi başka ekibin görevini başlatamaz', () async {
      final fen = user('usta@demo.com');
      final elektrik = user('elektrik.usta@demo.com');
      expect(await store.start('demo-infrastructure-1', by: fen), isNotNull);
      expect(await store.start('demo-infrastructure-1', by: elektrik), isNull);
    });

    test('AC-6.8 Pasif kullanıcı hiçbir işlem yapamaz', () async {
      final fen = user('yonetici@demo.com');
      expect(await org.updateUser(fen.copyWith(active: false)), isNull);
      final passive = user('yonetici@demo.com');
      expect(store.ticketsFor(passive), isEmpty);
      expect(
        await store.assign('demo-infrastructure-2', 'Fen İşleri', by: passive),
        isNotNull,
      );
    });
  });

  group('Merkezi rol yönetimi', () {
    test(
      'AC-6.9 Rolden kaldırılan yetki o roldeki kullanıcılara anında uygulanır',
      () async {
        final fen = user('yonetici@demo.com');
        access.setPermission(
          UserRole.unitManager,
          Permission.assignTickets,
          false,
        );
        expect(fen.can(Permission.assignTickets), isFalse);
        expect(
          await store.assign('demo-infrastructure-2', 'Fen İşleri', by: fen),
          isNotNull,
        );
      },
    );

    test('AC-6.9 Sistem Yöneticisi yetkileri değiştirilemez', () {
      expect(
        access.setPermission(
          UserRole.systemAdmin,
          Permission.manageUsers,
          false,
        ),
        isFalse,
      );
      expect(access.can(UserRole.systemAdmin, Permission.manageUsers), isTrue);
    });
  });

  group('Kullanıcı ve birim yönetimi', () {
    test('AC-18.2 Aynı e-posta ile ikinci kullanıcı eklenemez', () async {
      final error = await org.addUser(
        const AppUser(
          id: '',
          name: 'Deneme',
          email: 'admin@demo.com',
          role: UserRole.observer,
        ),
      );
      expect(error, isNotNull);
    });

    test(
      'AC-18.2 Birimsiz saha personeli eklenemez, birimle eklenir',
      () async {
        const draft = AppUser(
          id: '',
          name: 'Yeni Usta',
          email: 'yeni.usta@demo.com',
          role: UserRole.fieldTeam,
        );
        expect(await org.addUser(draft), isNotNull);
        expect(
          await org.addUser(draft.copyWith(department: 'Fen İşleri')),
          isNull,
        );
        expect(org.userByEmail('yeni.usta@demo.com'), isNotNull);
      },
    );

    test('AC-18.3 Son aktif Sistem Yöneticisi rolünü kaybedemez', () async {
      final admin = user('admin@demo.com');
      expect(
        await org.updateUser(admin.copyWith(role: UserRole.observer)),
        isNotNull,
      );
      expect(await org.updateUser(admin.copyWith(active: false)), isNotNull);
    });

    test(
      'AC-18.5 Kullanıcısı olan birim silinemez, boş birim silinir',
      () async {
        expect(
          await org.removeDepartment('Fen İşleri', hasTickets: false),
          isNotNull,
        );
        expect(await org.addDepartment('İmar'), isNull);
        expect(await org.removeDepartment('İmar', hasTickets: false), isNull);
        expect(org.departments, isNot(contains('İmar')));
      },
    );
  });

  testWidgets('AC-19.3 Gözlemci talep detayında işlem butonu görmez', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: ManagerTicketDetail(
          id: 'demo-infrastructure-2',
          user: user('gozlemci@demo.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    expect(find.textContaining('yalnızca görüntüleme'), findsOneWidget);
    expect(find.text('Ekip Görevlendir'), findsNothing);
    expect(find.text('Tamamlanmayı Onayla'), findsNothing);
  });
}
