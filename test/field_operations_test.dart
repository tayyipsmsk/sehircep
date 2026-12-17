import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/screens/field/field_operations_screen.dart';
import 'package:kentbag/providers/operations_store.dart';

void main() {
  setUp(() => OperationsStore.instance.reset());

  testWidgets(
    'Saha örnekleri görevlerine bağlıdır ve yeni işlemin önüne geçmez',
    (tester) async {
      final store = OperationsStore.instance;
      const ids = ['demo-drain', 'demo-pavement', 'demo-park'];
      final examples = store.fieldActivities
          .where((e) => ids.contains(e.ticketId))
          .toList();
      expect(examples.map((e) => e.ticketId), orderedEquals(ids));
      expect(examples.every((e) => e.isSample), isTrue);
      expect(store.activities.where((e) => ids.contains(e.ticketId)), isEmpty);
      await tester.pumpWidget(
        MaterialApp(home: FieldOperationsScreen(onLogout: (_) {})),
      );
      final feed = find.byKey(const ValueKey('field-recent'));
      for (final example in examples) {
        final label = find.descendant(
          of: feed,
          matching: find.textContaining(example.label),
        );
        await tester.scrollUntilVisible(
          label,
          100,
          scrollable: find.descendant(
            of: feed,
            matching: find.byType(Scrollable),
          ),
        );
        await tester.ensureVisible(label);
        await tester.tap(label);
        await tester.pumpAndSettle();
        expect(find.text('Görev kodu: ${example.ticketId}'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(store.start('demo-infrastructure-1'), isTrue);
      expect(store.fieldActivities.first.label, 'Saha çalışması başlatıldı');
      store.reset();
      expect(
        store.fieldActivities.where((e) => ids.contains(e.ticketId)),
        hasLength(3),
      );
    },
  );

  Future<void> openGroup(WidgetTester tester, String group) async {
    final tile = find.byKey(ValueKey('field-group-$group'));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  testWidgets('Saha görevi başlatılır ve yöneticinin onayına gider', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: FieldOperationsScreen(onLogout: (_) {})),
    );
    expect(find.text('Saha Görevlisi'), findsOneWidget);
    await openGroup(tester, 'active');
    await tester.scrollUntilVisible(
      find.text('Sokak lambası çalışmıyor'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sokak lambası çalışmıyor'));
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Görevi Başlat'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Görevi Başlat'));
    await tester.pumpAndSettle();
    expect(
      OperationsStore.instance.tickets
          .firstWhere((t) => t.id == 'demo-infrastructure-1')
          .status,
      OperationStatus.inProgress,
    );
    await tester.scrollUntilVisible(
      find.text('Yapılan çalışma'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Arıza giderildi.');
    await tester.scrollUntilVisible(
      find.text('Yönetici Onayına Gönder'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yönetici Onayına Gönder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gönder'));
    await tester.pumpAndSettle();
    expect(
      OperationsStore.instance.tickets
          .firstWhere((t) => t.id == 'demo-infrastructure-1')
          .status,
      OperationStatus.awaitingApproval,
    );
    expect(find.text('Yönetici onayı bekleniyor.'), findsOneWidget);
  });

  testWidgets('Atanan cenaze görevi hizmetleri ve iletişimi gösterir', (
    tester,
  ) async {
    expect(
      OperationsStore.instance.assign('demo-funeral-1', 'Cenaze Hizmetleri'),
      isTrue,
    );
    await tester.pumpWidget(
      MaterialApp(home: FieldOperationsScreen(onLogout: (_) {})),
    );
    await openGroup(tester, 'active');
    await tester.scrollUntilVisible(
      find.text('Cenaze ve defin hizmeti'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze ve defin hizmeti'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Talep edilen hizmetler'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Talep edilen hizmetler'), findsOneWidget);
    expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('İletişim kişisi'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Örnek başvuran'), findsOneWidget);
  });

  testWidgets('Saha özeti görevleri doğru gruplar ve güncel işi öne çıkarır', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: FieldOperationsScreen(onLogout: (_) {})),
    );
    expect(find.text('Tümünü Gör'), findsNWidgets(3));
    final order = [
      'field-group-active',
      'field-group-approval',
      'field-group-done',
      'field-current',
      'field-recent',
    ].map((k) => tester.getTopLeft(find.byKey(ValueKey(k))).dy).toList();
    expect(order, orderedEquals([...order]..sort()));
    expect(store.start('demo-infrastructure-1'), isTrue);
    await tester.pumpAndSettle();
    final focus = find.byKey(const ValueKey('field-current'));
    expect(
      find.descendant(
        of: focus,
        matching: find.text('Sokak lambası çalışmıyor'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: focus, matching: find.text('Elektrik ve Aydınlatma')),
      findsOneWidget,
    );
    await tester.ensureVisible(focus);
    await tester.tap(focus);
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      store.submitForApproval('demo-infrastructure-1', 'Onarım yapıldı.'),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: focus,
        matching: find.text('Sokak lambası çalışmıyor'),
      ),
      findsNothing,
    );
    await openGroup(tester, 'approval');
    expect(find.text('Sokak lambası çalışmıyor'), findsOneWidget);
    expect(find.text('Kaldırım onarımı'), findsNothing);
    expect(store.approve('demo-infrastructure-1'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Bu durumda görev yok.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openGroup(tester, 'done');
    expect(find.text('Sokak lambası çalışmıyor'), findsOneWidget);
  });

  testWidgets('Küçük ekranda son beş saha işlemi kendi alanında kayar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = OperationsStore.instance;
    store.assign('demo-infrastructure-2', 'Fen İşleri');
    store.start('demo-infrastructure-2');
    store.submitForApproval('demo-infrastructure-2', 'Tamamlandı');
    store.approve('demo-infrastructure-2');
    store.start('demo-infrastructure-1');
    await tester.pumpWidget(
      MaterialApp(home: FieldOperationsScreen(onLogout: (_) {})),
    );
    final feed = find.byKey(const ValueKey('field-recent'));
    expect(tester.widget<ListView>(feed).semanticChildCount, 5);
    final scroll = tester
        .state<ScrollableState>(
          find.descendant(of: feed, matching: find.byType(Scrollable)),
        )
        .position;
    final before = tester.getTopLeft(find.text('Son İşlemler'));
    await tester.drag(feed, const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(scroll.pixels, greaterThan(0));
    expect(tester.getTopLeft(find.text('Son İşlemler')), before);
    expect(tester.takeException(), isNull);
  });
}
