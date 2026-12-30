// Doğrulanan kriterler: AC-6.1, AC-6.7

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/admin/admin_panel.dart';
import 'package:sehircep/screens/admin/user_management_screen.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/field/field_team_panel.dart';
import 'package:sehircep/screens/manager/unit_manager_panel.dart';
import 'package:sehircep/screens/observer/observer_panel.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  Future<void> tapRole(WidgetTester tester, String title) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(title),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('Giriş ekranında beş rol için hızlı giriş butonu vardır', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    for (final title in [
      'Vatandaş',
      'Sistem Yöneticisi',
      'Birim Yöneticisi',
      'Saha Ekibi',
      'Gözlemci',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
  });

  testWidgets(
    'AC-6.1 Sistem Yöneticisi kendi panelini açar, yönetime girer ve çıkar',
    (tester) async {
      await tapRole(tester, 'Sistem Yöneticisi');
      expect(find.byType(AdminPanel), findsOneWidget);
      expect(find.textContaining(', Murat'), findsOneWidget);
      await tester.tap(find.text('Yönetim'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admin-users')));
      await tester.pumpAndSettle();
      expect(find.byType(UserManagementScreen), findsOneWidget);
      expect(find.text('Zeynep D.'), findsOneWidget);
      // Uygulama Türkçe olduğu için geri tuşunun ipucu "Geri"dir.
      await tester.tap(find.byTooltip('Geri'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hesabım'));
      await tester.pumpAndSettle();
      final logout = find.text('Çıkış Yap');
      await tester.scrollUntilVisible(
        logout,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(logout);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'AC-6.1 Birim Yöneticisi yalnızca kendi birimini görür, yönetime giremez',
    (tester) async {
      await tapRole(tester, 'Birim Yöneticisi');
      expect(find.byType(UnitManagerPanel), findsOneWidget);
      expect(find.textContaining(', Zeynep'), findsOneWidget);
      expect(find.byTooltip('Yönetim'), findsNothing);
      final unit = OrganizationStore.instance.userByEmail('yonetici@demo.com')!;
      final visible = OperationsStore.instance.ticketsFor(unit);
      expect(visible, isNotEmpty);
      expect(
        visible.every((t) => responsibleDepartment(t) == 'Fen İşleri'),
        isTrue,
      );
    },
  );

  testWidgets('AC-6.1 Saha Ekibi kendi panelini açar ve adıyla selamlanır', (
    tester,
  ) async {
    await tapRole(tester, 'Saha Ekibi');
    expect(find.byType(FieldTeamPanel), findsOneWidget);
    expect(find.textContaining(', Emre'), findsOneWidget);
    expect(find.text('Fen İşleri'), findsOneWidget);
  });

  testWidgets('AC-6.1 Gözlemci kendi salt okunur paneline girer', (
    tester,
  ) async {
    await tapRole(tester, 'Gözlemci');
    expect(find.byType(ObserverPanel), findsOneWidget);
    expect(find.textContaining(', Selin'), findsOneWidget);
    expect(find.text('Raporlar'), findsOneWidget);
    expect(find.byTooltip('Yönetim'), findsNothing);
  });

  testWidgets('Vatandaş hızlı girişi ana sayfayı açar', (tester) async {
    await tapRole(tester, 'Vatandaş');
    expect(find.byType(CitizenHomeScreen), findsOneWidget);
  });

  testWidgets('AC-6.7 Pasif hesap e-postayla giriş yapamaz', (tester) async {
    // Firestore'daki kullanıcı belgesinde hesap pasif.
    final profile = FakeBackend.users.profiles['u-field-fen']!;
    FakeBackend.users.profiles['u-field-fen'] = (
      user: profile.user.copyWith(active: false),
      details: profile.details,
      seenStories: profile.seenStories,
    );
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'usta@demo.com');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      demoAccountPassword,
    );
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('pasif'), findsOneWidget);
  });
}
