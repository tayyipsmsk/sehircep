// Doğrulanan kriterler: AC-19.1, AC-19.2, AC-19.3, AC-19.4

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/observer/observer_panel.dart';

void main() {
  setUp(() {
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  AppUser observer() =>
      OrganizationStore.instance.userByEmail('gozlemci@demo.com')!;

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
        home: ObserverPanel(user: observer(), onLogout: loggedOut.add),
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

  Future<void> openTab(WidgetTester tester, String label) async {
    // Alt menü sayfa gövdesinden sonra çizilir.
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Finder valueIn(String key, String value) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.text(value),
  );

  int total() => OperationsStore.instance.tickets.length;

  Future<void> finishSampleTask() async {
    final store = OperationsStore.instance;
    expect(await store.start('demo-infrastructure-1'), isNull);
    expect(
      await store.submitForApproval('demo-infrastructure-1', 'Bitti'),
      isNull,
    );
    expect(await store.approve('demo-infrastructure-1'), isNull);
  }

  testWidgets(
    'AC-19.1 Gözlemci selamlanır, unvanı ve belediye geneli görünür',
    (tester) async {
      await launch(tester);
      expect(find.textContaining(', Selin'), findsOneWidget);
      expect(find.text('Tüm birimler'), findsOneWidget);
      expect(find.text('İzleme alanınız'), findsOneWidget);
      expect(find.text(AppBrand.appName), findsOneWidget);
      expect(find.text('Personel'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('staff-role-title')),
          matching: find.text('Gözlemci'),
        ),
        findsOneWidget,
      );
      expect(find.text('Belediye genelinde ${total()} talep'), findsOneWidget);
      expect(valueIn('observer-open', '${total()}'), findsOneWidget);
      expect(valueIn('observer-completed', '0'), findsOneWidget);
      await tapKey(tester, 'observer-open');
      expect(find.widgetWithText(AppBar, 'Açık Talepler'), findsOneWidget);
      expect(find.text('${total()} talep'), findsOneWidget);
    },
  );

  testWidgets('AC-19.1 Aşama şeridi açık talepleri sayar ve listeyi açar', (
    tester,
  ) async {
    await launch(tester);
    expect(valueIn('observer-stage-received', '1'), findsOneWidget);
    expect(valueIn('observer-stage-assigned', '1'), findsOneWidget);
    expect(valueIn('observer-stage-in-progress', '3'), findsOneWidget);
    expect(valueIn('observer-stage-approval', '0'), findsOneWidget);
    await tapKey(tester, 'observer-stage-received');
    expect(find.widgetWithText(AppBar, 'Atama Bekliyor'), findsOneWidget);
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
  });

  testWidgets('AC-19.1 Panel diğer rollerin işlemleriyle anında güncellenir', (
    tester,
  ) async {
    await launch(tester);
    await finishSampleTask();
    await tester.pumpAndSettle();
    expect(valueIn('observer-completed', '1'), findsOneWidget);
    expect(valueIn('observer-open', '${total() - 1}'), findsOneWidget);
    expect(valueIn('observer-stage-assigned', '0'), findsOneWidget);
    expect(find.text('Tamamlanma onaylandı'), findsWidgets);
  });

  testWidgets('AC-19.2 Raporlar süreç dağılımını oranlarıyla gösterir', (
    tester,
  ) async {
    await launch(tester);
    await openTab(tester, 'Raporlar');
    expect(
      find.text('Belediye genelindeki taleplerin dağılımı'),
      findsOneWidget,
    );
    expect(valueIn('report-status', '${total()} talep'), findsOneWidget);
    expect(valueIn('report-status-received', '1'), findsOneWidget);
    expect(valueIn('report-status-received', '%20'), findsOneWidget);
    expect(valueIn('report-status-inProgress', '%60'), findsOneWidget);
    expect(valueIn('report-status-completed', '0'), findsOneWidget);
    await tapKey(tester, 'report-status-inProgress');
    expect(find.widgetWithText(AppBar, 'İşlemde'), findsOneWidget);
    expect(find.text('3 talep'), findsOneWidget);
  });

  testWidgets('AC-19.2 Raporlar birimleri en yoğundan sıralar ve birimi açar', (
    tester,
  ) async {
    await launch(tester);
    await openTab(tester, 'Raporlar');
    final fen = find.byKey(const ValueKey('report-department-Fen İşleri'));
    final elektrik = find.byKey(
      const ValueKey('report-department-Elektrik ve Aydınlatma'),
    );
    expect(tester.getTopLeft(fen).dy, lessThan(tester.getTopLeft(elektrik).dy));
    expect(valueIn('report-department-Fen İşleri', '2'), findsOneWidget);
    // Açık talebi olmayan birimler de raporda sıfırla yer alır.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('report-department-Veteriner İşleri')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(valueIn('report-department-Veteriner İşleri', '0'), findsOneWidget);
    await tapKey(tester, 'report-department-Fen İşleri');
    expect(find.widgetWithText(AppBar, 'Fen İşleri'), findsOneWidget);
    expect(find.text('2 talep'), findsOneWidget);
    expect(find.text('Kaldırım onarımı'), findsOneWidget);
  });

  testWidgets('AC-19.2 Raporlar kategorileri sayar ve kategoriyi açar', (
    tester,
  ) async {
    await launch(tester);
    await openTab(tester, 'Raporlar');
    await tapKey(tester, 'report-category-Yol & Kaldırım');
    expect(find.widgetWithText(AppBar, 'Yol & Kaldırım'), findsOneWidget);
    expect(find.text('Bu kategorideki talepler'), findsOneWidget);
    expect(find.text('2 talep'), findsOneWidget);
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    expect(find.text('Kaldırım onarımı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(valueIn('report-category-Yol & Kaldırım', '2'), findsOneWidget);
    expect(valueIn('report-categories', '4 kategori'), findsOneWidget);
  });

  testWidgets('AC-19.3 Talepler salt okunurdur; detayda işlem düğmesi yoktur', (
    tester,
  ) async {
    await launch(tester);
    // Gözlemci işlem yapmadığı için sekmelerde bekleyen iş rozeti yoktur.
    expect(
      tester
          .widgetList<Badge>(find.byType(Badge))
          .where((b) => b.isLabelVisible),
      isEmpty,
    );
    await openTab(tester, 'Talepler');
    expect(
      find.text('Tüm birimlerdeki talepler · yalnızca görüntüleme'),
      findsOneWidget,
    );
    expect(find.text('${total()} talep'), findsOneWidget);
    await tester.tap(find.text('Kırık kaldırım taşı'));
    await tester.pumpAndSettle();
    expect(find.text('Talep Detayı'), findsOneWidget);
    expect(find.textContaining('yalnızca görüntüleme'), findsOneWidget);
    expect(find.text('Ekip Görevlendir'), findsNothing);
    expect(find.text('Tamamlanmayı Onayla'), findsNothing);
  });

  testWidgets(
    'AC-19.1 Son işlemlerden talep açılır, Tüm Talepler sekmeye gider',
    (tester) async {
      await launch(tester);
      await tapKey(tester, 'observer-activity-0');
      expect(find.text('Talep Detayı'), findsOneWidget);
      expect(find.text('Ekip Görevlendir'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tüm Talepler'));
      await tester.pumpAndSettle();
      expect(find.text('Talep, kategori, adres veya ekip ara'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-19.3 Hesabım sekmesi yalnızca görüntüleme yetkilerini gösterir',
    (tester) async {
      final loggedOut = await launch(tester);
      await openTab(tester, 'Hesabım');
      expect(find.text('Selin T.'), findsOneWidget);
      expect(find.text('Tüm talepleri görüntüleme'), findsOneWidget);
      expect(
        find.text('Operasyon özeti ve istatistikleri görüntüleme'),
        findsOneWidget,
      );
      expect(find.text('Talebi ekibe atama'), findsNothing);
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
    'AC-19.4 İstatistik yetkisi kapalıysa Raporlar ve özet sayılar çıkmaz',
    (tester) async {
      AccessControl.instance.setPermission(
        UserRole.observer,
        Permission.viewStatistics,
        false,
      );
      await launch(tester);
      expect(find.text('Raporlar'), findsNothing);
      expect(find.byKey(const ValueKey('observer-open')), findsNothing);
      expect(
        find.byKey(const ValueKey('observer-stage-received')),
        findsNothing,
      );
      // Talepleri görme yetkisi sürdüğü için kayıtlar ve son işlemler kalır.
      expect(find.byKey(const ValueKey('observer-activity-0')), findsOneWidget);
      await tester.tap(find.text('Tüm Talepler'));
      await tester.pumpAndSettle();
      expect(find.text('Talep, kategori, adres veya ekip ara'), findsOneWidget);
      expect(find.text('${total()} talep'), findsOneWidget);
      await tester.tap(find.byTooltip('Hesabım'));
      await tester.pumpAndSettle();
      expect(find.text('Tüm talepleri görüntüleme'), findsOneWidget);
      expect(
        find.text('Operasyon özeti ve istatistikleri görüntüleme'),
        findsNothing,
      );
    },
  );

  testWidgets('AC-19.4 Yetki panel açıkken değişirse açık sekme korunur', (
    tester,
  ) async {
    void setStatistics(bool enabled) => AccessControl.instance.setPermission(
      UserRole.observer,
      Permission.viewStatistics,
      enabled,
    );
    await launch(tester);
    await openTab(tester, 'Hesabım');
    setStatistics(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Yetkilerim'), findsOneWidget);
    setStatistics(true);
    await tester.pumpAndSettle();
    expect(find.text('Yetkilerim'), findsOneWidget);
    // Açık olan sekme kalkarsa ana sayfaya dönülür.
    await openTab(tester, 'Raporlar');
    setStatistics(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining(', Selin'), findsOneWidget);
  });

  testWidgets(
    'AC-19.1 Panel ve raporlar küçük ekranda ve büyük yazıda taşmaz',
    (tester) async {
      for (final (size, scale) in [
        (const Size(320, 568), 1.0),
        (const Size(320, 568), 1.3),
        (const Size(360, 640), 1.0),
        (const Size(390, 700), 1.0),
        (const Size(402, 780), 1.0),
        (const Size(390, 844), 1.3),
        (const Size(402, 874), 1.0),
      ]) {
        final reason = '$size × $scale';
        await launch(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull, reason: reason);
        expect(find.textContaining(', Selin'), findsOneWidget, reason: reason);
        for (final tab in ['Raporlar', 'Talepler', 'Hesabım', 'Ana sayfa']) {
          await openTab(tester, tab);
          expect(tester.takeException(), isNull, reason: '$reason $tab');
        }
        await openTab(tester, 'Raporlar');
        await tapKey(tester, 'report-category-Park & Bahçe');
        expect(tester.takeException(), isNull, reason: '$reason kategori');
        await tester.pageBack();
        await tester.pumpAndSettle();
        await openTab(tester, 'Ana sayfa');
      }
    },
  );
}
