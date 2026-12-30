// Doğrulanan kriterler: AC-3.5, AC-5.1, AC-6.7, AC-6.9, AC-6.11, AC-18.2,
//   AC-18.4, AC-18.5

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/department.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/admin/user_management_screen.dart';
import 'package:sehircep/services/auth_service.dart';

import 'support/fake_backend.dart';

void main() {
  final org = OrganizationStore.instance;
  final access = AccessControl.instance;
  tearDown(SessionStore.instance.signOut);

  Future<AppUser> signIn(String email) => SessionStore.instance.signInWithEmail(
    email: email,
    password: demoAccountPassword,
  );

  group('Oturum açılırken Firestore verisi', () {
    test('AC-6.9 rol yetkileri ve birimler Firestore\'dan okunur', () async {
      FakeBackend.organization.roles[UserRole.unitManager]!.remove(
        Permission.assignTickets,
      );
      FakeBackend.organization.departments.add(
        const Department(id: 'zabita', name: 'Zabıta', order: 8),
      );
      final manager = await signIn('yonetici@demo.com');
      expect(manager.can(Permission.assignTickets), isFalse);
      expect(manager.can(Permission.reviewTickets), isTrue);
      expect(org.departments.last, 'Zabıta');
    });

    test(
      'AC-6.9 Sistem Yöneticisi rolü Firestore\'da kısılsa da tam yetkilidir',
      () async {
        FakeBackend.organization.roles[UserRole.systemAdmin] = {};
        final admin = await signIn('admin@demo.com');
        expect(admin.can(Permission.manageUsers), isTrue);
      },
    );

    test(
      'AC-6.11 kullanıcı listesini yalnızca yönetici yükler, çıkışta silinir',
      () async {
        org.clearUsers();
        await signIn('usta@demo.com');
        expect(org.users, isEmpty);
        SessionStore.instance.signOut();

        await signIn('admin@demo.com');
        expect(org.users, hasLength(demoAccounts.length));
        SessionStore.instance.signOut();
        expect(org.users, isEmpty);
      },
    );

    test('AC-6.7 birimler okunamazsa oturum açılmaz', () async {
      FakeBackend.organization.failNext = const AppFailure(
        'Sunucuya ulaşılamadı.',
      );
      await expectLater(signIn('admin@demo.com'), throwsA(isA<AppFailure>()));
      expect(SessionStore.instance.user, isNull);
      expect(FakeBackend.auth.currentUserId, isNull);
    });
  });

  group('Personel yönetimi', () {
    const draft = AppUser(
      id: '',
      name: 'Deniz Aksoy',
      email: 'Deniz.Aksoy@Belediye.gov.tr ',
      role: UserRole.fieldTeam,
      department: 'Park ve Bahçeler',
    );

    test(
      'AC-18.2 yeni personele hesap açılır, belge yazılır ve e-posta gider',
      () async {
        expect(await org.addUser(draft), isNull);
        const email = 'deniz.aksoy@belediye.gov.tr';
        expect(FakeBackend.auth.hasAccount(email), isTrue);
        expect(FakeBackend.auth.resetRequests, [email]);
        final created = org.userByEmail(email)!;
        final stored = FakeBackend.users.profiles[created.id]!.user;
        expect(stored.role, UserRole.fieldTeam);
        expect(stored.department, 'Park ve Bahçeler');
        expect(stored.name, 'Deniz Aksoy');
      },
    );

    test('AC-18.2 belge yazılamazsa açılan hesap geri silinir', () async {
      FakeBackend.organization.failNext = const AppFailure(
        'Bu işlem için yetkiniz yok.',
      );
      expect(await org.addUser(draft), 'Bu işlem için yetkiniz yok.');
      expect(
        FakeBackend.auth.hasAccount('deniz.aksoy@belediye.gov.tr'),
        isFalse,
      );
      expect(org.userByEmail('deniz.aksoy@belediye.gov.tr'), isNull);
      expect(FakeBackend.auth.resetRequests, isEmpty);
    });

    test('AC-18.2 pasif yapılan personel artık giriş yapamaz', () async {
      final usta = org.userByEmail('usta@demo.com')!;
      expect(await org.updateUser(usta.copyWith(active: false)), isNull);
      await expectLater(
        signIn('usta@demo.com'),
        throwsA(
          isA<AppFailure>().having(
            (f) => f.message,
            'message',
            contains('pasif'),
          ),
        ),
      );
    });

    test('AC-18.2 kaydedilemeyen değişiklik listeye yansımaz', () async {
      final usta = org.userByEmail('usta@demo.com')!;
      FakeBackend.organization.failNext = const AppFailure(
        'Sunucuya ulaşılamadı.',
      );
      expect(
        await org.updateUser(usta.copyWith(name: 'Emre Kaya')),
        'Sunucuya ulaşılamadı.',
      );
      expect(org.userByEmail('usta@demo.com')!.name, 'Emre K.');
    });

    test('AC-18.2 e-posta adresi düzenlemede değişmez', () async {
      final usta = org.userByEmail('usta@demo.com')!;
      expect(
        await org.updateUser(
          usta.copyWith(email: 'baska@demo.com', name: 'Emre Kaya'),
        ),
        isNull,
      );
      expect(org.userById(usta.id)!.email, 'usta@demo.com');
      expect(org.userById(usta.id)!.name, 'Emre Kaya');
    });
  });

  group('Rol yetkileri ve birimler', () {
    test('AC-18.4 yetki değişikliği kaydedilir', () async {
      expect(
        await org.setPermission(
          UserRole.observer,
          Permission.assignTickets,
          true,
        ),
        isNull,
      );
      expect(
        FakeBackend.organization.roles[UserRole.observer],
        contains(Permission.assignTickets),
      );
    });

    test('AC-18.4 kaydedilemeyen yetki değişikliği geri alınır', () async {
      FakeBackend.organization.failNext = const AppFailure(
        'Sunucuya ulaşılamadı.',
      );
      expect(
        await org.setPermission(
          UserRole.citizen,
          Permission.supportReports,
          false,
        ),
        'Sunucuya ulaşılamadı.',
      );
      expect(access.can(UserRole.citizen, Permission.supportReports), isTrue);
    });

    test('AC-18.5 yeni birim kalıcı kimlikle kaydedilir', () async {
      expect(await org.addDepartment('Zabıta Müdürlüğü'), isNull);
      expect(
        FakeBackend.organization.departments.map((d) => d.id),
        contains('zabita-mudurlugu'),
      );
      expect(org.departmentIdOf('Zabıta Müdürlüğü'), 'zabita-mudurlugu');
      expect(await org.addDepartment('zabıta müdürlüğü'), isNotNull);
    });

    test('AC-3.5 birim kimliği Türkçe harfleri sadeleştirir', () {
      expect(departmentSlug('Fen İşleri'), 'fen-isleri');
      expect(departmentSlug('Elektrik ve Aydınlatma'), 'elektrik-aydinlatma');
      expect(departmentSlug('Su ve Kanalizasyon'), 'su-kanalizasyon');
      expect(departmentSlug('Park ve Bahçeler'), 'park-bahceler');
      expect(departmentSlug('Çevre Koruma ve Kontrol'), 'cevre-koruma-kontrol');
      expect(departmentSlug('  '), 'birim');
    });
  });

  test(
    'AC-5.1 başlangıç verisi betiği uygulamadaki varsayılanlarla aynıdır',
    () {
      final source = File('tool/firebase/base_data.mjs').readAsStringSync();
      final departments = [
        for (final m in RegExp(
          r"\{ id: '([^']+)', name: '([^']+)' \}",
        ).allMatches(source))
          (m.group(1)!, m.group(2)!),
      ];
      expect(
        departments.map((d) => d.$2).toList(),
        org.departments,
        reason: 'birim adları ve sırası',
      );
      for (final (id, name) in departments) {
        expect(departmentSlug(name), id, reason: name);
      }
      // Testlerdeki kategoriler de sunucuya yazılanlarla aynı kalsın.
      final categories = [
        for (final m in RegExp(
          r"\{ id: '([^']+)', name: '([^']+)', description: '([^']+)', "
          r"departmentId: '([^']+)' \}",
        ).allMatches(source))
          (m.group(1)!, m.group(2)!, m.group(3)!, m.group(4)!),
      ];
      expect(categories, [
        for (final c in FakeReportRepository.categories)
          (c.id, c.name, c.description, c.departmentId),
      ]);
      for (final (_, _, _, departmentId) in categories) {
        expect(departments.map((d) => d.$1), contains(departmentId));
      }
      for (final role in UserRole.values) {
        final match = RegExp('${role.name}: \\[([^\\]]*)\\]')
            .firstMatch(source);
        expect(match, isNotNull, reason: role.name);
        final names = RegExp(r"'(\w+)'")
            .allMatches(match!.group(1)!)
            .map((m) => m.group(1))
            .toSet();
        expect(
          names,
          AccessControl.defaultsOf(role).map((p) => p.name).toSet(),
          reason: role.name,
        );
      }
    },
  );

  testWidgets(
    'AC-18.2 düzenlemede e-posta kilitlidir ve şifre bağlantısı gönderilir',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final admin = org.userByEmail('admin@demo.com')!;
      await tester.pumpWidget(
        MaterialApp(
          home: UserFormScreen(
            actor: admin,
            editing: org.userByEmail('usta@demo.com'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final email = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('user-email-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(email.readOnly, isTrue);
      expect(find.text('Giriş adresi değiştirilemez.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('user-password-link')));
      await tester.pumpAndSettle();
      expect(FakeBackend.auth.resetRequests, ['usta@demo.com']);
      expect(
        find.text(
          'usta@demo.com adresine şifre belirleme bağlantısı gönderildi.',
        ),
        findsOneWidget,
      );
    },
  );
}
