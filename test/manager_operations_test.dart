import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/screens/manager/manager_operations_screen.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/infrastructure_requests_store.dart';
import 'package:kentbag/providers/funeral_requests_store.dart';
import 'package:kentbag/screens/funeral/funeral_services.dart';

void main() {
  setUp(() => OperationsStore.instance.reset());
  Finder recentScrollable() => find.descendant(
    of: find.byKey(const ValueKey('recent-activity-list')),
    matching: find.byType(Scrollable),
  );

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: ManagerOperationsScreen(onLogout: (_) {})),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTicket(WidgetTester tester, String title) async {
    final target = find.text(title);
    // Aynı talebin birden çok işlem satırı listede olabilir; görünürse kaydırma gerekmez.
    if (target.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        160,
        scrollable: recentScrollable(),
      );
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(target.first);
    await tester.pumpAndSettle();
    if (target.first.hitTestable().evaluate().isEmpty) {
      await tester.drag(recentScrollable(), const Offset(0, -100));
      await tester.pumpAndSettle();
    }
    await tester.tap(target.first);
    await tester.pumpAndSettle();
  }

  testWidgets('Yönetici kategoriden önerilen birimi değiştirebilir', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text('Operasyon Özeti'), findsOneWidget);
    await openTicket(tester, 'Kırık kaldırım taşı');
    final assign = find.text('Ekip Görevlendir');
    await tester.scrollUntilVisible(
      assign,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(assign);
    await tester.pumpAndSettle();
    expect(find.text('Fen İşleri'), findsOneWidget);
    await tester.tap(find.text('Fen İşleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Veteriner İşleri').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekip Ata'));
    await tester.pumpAndSettle();
    final ticket = OperationsStore.instance.tickets.firstWhere(
      (t) => t.id == 'demo-infrastructure-2',
    );
    expect(ticket.assignedTeam, 'Veteriner İşleri');
    expect(ticket.status, OperationStatus.assigned);
  });

  testWidgets(
    'Yönetici ana ekranı son beş işlemi ve istenen sıralamayı gösterir',
    (tester) async {
      final store = OperationsStore.instance;
      expect(store.assign('demo-infrastructure-2', 'Fen İşleri'), isTrue);
      expect(store.start('demo-infrastructure-2'), isTrue);
      expect(
        store.submitForApproval('demo-infrastructure-2', 'Örnek işlem notu'),
        isTrue,
      );
      expect(store.approve('demo-infrastructure-2'), isTrue);
      expect(store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isTrue);
      await launch(tester);
      expect(find.text('Talep Havuzu'), findsNothing);
      expect(find.text('İşlem Bekleyenler'), findsNothing);
      final unassigned = find.byKey(const ValueKey('stat-Atama Bekleyen'));
      final open = find.byKey(const ValueKey('stat-Açık Talep'));
      expect(
        tester.getTopLeft(unassigned).dx,
        lessThan(tester.getTopLeft(open).dx),
      );
      expect(find.text('Son İşlemler'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('activity-4')),
        180,
        scrollable: recentScrollable(),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('activity-4')), findsOneWidget);
      expect(find.byKey(const ValueKey('activity-5')), findsNothing);
      expect(
        find.byKey(const ValueKey('recent-activity-list')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Yalnız son işlemler kendi alanında kayar, ana başlık sabit kalır',
    (tester) async {
      final store = OperationsStore.instance;
      expect(store.assign('demo-infrastructure-2', 'Fen İşleri'), isTrue);
      expect(store.start('demo-infrastructure-2'), isTrue);
      expect(
        store.submitForApproval('demo-infrastructure-2', 'Örnek not'),
        isTrue,
      );
      expect(store.approve('demo-infrastructure-2'), isTrue);
      expect(store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isTrue);
      await launch(tester);
      final header = find.text('Operasyon Özeti');
      final before = tester.getTopLeft(header);
      final list = find.byKey(const ValueKey('recent-activity-list'));
      expect(list, findsOneWidget);
      await tester.drag(list, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(header), before);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('activity-4')),
        160,
        scrollable: find.descendant(
          of: list,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('activity-4')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('activity-5')), findsNothing);
    },
  );

  testWidgets(
    'Kayıt aramasında Türkçe harf farkı gözetilmez ve ekip adı da aranır',
    (tester) async {
      await launch(tester);
      await tester.tap(find.byKey(const ValueKey('summary-all')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'YAGMUR');
      await tester.pumpAndSettle();
      expect(find.text('1 talep'), findsOneWidget);
      expect(find.text('Yağmur ızgarası temizliği'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'elektrik');
      await tester.pumpAndSettle();
      expect(find.text('Sokak lambası çalışmıyor'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'bulunmayan kayit');
      await tester.pumpAndSettle();
      expect(find.text('Talep bulunamadı'), findsOneWidget);
      await tester.tap(find.byTooltip('Aramayı temizle'));
      await tester.pumpAndSettle();
      expect(find.text('Talep bulunamadı'), findsNothing);
      expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    },
  );

  testWidgets('Atama sonrası bilgi verilir ve düğme ekibi değiştirmeye döner', (
    tester,
  ) async {
    await launch(tester);
    await openTicket(tester, 'Kırık kaldırım taşı');
    expect(find.text('Ekibi Değiştir'), findsNothing);
    await tester.tap(find.text('Ekip Görevlendir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekip Ata'));
    await tester.pumpAndSettle();
    expect(find.text('Talep Fen İşleri birimine atandı.'), findsOneWidget);
    expect(find.text('Ekibi Değiştir'), findsOneWidget);
    expect(find.text('Ekip Görevlendir'), findsNothing);
  });

  testWidgets('Özet kutuları ayrı filtreli sayfalara gider ve geri döner', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byKey(const ValueKey('stat-Atama Bekleyen')));
    await tester.pumpAndSettle();
    expect(find.text('Kırık kaldırım taşı'), findsOneWidget);
    expect(find.text('Cenaze ve defin hizmeti'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recent-activity-list')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stat-Tamamlanan')));
    await tester.pumpAndSettle();
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('summary-all')));
    await tester.pumpAndSettle();
    expect(find.text('Tüm Kayıtlar'), findsWidgets);
  });

  testWidgets('Yönetici ana ekranı dar ve kısa ekranlara sığar', (
    tester,
  ) async {
    for (final size in [
      const Size(320, 568),
      const Size(320, 640),
      const Size(320, 740),
      const Size(390, 844),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(home: ManagerOperationsScreen(onLogout: (_) {})),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('recent-activity-list')),
        findsOneWidget,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: '$size için taşma olmamalı',
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('recent-activity-list')))
            .height,
        greaterThan(45),
        reason: '$size ekranında son işlemlere alan ayrılmalı',
      );
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets(
    'Durum ana sayfadan seçilir; kayıt sayfalarında yalnızca arama ve tür seçimi kalır',
    (tester) async {
      await launch(tester);
      for (final key in [
        'summary-all',
        'stat-Atama Bekleyen',
        'stat-Açık Talep',
        'in-progress-all',
        'stat-Onay Bekleyen',
        'stat-Tamamlanan',
      ]) {
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
        expect(find.text('Duruma göre filtrele'), findsNothing);
        expect(find.byType(TextField), findsOneWidget);
        expect(find.byType(ChoiceChip), findsNWidgets(3));
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'İşlemde şeridi yatay kayar; detay ve tüm liste gerçek durumla güncellenir',
    (tester) async {
      await launch(tester);
      final store = OperationsStore.instance;
      final strip = find.byKey(const ValueKey('in-progress-strip'));
      expect(find.text('İşlemde (3)'), findsOneWidget);
      final samples = store.tickets
          .where((t) => t.status == OperationStatus.inProgress)
          .toList();
      expect(samples.map((t) => t.id).toSet(), hasLength(3));
      expect(
        samples.every((t) => t.isSample && t.assignedTeam.isNotEmpty),
        isTrue,
      );
      expect(
        tester.getTopLeft(strip).dy,
        greaterThan(
          tester
              .getBottomLeft(find.byKey(const ValueKey('stat-Açık Talep')))
              .dy,
        ),
      );
      expect(
        tester.getBottomLeft(strip).dy,
        lessThan(
          tester
              .getTopLeft(find.byKey(const ValueKey('stat-Onay Bekleyen')))
              .dy,
        ),
      );
      final row = find.descendant(of: strip, matching: find.byType(Scrollable));
      final position = tester.state<ScrollableState>(row).position;
      await tester.drag(strip, const Offset(-270, 0));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      final lastItem = find.byKey(ValueKey('in-progress-${samples.last.id}'));
      await tester.scrollUntilVisible(lastItem, 180, scrollable: row);
      await tester.ensureVisible(lastItem);
      await tester.pumpAndSettle();
      await tester.tap(lastItem);
      await tester.pumpAndSettle();
      expect(find.text('Talep Detayı'), findsOneWidget);
      expect(find.text(samples.last.title), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tümünü Gör'));
      await tester.pumpAndSettle();
      expect(find.text('3 talep'), findsOneWidget);
      expect(store.start('demo-infrastructure-1'), isTrue);
      expect(store.assign('demo-funeral-1', 'Cenaze Hizmetleri'), isTrue);
      expect(store.start('demo-funeral-1'), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('5 talep'), findsOneWidget);
      expect(find.text('Kırık kaldırım taşı'), findsNothing);
      final funeral = find.widgetWithText(ChoiceChip, 'Cenaze');
      await tester.ensureVisible(funeral);
      await tester.tap(funeral);
      await tester.pumpAndSettle();
      expect(find.text('1 talep'), findsOneWidget);
      expect(find.text('Cenaze ve defin hizmeti'), findsOneWidget);
      expect(
        store.submitForApproval('demo-funeral-1', 'Çalışma tamamlandı'),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('0 talep'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('İşlemde (4)'), findsOneWidget);
    },
  );

  testWidgets('Kısa ekranda büyük yazıda da son işlemlere yer kalır', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: ManagerOperationsScreen(onLogout: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.takeException(),
      isNull,
      reason: 'Büyük yazıda taşma olmamalı',
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('recent-activity-list'))).height,
      greaterThan(45),
      reason: 'Büyük yazıda son işlemlere de alan ayrılmalı',
    );
    expect(OperationsStore.instance.start('demo-infrastructure-1'), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('in-progress-strip')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(const ValueKey('recent-activity-list'))).height,
      greaterThan(45),
    );
  });

  testWidgets(
    'Cenaze talebinde seçilen hizmetler ve iletişim alanları yer alır',
    (tester) async {
      await launch(tester);
      await openTicket(tester, 'Cenaze ve defin hizmeti');
      expect(find.text('Örnek kişi'), findsOneWidget);
      expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Örnek başvuran'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Örnek başvuran'), findsOneWidget);
    },
  );

  testWidgets('Yönetici saha notunu görür ve tamamlanmayı onaylar', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    expect(store.start('demo-infrastructure-1'), isTrue);
    expect(
      store.submitForApproval('demo-infrastructure-1', 'Örnek ekip notu'),
      isTrue,
    );
    await launch(tester);
    await openTicket(tester, 'Sokak lambası çalışmıyor');
    await tester.scrollUntilVisible(
      find.text('Örnek ekip notu'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Örnek ekip notu'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Tamamlanmayı Onayla'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tamamlanmayı Onayla'));
    await tester.pumpAndSettle();
    expect(
      store.tickets.firstWhere((t) => t.id == 'demo-infrastructure-1').status,
      OperationStatus.completed,
    );
  });

  testWidgets('Vatandaş arıza ayrıntısındaki kaydedilen alanlar görünür', (
    tester,
  ) async {
    addTearDown(clearInfrastructureRequests);
    addInfrastructureRequest(
      InfrastructureRequest(
        category: 'Yol & Kaldırım',
        address: 'Deneme adresi 17',
        note: 'Deneme arıza açıklaması',
        previousReportTitle: 'Deneme önceki bildirim',
        createdAt: DateTime.now(),
      ),
    );
    await launch(tester);
    final firstActivity = find.byKey(const ValueKey('activity-0'));
    await tester.scrollUntilVisible(
      firstActivity,
      180,
      scrollable: recentScrollable(),
    );
    await tester.tap(firstActivity);
    await tester.pumpAndSettle();
    expect(find.text('Yol & Kaldırım bildirimi'), findsOneWidget);
    expect(find.text('Deneme adresi 17'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Deneme arıza açıklaması'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Deneme arıza açıklaması'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Deneme önceki bildirim'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Deneme önceki bildirim'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bu kayıtta fotoğraf verisi tutulmuyor.'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bu kayıtta fotoğraf verisi tutulmuyor.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bu kayıtta koordinat verisi tutulmuyor.'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Bu kayıtta koordinat verisi tutulmuyor.'),
      findsOneWidget,
    );
  });

  testWidgets('Vatandaş cenaze talebinin form alanları ayrıntıda görünür', (
    tester,
  ) async {
    addTearDown(clearFuneralRequests);
    addFuneralRequest(
      FuneralRequest(
        id: 'CEN-TEST',
        deceasedName: 'Deneme kişi',
        relationship: 'Kardeşi',
        locationType: 'Hastane',
        locationAddress: 'Deneme hastane adresi',
        services: const ['Cenaze nakil aracı', 'Taziye çadırı & sandalyesi'],
        applicantName: 'Deneme başvuran',
        phone: '00000000000',
        notes: 'Deneme oda ve zaman notu',
        tentAddress: 'Deneme çadır adresi',
        tentDetails: 'Deneme 30 sandalye',
        createdAt: DateTime.now(),
      ),
    );
    await launch(tester);
    final firstActivity = find.byKey(const ValueKey('activity-0'));
    await tester.scrollUntilVisible(
      firstActivity,
      180,
      scrollable: recentScrollable(),
    );
    await tester.tap(firstActivity);
    await tester.pumpAndSettle();
    for (final value in [
      'CEN-TEST',
      'Deneme hastane adresi',
      'Deneme oda ve zaman notu',
      'Deneme kişi',
      'Kardeşi',
      'Hastane',
      'Deneme çadır adresi',
      'Deneme 30 sandalye',
      'Deneme başvuran',
      '00000000000',
    ]) {
      await tester.scrollUntilVisible(
        find.text(value),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(value), findsOneWidget, reason: '$value eksik');
    }
    expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
    expect(find.textContaining('Taziye çadırı & sandalyesi'), findsOneWidget);
  });
}
