// Doğrulanan kriterler: AC-11.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/manager/unit_manager_panel.dart';

void main() {
  setUp(() {
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  AppUser unitManager() =>
      OrganizationStore.instance.userByEmail('yonetici@demo.com')!;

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
        home: UnitManagerPanel(user: unitManager(), onLogout: loggedOut.add),
      ),
    );
    await tester.pumpAndSettle();
    return loggedOut;
  }

  testWidgets(
    'AC-11.4 Birim Yöneticisi adıyla selamlanır, birimi ve marka görünür',
    (tester) async {
      await launch(tester);
      expect(find.textContaining(', Zeynep'), findsOneWidget);
      expect(find.text('Fen İşleri'), findsOneWidget);
      expect(find.text('Biriminiz'), findsOneWidget);
      expect(find.text(AppBrand.appName), findsOneWidget);
      expect(find.text('Personel'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('staff-role-title')),
          matching: find.text('Birim Yöneticisi'),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Yönetim'), findsNothing);
    },
  );

  testWidgets(
    'AC-11.4 Bekleyen işler kartı sayıyı gösterir ve atama listesini açar',
    (tester) async {
      await launch(tester);
      expect(find.text('Sizi bekleyen 1 iş'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pending-assign')));
      await tester.pumpAndSettle();
      expect(find.text('Atama Bekleyen'), findsOneWidget);
      expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
      expect(find.text('Kaldırım onarımı'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        await OperationsStore.instance.assign(
          'demo-infrastructure-2',
          'Fen İşleri',
        ),
        isNull,
      );
      await tester.pumpAndSettle();
      expect(find.text('Bekleyen işiniz yok'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-11.4 İstatistik yetkisi kapalıysa birim durumu sayıları çıkmaz',
    (tester) async {
      AccessControl.instance.setPermission(
        UserRole.unitManager,
        Permission.viewStatistics,
        false,
      );
      await launch(tester);
      expect(find.text('Birim durumu'), findsNothing);
      expect(find.byKey(const ValueKey('unit-open')), findsNothing);
      // Bekleyen işler istatistik değil, yöneticinin iş listesidir.
      expect(find.text('Sizi bekleyen 1 iş'), findsOneWidget);
      expect(find.text('Son İşlemler'), findsOneWidget);
    },
  );

  testWidgets('AC-11.4 Birim durumu kutuları ilgili listeyi açar', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byKey(const ValueKey('unit-in-progress')));
    await tester.pumpAndSettle();
    expect(find.text('1 talep'), findsOneWidget);
    expect(find.text('Kaldırım onarımı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('unit-open')));
    await tester.pumpAndSettle();
    expect(find.text('Açık Talepler'), findsOneWidget);
    expect(find.text('2 talep'), findsOneWidget);
  });

  testWidgets(
    'AC-11.4 Talepler sekmesi yalnızca birimin taleplerini listeler, tür seçimi göstermez',
    (tester) async {
      await launch(tester);
      await tester.tap(find.text('Talepler'));
      await tester.pumpAndSettle();
      expect(
        find.text('Fen İşleri birimine gelen vatandaş talepleri'),
        findsOneWidget,
      );
      expect(find.text('2 talep'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
      await tester.tap(find.text('Kırık kaldırım taşı'));
      await tester.pumpAndSettle();
      expect(find.text('Talep Detayı'), findsOneWidget);
      expect(find.text('Ekip Görevlendir'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-11.4 Son işlemlerden talep detayı açılır, tüm talepler sekmeye gider',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byKey(const ValueKey('activity-0')));
      await tester.pumpAndSettle();
      expect(find.text('Talep Detayı'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tüm Talepler'));
      await tester.pumpAndSettle();
      expect(find.text('Talep, kategori, adres veya ekip ara'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-11.4 Hesabım sekmesi rolün yetkilerini gösterir ve çıkış yapar',
    (tester) async {
      final loggedOut = await launch(tester);
      await tester.tap(find.byTooltip('Hesabım'));
      await tester.pumpAndSettle();
      expect(find.text('Zeynep D.'), findsOneWidget);
      expect(find.text('Birim Yöneticisi · Fen İşleri'), findsOneWidget);
      expect(find.text('Talebi ekibe atama'), findsOneWidget);
      expect(find.text('Kullanıcı yönetimi'), findsNothing);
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

  testWidgets('AC-11.4 Panel küçük ekranlarda ve büyük yazıda taşmaz', (
    tester,
  ) async {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 1.3),
      (const Size(320, 740), 1.0),
      (const Size(390, 844), 1.3),
      (const Size(402, 874), 1.0),
    ]) {
      await launch(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull, reason: '$size × $scale');
      expect(find.textContaining(', Zeynep'), findsOneWidget);
    }
  });
}
