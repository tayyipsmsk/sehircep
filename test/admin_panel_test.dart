// Doğrulanan kriterler: AC-18.1, AC-18.2, AC-18.3, AC-18.4, AC-18.5, AC-18.6

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/admin/admin_panel.dart';
import 'package:sehircep/screens/admin/department_management_screen.dart';
import 'package:sehircep/screens/admin/role_management_screen.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  AppUser admin() => OrganizationStore.instance.userByEmail('admin@demo.com')!;

  Future<List<BuildContext>> launch(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    final loggedOut = <BuildContext>[];
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: AdminPanel(user: admin(), onLogout: loggedOut.add),
      ),
    );
    await tester.pumpAndSettle();
    return loggedOut;
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(ValueKey(key));
    if (target.evaluate().isEmpty) {
      // Uzun listelerde öğe henüz oluşturulmamış olabilir.
      await tester.scrollUntilVisible(
        target,
        150,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> openManagement(WidgetTester tester, String section) async {
    await tester.tap(find.text('Yönetim'));
    await tester.pumpAndSettle();
    await tapKey(tester, section);
  }

  int openCount() => OperationsStore.instance.tickets
      .where((t) => t.status != OperationStatus.completed)
      .length;

  testWidgets(
    'AC-18.1 Sistem Yöneticisi selamlanır, belediye geneli öne çıkar',
    (tester) async {
      await launch(tester);
      expect(find.textContaining(', Murat'), findsOneWidget);
      expect(find.text('Tüm birimler'), findsOneWidget);
      expect(find.text('Yetki alanınız'), findsOneWidget);
      expect(find.text(AppBrand.appName), findsOneWidget);
      expect(find.text('Personel'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('staff-role-title')),
          matching: find.text('Sistem Yöneticisi'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Belediye genelinde ${openCount()} açık talep'),
        findsOneWidget,
      );
      await tapKey(tester, 'admin-pending-assign');
      expect(find.text('Atama Bekleyen'), findsOneWidget);
      expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
      expect(find.text('Kaldırım onarımı'), findsNothing);
    },
  );

  testWidgets(
    'AC-18.1 Birimlere göre açık talepler en yoğun birimden sıralanır',
    (tester) async {
      await launch(tester);
      final fen = find.byKey(const ValueKey('admin-load-Fen İşleri'));
      final elektrik = find.byKey(
        const ValueKey('admin-load-Elektrik ve Aydınlatma'),
      );
      expect(fen, findsOneWidget);
      expect(
        tester.getTopLeft(fen).dy,
        lessThan(tester.getTopLeft(elektrik).dy),
      );
      expect(
        find.descendant(of: fen, matching: find.text('2')),
        findsOneWidget,
      );
      expect(find.text('Birimler'), findsOneWidget);
      await tapKey(tester, 'admin-load-Fen İşleri');
      expect(find.widgetWithText(AppBar, 'Fen İşleri'), findsOneWidget);
      expect(find.text('2 talep'), findsOneWidget);
      expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
      expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapKey(tester, 'admin-departments-all');
      expect(find.byType(DepartmentManagementScreen), findsOneWidget);
    },
  );

  testWidgets('AC-18.1 Talepler sekmesi tüm birimleri gösterir', (
    tester,
  ) async {
    await launch(tester);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsOneWidget,
    );
    await tester.tap(find.text('Talepler'));
    await tester.pumpAndSettle();
    expect(find.text('Tüm birimlerdeki vatandaş talepleri'), findsOneWidget);
    expect(
      find.text('${OperationsStore.instance.tickets.length} talep'),
      findsOneWidget,
    );
  });

  testWidgets(
    'AC-18.1 Son işlemlerden talep açılır, Tüm Talepler sekmeye gider',
    (tester) async {
      await launch(tester);
      await tapKey(tester, 'admin-activity-0');
      expect(find.text('Talep Detayı'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tüm Talepler'));
      await tester.pumpAndSettle();
      expect(find.text('Talep, kategori, adres veya ekip ara'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-18.4 Rol yetkileri değiştirilir, Sistem Yöneticisi kilitli kalır',
    (tester) async {
      await launch(tester);
      await openManagement(tester, 'admin-roles');
      expect(find.byType(RoleManagementScreen), findsOneWidget);
      await tapKey(tester, 'role-unitManager');
      final total = Permission.values.length;
      expect(find.text('2 kullanıcı · 4 / $total yetki açık'), findsOneWidget);
      await tapKey(tester, 'perm-viewAllTickets');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('role-summary')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 kullanıcı · 5 / $total yetki açık'), findsOneWidget);
      expect(
        AccessControl.instance.can(
          UserRole.unitManager,
          Permission.viewAllTickets,
        ),
        isTrue,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapKey(tester, 'role-systemAdmin');
      expect(find.textContaining('kilitlidir'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('perm-manageUsers')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final lockedSwitch = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('perm-manageUsers')),
      );
      expect(lockedSwitch.onChanged, isNull);
    },
  );

  testWidgets('AC-18.2 Kullanıcılar aranır, role göre süzülür ve düzenlenir', (
    tester,
  ) async {
    await launch(tester);
    await openManagement(tester, 'admin-users');
    expect(find.text('7 kullanıcı'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ZEYNEP');
    await tester.pumpAndSettle();
    expect(find.text('1 kullanıcı'), findsOneWidget);
    expect(find.text('Zeynep D.'), findsOneWidget);
    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'role-filter-fieldTeam');
    expect(find.text('2 kullanıcı'), findsOneWidget);

    await tapKey(tester, 'user-u-field-fen');
    expect(find.text('Kullanıcıyı Düzenle'), findsOneWidget);
    expect(find.text('usta@demo.com'), findsWidgets);
    await tapKey(tester, 'user-active-switch');
    await tester.scrollUntilVisible(
      find.text('Kaydet'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Kullanıcı bilgileri güncellendi.'), findsOneWidget);
    expect(OrganizationStore.instance.userById('u-field-fen')!.active, isFalse);
    expect(find.text('Pasif'), findsOneWidget);
  });

  testWidgets('AC-18.2 Kendi adını değiştirince panel yeni adla selamlar', (
    tester,
  ) async {
    await launch(tester, size: const Size(390, 1500));
    expect(find.textContaining(', Murat'), findsOneWidget);
    await openManagement(tester, 'admin-users');
    await tapKey(tester, 'user-u-admin');
    await tester.enterText(find.byType(TextFormField).first, 'Kerem A.');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Kerem'), findsOneWidget);
    expect(find.textContaining('Murat'), findsNothing);
    await tester.tap(find.text('Hesabım'));
    await tester.pumpAndSettle();
    expect(find.text('Kerem A.'), findsOneWidget);
  });

  testWidgets(
    'AC-18.6 Yanlış cenaze duyurusu mezar kaydıyla birlikte kaldırılır',
    (tester) async {
      final notices = FakeBackend.notices
        ..seed('Yanlış Duyuru', day: -30)
        ..seed('Doğru Duyuru', day: 1);
      await notices.saveGrave('Yanlış Duyuru', testCemeteries[1].location);
      await launch(tester, size: const Size(390, 1500));
      await openManagement(tester, 'admin-notices');
      expect(find.text('Yanlış Duyuru'), findsOneWidget);
      expect(find.text('Geçmiş'), findsOneWidget);
      expect(find.text('Paylaş'), findsNothing);
      expect(find.textContaining('bildirim gitmez'), findsOneWidget);

      Finder remove() => find.descendant(
        of: find.byKey(const ValueKey('Yanlış Duyuru')),
        matching: find.text('Duyuruyu Kaldır'),
      );
      await tester.tap(remove());
      await tester.pumpAndSettle();
      expect(find.textContaining('mezar yeri kaydı silinir'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(notices.notices, hasLength(2));

      notices.failNext = const AppFailure('İnternet yok.');
      await tester.tap(remove());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('İnternet yok.'), findsOneWidget);
      expect(notices.notices, hasLength(2));

      await tester.tap(remove());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaldır'));
      await tester.pumpAndSettle();
      expect(find.text('Cenaze duyurusu kaldırıldı.'), findsOneWidget);
      expect(find.text('Yanlış Duyuru'), findsNothing);
      expect(notices.notices.single.name, 'Doğru Duyuru');
      expect(
        await FakeBackend.cemeteries.searchGraves('yanlış duyuru'),
        isEmpty,
      );
    },
  );

  test('AC-18.6 Cenaze duyurularını kaldırma yetkisi yalnızca Sistem Yöneticisindedir', () {
    for (final role in UserRole.values) {
      expect(
        AccessControl.instance.can(role, Permission.manageNotices),
        role == UserRole.systemAdmin,
      );
    }
  });

  testWidgets('AC-18.3 Yönetici kendi rolünü ve hesap durumunu değiştiremez', (
    tester,
  ) async {
    await launch(tester);
    await openManagement(tester, 'admin-users');
    await tapKey(tester, 'user-u-admin');
    expect(
      find.text('Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.'),
      findsOneWidget,
    );
    final active = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('user-active-switch')),
    );
    expect(active.onChanged, isNull);
  });

  testWidgets('AC-18.2 Yeni kullanıcı birimiyle birlikte oluşturulur', (
    tester,
  ) async {
    await launch(tester);
    await openManagement(tester, 'admin-users');
    await tester.tap(find.text('Yeni Kullanıcı'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni hesap'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Deniz A.');
    await tester.enterText(find.byType(TextFormField).at(1), 'deniz@demo.com');
    await tapKey(tester, 'user-department-field');
    await tester.tap(find.text('Park ve Bahçeler').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Kullanıcı Oluştur'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kullanıcı Oluştur'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Kullanıcı oluşturuldu. Şifresini belirlemesi için deniz@demo.com '
        'adresine e-posta gönderildi.',
      ),
      findsOneWidget,
    );
    final created = OrganizationStore.instance.userByEmail('deniz@demo.com')!;
    expect(created.role, UserRole.fieldTeam);
    expect(created.department, 'Park ve Bahçeler');
    expect(find.text('8 kullanıcı'), findsOneWidget);
  });

  testWidgets('AC-18.5 Birim eklenir, silinir ve taleplerine gidilir', (
    tester,
  ) async {
    await launch(tester);
    await openManagement(tester, 'admin-departments');
    await tester.tap(find.text('Yeni Birim'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Zabıta');
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Zabıta birimi eklendi.'), findsOneWidget);
    final card = find.byKey(const ValueKey('department-Zabıta'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: card, matching: find.byTooltip('Birimi sil')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Zabıta birimi silindi.'), findsOneWidget);
    expect(OrganizationStore.instance.departments, isNot(contains('Zabıta')));

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('department-Fen İşleri')),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tapKey(tester, 'department-Fen İşleri');
    expect(find.text('2 talep'), findsOneWidget);
  });

  testWidgets(
    'AC-18.1 Hesabım sekmesi yönetim yetkilerini gösterir ve çıkış yapar',
    (tester) async {
      final loggedOut = await launch(tester);
      await tester.tap(find.byTooltip('Hesabım'));
      await tester.pumpAndSettle();
      expect(find.text('Murat A.'), findsOneWidget);
      expect(find.text('Kullanıcı yönetimi'), findsOneWidget);
      expect(find.text('Rol ve yetki yönetimi'), findsOneWidget);
      final logout = find.text('Çıkış Yap');
      await tester.scrollUntilVisible(
        logout,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(logout);
      await tester.pumpAndSettle();
      expect(loggedOut, hasLength(1));
    },
  );

  testWidgets(
    'AC-18.1 Panel ve yönetim ekranları küçük ekranda ve büyük yazıda taşmaz',
    (tester) async {
      for (final (size, scale) in [
        (const Size(320, 568), 1.0),
        (const Size(320, 568), 1.3),
        (const Size(360, 640), 1.0),
        (const Size(402, 780), 1.0),
        (const Size(390, 800), 1.0),
        (const Size(390, 844), 1.3),
        (const Size(402, 874), 1.0),
      ]) {
        final reason = '$size × $scale';
        await launch(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: reason);
        expect(find.textContaining(', Murat'), findsOneWidget, reason: reason);
        await tester.tap(find.text('Yönetim'));
        await tester.pumpAndSettle();
        for (final section in [
          'admin-users',
          'admin-roles',
          'admin-departments',
        ]) {
          await tapKey(tester, section);
          expect(tester.takeException(), isNull, reason: '$reason $section');
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        // Büyük yazıda liste aşağı kaymış olabilir; başa dön.
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 800));
        await tester.pumpAndSettle();
        await tapKey(tester, 'admin-users');
        await tapKey(tester, 'user-u-field-fen');
        expect(tester.takeException(), isNull, reason: '$reason form');
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ana sayfa'));
        await tester.pumpAndSettle();
      }
    },
  );
}
