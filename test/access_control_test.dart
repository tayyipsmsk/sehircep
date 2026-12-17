import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/manager/manager_operations_screen.dart';

void main() {
  final store = OperationsStore.instance;
  final org = OrganizationStore.instance;
  final access = AccessControl.instance;
  AppUser user(String email) => org.userByEmail(email)!;

  setUp(() {
    store.reset();
    access.reset();
    org.reset();
  });

  group('Görünürlük', () {
    test('Sistem Yöneticisi ve Gözlemci tüm talepleri görür', () {
      final all = store.tickets.length;
      expect(store.ticketsFor(user('admin@demo.com')).length, all);
      expect(store.ticketsFor(user('gozlemci@demo.com')).length, all);
    });

    test('Birim Yöneticisi yalnızca kendi biriminin taleplerini görür', () {
      final fen = store.ticketsFor(user('yonetici@demo.com'));
      final elektrik = store.ticketsFor(user('elektrik.yonetici@demo.com'));
      expect(fen.map((t) => t.id), contains('demo-infrastructure-2'));
      expect(fen.map((t) => t.id), isNot(contains('demo-infrastructure-1')));
      expect(elektrik.map((t) => t.id), contains('demo-infrastructure-1'));
    });

    test('Saha Ekibi yalnızca kendi ekibine atanan görevleri görür', () {
      final fen = store.ticketsFor(user('usta@demo.com'));
      expect(fen.every((t) => t.assignedTeam == 'Fen İşleri'), isTrue);
      expect(fen.map((t) => t.id), isNot(contains('demo-infrastructure-2')));
      expect(store.assign('demo-infrastructure-2', 'Fen İşleri'), isTrue);
      expect(
        store.ticketsFor(user('usta@demo.com')).map((t) => t.id),
        contains('demo-infrastructure-2'),
      );
    });

    test('Vatandaş operasyon taleplerini göremez', () {
      expect(store.ticketsFor(user('vatandas@demo.com')), isEmpty);
    });
  });

  group('İşlem bazında yetki', () {
    test('Gözlemci atama ve onay yapamaz', () {
      final observer = user('gozlemci@demo.com');
      expect(
        store.assign('demo-infrastructure-2', 'Fen İşleri', by: observer),
        isFalse,
      );
    });

    test('Birim Yöneticisi başka birimin talebinde işlem yapamaz', () {
      final fen = user('yonetici@demo.com');
      expect(
        store.assign('demo-infrastructure-1', 'Fen İşleri', by: fen),
        isFalse,
      );
      expect(
        store.assign('demo-infrastructure-2', 'Fen İşleri', by: fen),
        isTrue,
      );
    });

    test('Saha Ekibi başka ekibin görevini başlatamaz', () {
      final fen = user('usta@demo.com');
      final elektrik = user('elektrik.usta@demo.com');
      expect(store.start('demo-infrastructure-1', by: fen), isFalse);
      expect(store.start('demo-infrastructure-1', by: elektrik), isTrue);
    });

    test('Pasif kullanıcı hiçbir işlem yapamaz', () {
      final fen = user('yonetici@demo.com');
      expect(org.updateUser(fen.copyWith(active: false)), isNull);
      final passive = user('yonetici@demo.com');
      expect(store.ticketsFor(passive), isEmpty);
      expect(
        store.assign('demo-infrastructure-2', 'Fen İşleri', by: passive),
        isFalse,
      );
    });
  });

  group('Merkezi rol yönetimi', () {
    test(
      'Rolden kaldırılan yetki o roldeki kullanıcılara anında uygulanır',
      () {
        final fen = user('yonetici@demo.com');
        access.setPermission(
          UserRole.unitManager,
          Permission.assignTickets,
          false,
        );
        expect(fen.can(Permission.assignTickets), isFalse);
        expect(
          store.assign('demo-infrastructure-2', 'Fen İşleri', by: fen),
          isFalse,
        );
      },
    );

    test('Sistem Yöneticisi yetkileri değiştirilemez', () {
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
    test('Aynı e-posta ile ikinci kullanıcı eklenemez', () {
      final error = org.addUser(
        const AppUser(
          id: '',
          name: 'Deneme',
          email: 'admin@demo.com',
          role: UserRole.observer,
        ),
      );
      expect(error, isNotNull);
    });

    test('Birimsiz saha personeli eklenemez, birimle eklenir', () {
      const draft = AppUser(
        id: '',
        name: 'Yeni Usta',
        email: 'yeni.usta@demo.com',
        role: UserRole.fieldTeam,
      );
      expect(org.addUser(draft), isNotNull);
      expect(org.addUser(draft.copyWith(department: 'Fen İşleri')), isNull);
      expect(org.userByEmail('yeni.usta@demo.com'), isNotNull);
    });

    test('Son aktif Sistem Yöneticisi rolünü kaybedemez', () {
      final admin = user('admin@demo.com');
      expect(
        org.updateUser(admin.copyWith(role: UserRole.observer)),
        isNotNull,
      );
      expect(org.updateUser(admin.copyWith(active: false)), isNotNull);
    });

    test('Kullanıcısı olan birim silinemez, boş birim silinir', () {
      expect(org.removeDepartment('Fen İşleri', hasTickets: false), isNotNull);
      expect(org.addDepartment('İmar'), isNull);
      expect(org.removeDepartment('İmar', hasTickets: false), isNull);
      expect(org.departments, isNot(contains('İmar')));
    });
  });

  testWidgets('Gözlemci talep detayında işlem butonu görmez', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: ManagerOperationsScreen(
          onLogout: (_) {},
          user: user('gozlemci@demo.com'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('summary-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kırık kaldırım taşı').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('yalnızca görüntüleme'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ekip Görevlendir'), findsNothing);
    expect(find.text('Tamamlanmayı Onayla'), findsNothing);
  });
}
