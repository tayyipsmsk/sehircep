import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/field/field_team_panel.dart';
import 'package:sehircep/services/photo_service.dart';

import 'support/fake_backend.dart';

void main() {
  setUp(() {
    OperationsStore.instance.reset();
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
  });

  AppUser fen() => OrganizationStore.instance.userByEmail('usta@demo.com')!;
  AppUser elektrik() =>
      OrganizationStore.instance.userByEmail('elektrik.usta@demo.com')!;

  /// Birimi belirtilmemiş saha görevlisi tüm ekiplerin görevlerini görür.
  const allTeams = AppUser(
    id: 'test-field',
    name: 'Saha Görevlisi',
    email: 'saha@test.local',
    role: UserRole.fieldTeam,
  );

  Future<List<BuildContext>> launch(
    WidgetTester tester, {
    AppUser? user,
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
        home: FieldTeamPanel(user: user ?? fen(), onLogout: loggedOut.add),
      ),
    );
    await tester.pumpAndSettle();
    return loggedOut;
  }

  OperationStatus statusOf(String id) =>
      OperationsStore.instance.ticketById(id)!.status;

  Finder inFocus(String text) => find.descendant(
    of: find.byKey(const ValueKey('field-current')),
    matching: find.text(text),
  );

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Saha görevlisi adıyla selamlanır, şu anki görevi öne çıkar', (
    tester,
  ) async {
    await launch(tester);
    expect(find.textContaining(', Emre'), findsOneWidget);
    expect(find.text('Fen İşleri'), findsOneWidget);
    expect(find.text('Ekibiniz'), findsOneWidget);
    expect(find.text(AppBrand.appName), findsOneWidget);
    expect(find.text('Personel'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('staff-role-title')),
        matching: find.text('Saha Ekibi'),
      ),
      findsOneWidget,
    );
    expect(inFocus('Şu anki göreviniz'), findsOneWidget);
    expect(inFocus('Kaldırım onarımı'), findsOneWidget);
    expect(inFocus('Güneş Mahallesi, Okul Caddesi'), findsOneWidget);
    await tester.tap(find.text('Göreve Devam Et'));
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    expect(find.text('Yönetici Onayına Gönder'), findsOneWidget);
  });

  testWidgets('Son işlemler görevlerine bağlıdır ve yenisi en üste gelir', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    await launch(tester, user: allTeams);
    final feed = find.byKey(const ValueKey('field-recent'));
    Finder inFeed(String text) =>
        find.descendant(of: feed, matching: find.text(text));
    await tester.tap(inFeed('Saha çalışması başlatıldı').first);
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    expect(find.text('Yağmur ızgarası temizliği'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(await store.start('demo-infrastructure-1'), isNull);
    expect(store.activities.first.ticketId, 'demo-infrastructure-1');
    expect(store.activities.first.label, 'Saha çalışması başlatıldı');
  });

  testWidgets('Sıradaki görev başlatılır ve not ile yönetici onayına gider', (
    tester,
  ) async {
    await launch(tester, user: elektrik());
    expect(inFocus('Sıradaki göreviniz'), findsOneWidget);
    expect(inFocus('Sokak lambası çalışmıyor'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsOneWidget,
    );
    await tester.tap(find.text('Görevi İncele'));
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    await tester.tap(find.text('Görevi Başlat'));
    await tester.pumpAndSettle();
    expect(statusOf('demo-infrastructure-1'), OperationStatus.inProgress);
    expect(find.text('Görev başlatıldı. Kolay gelsin!'), findsOneWidget);

    await tester.tap(find.text('Yönetici Onayına Gönder'));
    await tester.pumpAndSettle();
    expect(
      find.text('Lütfen yapılan iş için kısa bir not ekleyin.'),
      findsOneWidget,
    );
    expect(statusOf('demo-infrastructure-1'), OperationStatus.inProgress);

    final note = find.byKey(const ValueKey('field-work-note'));
    await scrollTo(tester, note);
    await tester.enterText(note, 'Lamba ve sigorta değiştirildi.');
    await tester.tap(find.text('Yönetici Onayına Gönder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gönder'));
    await tester.pumpAndSettle();
    expect(statusOf('demo-infrastructure-1'), OperationStatus.awaitingApproval);
    expect(find.text('Görev yönetici onayına gönderildi.'), findsOneWidget);
    expect(find.text('Yönetici onayı bekleniyor.'), findsOneWidget);
    expect(find.text('Yönetici Onayına Gönder'), findsNothing);
    expect(
      OperationsStore.instance.ticketById('demo-infrastructure-1')!.staffNote,
      'Lamba ve sigorta değiştirildi.',
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(inFocus('Bekleyen göreviniz yok'), findsOneWidget);
  });

  testWidgets('Çalışma sonrası fotoğraf eklenip notla birlikte gönderilir', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Göreve Devam Et'));
    await tester.pumpAndSettle();
    final add = find.byKey(const ValueKey('field-add-photo'));
    await scrollTo(tester, add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğraf çek'));
    await tester.pumpAndSettle();
    expect(FakeBackend.photoPicker.picked, [PhotoSource.camera]);
    expect(find.text('Çalışma sonrası fotoğraf eklendi'), findsOneWidget);
    final note = find.byKey(const ValueKey('field-work-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, 'Taşlar yenilendi.');
    await tester.tap(find.text('Yönetici Onayına Gönder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gönder'));
    await tester.pumpAndSettle();
    expect(statusOf('demo-pavement'), OperationStatus.awaitingApproval);
    expect(FakeBackend.reports.byId('demo-pavement').hasAfterPhoto, isTrue);
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 900),
      3000,
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Sonrası'));
    expect(find.text('Öncesi'), findsOneWidget);
  });

  testWidgets('Bağlantı hatasında panel uyarı ve tekrar deneme gösterir', (
    tester,
  ) async {
    FakeBackend.reports.streamFailure = const AppFailure('İnternet yok.');
    OperationsStore.instance.connect(fen());
    await launch(tester);
    expect(find.text('İnternet yok.'), findsOneWidget);
    FakeBackend.reports.streamFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet yok.'), findsNothing);
    expect(inFocus('Kaldırım onarımı'), findsOneWidget);
  });

  testWidgets('Geri gönderilen görevde yöneticinin notu öne çıkar', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    expect(await store.start('demo-infrastructure-1'), isNull);
    expect(
      await store.submitForApproval(
        'demo-infrastructure-1',
        'Lamba değiştirildi.',
      ),
      isNull,
    );
    expect(
      await store.returnForWork(
        'demo-infrastructure-1',
        'Direk numarasını da yazın.',
      ),
      isNull,
    );
    await launch(tester, user: elektrik());
    expect(inFocus('Sıradaki göreviniz'), findsOneWidget);
    expect(inFocus('Yönetici düzeltme istedi'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('field-current')));
    await tester.pumpAndSettle();
    final notice = find.byKey(const ValueKey('field-return-note'));
    expect(
      find.descendant(
        of: notice,
        matching: find.text('Direk numarasını da yazın.'),
      ),
      findsOneWidget,
    );
    await scrollTo(tester, find.text('Çalışma notunuz'));
    expect(find.text('Lamba değiştirildi.'), findsOneWidget);
    expect(find.text('Görevi Başlat'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Görevlerim'));
    await tester.pumpAndSettle();
    expect(find.text('Düzeltme istendi'), findsOneWidget);
  });

  testWidgets('Görev durumu şeridi grupları doğru sayar ve listeyi açar', (
    tester,
  ) async {
    final store = OperationsStore.instance;
    await launch(tester);
    Finder count(String group, String value) => find.descendant(
      of: find.byKey(ValueKey('field-group-$group')),
      matching: find.text(value),
    );
    expect(count('active', '1'), findsOneWidget);
    expect(count('approval', '0'), findsOneWidget);
    expect(count('done', '0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('field-group-approval')));
    await tester.pumpAndSettle();
    expect(find.text('Onay Bekleyen Görevler'), findsOneWidget);
    expect(find.text('Bu grupta görev yok'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(
      await store.submitForApproval('demo-pavement', 'Onarım yapıldı.'),
      isNull,
    );
    await tester.pumpAndSettle();
    expect(find.text('Kaldırım onarımı'), findsOneWidget);
    expect(await store.approve('demo-pavement'), isNull);
    await tester.pumpAndSettle();
    expect(find.text('Bu grupta görev yok'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(count('done', '1'), findsOneWidget);
    expect(inFocus('Bekleyen göreviniz yok'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('field-group-done')));
    await tester.pumpAndSettle();
    expect(find.text('Tamamlanan Görevler'), findsOneWidget);
    await tester.tap(find.text('Kaldırım onarımı'));
    await tester.pumpAndSettle();
    expect(
      find.text('Görev tamamlandı ve yönetici tarafından onaylandı.'),
      findsOneWidget,
    );
    expect(find.text('Görevi Başlat'), findsNothing);
  });

  testWidgets('Görevlerim sekmesi gruplar, arar ve boş durumu gösterir', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Görevlerim'));
    await tester.pumpAndSettle();
    expect(find.text('Fen İşleri ekibine atanan görevler'), findsOneWidget);
    expect(find.text('Aktif (1)'), findsOneWidget);
    expect(find.text('Onayda (0)'), findsOneWidget);
    expect(find.text('Tamamlanan (0)'), findsOneWidget);
    expect(find.text('1 görev'), findsOneWidget);
    expect(find.text('Sokak lambası çalışmıyor'), findsNothing);

    await tester.enterText(find.byType(TextField), 'KALDIRIM');
    await tester.pumpAndSettle();
    expect(find.text('Kaldırım onarımı'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'bulunmayan görev');
    await tester.pumpAndSettle();
    expect(find.text('Görev bulunamadı'), findsOneWidget);
    await tester.tap(find.byTooltip('Aramayı temizle'));
    await tester.pumpAndSettle();
    expect(find.text('1 görev'), findsOneWidget);

    final doneChip = find.byKey(const ValueKey('field-chip-done'));
    await tester.ensureVisible(doneChip);
    await tester.pumpAndSettle();
    await tester.tap(doneChip);
    await tester.pumpAndSettle();
    expect(find.text('Bu grupta görev yok'), findsOneWidget);
    expect(find.text('Onaylanan görevler burada listelenir.'), findsOneWidget);
  });

  testWidgets('Son işlemlerden görev açılır, Tüm Görevler sekmeye gider', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byKey(const ValueKey('field-activity-0')));
    await tester.pumpAndSettle();
    expect(find.text('Görev Detayı'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tüm Görevler'));
    await tester.pumpAndSettle();
    expect(find.text('Görev, kategori veya adres ara'), findsOneWidget);
  });

  testWidgets('Atanan cenaze görevi hizmetleri ve iletişimi gösterir', (
    tester,
  ) async {
    expect(
      await OperationsStore.instance.assign(
        'demo-funeral-1',
        'Cenaze Hizmetleri',
      ),
      isNull,
    );
    await launch(
      tester,
      user: const AppUser(
        id: 'test-funeral',
        name: 'Kemal B.',
        email: 'cenaze@test.local',
        role: UserRole.fieldTeam,
        department: 'Cenaze Hizmetleri',
      ),
    );
    expect(inFocus('Cenaze ve defin hizmeti'), findsOneWidget);
    await tester.tap(find.text('Görevlerim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cenaze ve defin hizmeti'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Talep edilen hizmetler'));
    expect(find.textContaining('Cenaze nakil aracı'), findsOneWidget);
    await scrollTo(tester, find.text('Başvuran'));
    expect(find.text('Örnek başvuran'), findsOneWidget);
  });

  testWidgets('Hesabım sekmesi saha yetkilerini gösterir ve çıkış yapar', (
    tester,
  ) async {
    final loggedOut = await launch(tester);
    await tester.tap(find.byTooltip('Hesabım'));
    await tester.pumpAndSettle();
    expect(find.text('Emre K.'), findsOneWidget);
    expect(find.text('Saha Ekibi · Fen İşleri'), findsOneWidget);
    expect(find.text('Görevi başlatma / onaya gönderme'), findsOneWidget);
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
  });

  testWidgets(
    'Son işlemler normal ekranda kendi alanında, kısada sayfayla kayar',
    (tester) async {
      expect(
        await OperationsStore.instance.start('demo-infrastructure-1'),
        isNull,
      );
      await launch(tester, user: allTeams);
      final feed = find.byKey(const ValueKey('field-recent'));
      expect(tester.widget<ListView>(feed).semanticChildCount, 5);
      final position = tester
          .state<ScrollableState>(
            find.descendant(of: feed, matching: find.byType(Scrollable)),
          )
          .position;
      final heading = tester.getTopLeft(find.text('Son İşlemler'));
      await tester.drag(feed, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      expect(tester.getTopLeft(find.text('Son İşlemler')), heading);

      await launch(tester, user: allTeams, size: const Size(320, 568));
      final page = find.byKey(const ValueKey('field-home-scroll'));
      expect(page, findsOneWidget);
      expect(feed, findsNothing);
      final pagePosition = tester
          .state<ScrollableState>(
            find.descendant(of: page, matching: find.byType(Scrollable)).first,
          )
          .position;
      await tester.drag(page, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(pagePosition.pixels, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Panel ve görev detayı küçük ekranda ve büyük yazıda taşmaz', (
    tester,
  ) async {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 1.3),
      (const Size(360, 640), 1.0),
      (const Size(390, 844), 1.3),
      (const Size(402, 874), 1.0),
    ]) {
      final reason = '$size × $scale';
      await launch(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull, reason: reason);
      expect(find.textContaining(', Emre'), findsOneWidget, reason: reason);
      await tester.tap(find.byKey(const ValueKey('field-current')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$reason detay');
      expect(find.text('Yönetici Onayına Gönder'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
