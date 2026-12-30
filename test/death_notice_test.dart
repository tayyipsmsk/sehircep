// Doğrulanan kriterler: AC-14.2, AC-14.4, AC-14.5, AC-14.7, AC-14.8

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/location_picker_screen.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/funeral/death_notice_form.dart';
import 'package:sehircep/screens/funeral/death_notice_plan.dart';
import 'package:sehircep/screens/funeral/death_notices_screen.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';

import 'support/fake_backend.dart';

/// Vatandaşın vefat bildirmesi; programı ve mezar yerini sonradan eklemesi.
void main() {
  tearDown(SessionStore.instance.signOut);

  final notices = FakeBackend.notices;
  final cemetery = testCemeteries[1];

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 1500),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  void signIn() => SessionStore.instance.signInCitizen(
    email: 'vatandas@demo.com',
    name: 'Ayşe Yılmaz',
  );

  DeathNotice own({int? day, LatLng? grave, DateTime? createdAt}) =>
      notices.seed(
        'Deneme Kişi',
        ownerId: 'citizen-vatandas@demo.com',
        day: day,
        graveLocation: grave,
        createdAt: createdAt,
      );

  Future<void> tapVisible(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tapVisible(tester, find.text(text));

  Future<void> enterName(WidgetTester tester) => tester.enterText(
    find.widgetWithText(TextFormField, 'Vefat edenin adı soyadı *'),
    'Örnek Kişi',
  );

  /// Yarın saat 13.00, ikindi, Merkez Camii, Karşıyaka Mezarlığı.
  Future<void> fillPlan(WidgetTester tester) async {
    await tapVisible(tester, find.byKey(const ValueKey('plan-day')));
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    if (tomorrow.day == 1) {
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('${tomorrow.day}').last);
    await tapText(tester, 'OK');
    await tapVisible(tester, find.byKey(const ValueKey('plan-time')));
    await tapText(tester, 'OK');
    await tapText(tester, 'İkindi');
    await tester.enterText(
      find.widgetWithText(TextField, 'Cami *'),
      'Merkez Camii',
    );
    await tapText(tester, cemetery.name);
  }

  test(
    'AC-14.5 Mezar yeri cenaze gününden itibaren ve mezarlıkta kaydedilir',
    () {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      expect(own().canSaveGrave(now), isFalse);
      expect(own(day: 1).canSaveGrave(now), isFalse);
      expect(own(day: 0).canSaveGrave(midnight), isTrue);
      expect(own(day: -3).canSaveGrave(now), isTrue);
      expect(cemetery.contains(const LatLng(40.0100, 32.7900)), isTrue);
      expect(cemetery.contains(testCemeteries[0].location), isFalse);
    },
  );

  group('Vefat Bildir', () {
    testWidgets(
      'AC-14.2 program belliyse önizlenir ve duyuru hemen yayımlanır',
      (tester) async {
        signIn();
        await show(
          tester,
          const CitizenHomeScreen(),
          size: const Size(360, 800),
        );
        await tester.tap(find.byTooltip('Menüyü aç'));
        await tester.pumpAndSettle();
        await tapText(tester, 'Cenaze Hizmetleri');
        expect(find.byType(FuneralServicesScreen), findsOneWidget);
        await tapText(tester, 'Vefat Bildir');

        // Ad ve programın belli olup olmadığı girilmeden ilerlenemez.
        await tapText(tester, 'Devam Et');
        expect(find.text('Ad ve soyadı girin.'), findsOneWidget);
        expect(find.text('Lütfen bir seçim yapın.'), findsOneWidget);
        await enterName(tester);
        await tapText(tester, 'Belli');
        await tapText(tester, 'Devam Et');
        expect(find.text('Gün ve saati seçin.'), findsOneWidget);
        expect(find.text('Mezarlığı seçin.'), findsOneWidget);
        await fillPlan(tester);
        await tester.enterText(
          find.widgetWithText(TextField, 'Taziye adresi (isteğe bağlı)'),
          'Örnek Sok. No: 5',
        );
        await tapText(tester, 'Devam Et');

        // Önizleme, duyuruda görünecek bilgileri gösterir.
        expect(find.text('Duyurunuz böyle görünecek'), findsOneWidget);
        expect(find.text('Örnek Kişi'), findsOneWidget);
        expect(find.text('İkindi namazı · Merkez Camii'), findsOneWidget);
        expect(find.text('Örnek Sok. No: 5'), findsOneWidget);
        expect(find.text('Paylaş'), findsNothing);
        expect(notices.notices, isEmpty);

        // Geri dönünce girilenler durur.
        await tester.tap(find.byTooltip('Geri'));
        await tester.pumpAndSettle();
        expect(find.text('Merkez Camii'), findsOneWidget);
        await tapText(tester, 'Devam Et');

        // Bağlantı yoksa form kapanmaz, girilenler kaybolmaz.
        notices.failNext = const AppFailure('İnternet yok.');
        await tapText(tester, 'Duyuruyu Yayımla');
        expect(find.text('İnternet yok.'), findsOneWidget);
        expect(notices.notices, isEmpty);
        await tapText(tester, 'Duyuruyu Yayımla');
        expect(find.text('Duyurunuz yayımlandı'), findsOneWidget);
        final notice = notices.notices.single;
        expect(notice.ownerId, SessionStore.instance.user!.id);
        expect(notice.plan!.prayer, 'İkindi');
        expect(notice.plan!.cemetery.id, cemetery.id);
        expect(notice.condolence, 'Örnek Sok. No: 5');
        expect(notice.stage, NoticeStage.announced);

        await tapText(tester, 'Duyurumu Aç');
        expect(find.byType(DeathNoticeDetailScreen), findsOneWidget);
        expect(find.text('Duyuru Yayında'), findsOneWidget);
      },
    );

    testWidgets('AC-14.2 program belli değilken de yayımlanır', (tester) async {
      signIn();
      await show(tester, const DeathNoticeFormScreen());
      await enterName(tester);
      await tapText(tester, 'Henüz değil');
      expect(find.text('Cami *'), findsNothing);
      expect(find.textContaining('programı siz eklersiniz'), findsOneWidget);
      await tapText(tester, 'Devam Et');
      expect(find.text('Program bekleniyor'), findsOneWidget);
      await tapText(tester, 'Duyuruyu Yayımla');
      expect(find.textContaining('programı ekleyin'), findsOneWidget);
      await tapText(tester, 'Tamam');
      expect(notices.notices.single.plan, isNull);
      expect(notices.notices.single.stage, NoticeStage.planPending);
    });

    testWidgets('AC-14.2 ad boşsa, alan ekran dışında kalsa da ilerlenmez', (
      tester,
    ) async {
      signIn();
      await show(
        tester,
        const DeathNoticeFormScreen(),
        size: const Size(320, 480),
      );
      await tapText(tester, 'Belli');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Devam Et'));
      await tester.pumpAndSettle();
      expect(find.text('Duyurunuz böyle görünecek'), findsNothing);
      expect(find.text('Ad ve soyadı girin.'), findsOneWidget);
    });
  });

  group('Vatandaşın duyurusu', () {
    testWidgets('AC-14.4 program belli olunca vatandaş tarafından eklenir', (
      tester,
    ) async {
      signIn();
      own();
      await show(tester, const MyRequestsScreen(initialTab: 1));
      expect(find.text('Program Bekleniyor'), findsOneWidget);
      await tapText(tester, 'Deneme Kişi');
      expect(find.textContaining('Henüz belli değil'), findsOneWidget);
      expect(find.text('Mezar Yerini Kaydet'), findsNothing);

      await tapText(tester, 'Programı Ekle');
      await tapText(tester, 'Kaydet');
      expect(
        find.text('Programdaki eksik bilgileri tamamlayın.'),
        findsOneWidget,
      );
      expect(find.text('Cami adını girin.'), findsOneWidget);
      await fillPlan(tester);
      notices.failNext = const AppFailure('İnternet yok.');
      await tapText(tester, 'Kaydet');
      expect(find.text('İnternet yok.'), findsOneWidget);
      await tapText(tester, 'Kaydet');
      expect(find.byType(DeathNoticePlanScreen), findsNothing);
      expect(find.text('Duyuru Yayında'), findsOneWidget);
      expect(find.text('İkindi namazı · Merkez Camii'), findsOneWidget);
      expect(notices.notices.single.plan!.mosque, 'Merkez Camii');
    });

    testWidgets('AC-14.4 program değiştirilirken önceki bilgiler dolu gelir', (
      tester,
    ) async {
      signIn();
      own(day: 1);
      await show(
        tester,
        const DeathNoticeDetailScreen(noticeId: 'Deneme Kişi'),
      );
      await tapText(tester, 'Mezarlığa Yol Tarifi');
      expect(FakeBackend.directions.opened, [cemetery.location]);
      await tapText(tester, 'Düzenle');
      expect(find.text('Programı Düzenle'), findsOneWidget);
      expect(find.text('13.00'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Cami *'),
        'Yeni Cami',
      );
      await tapText(tester, 'Kaydet');
      expect(notices.notices.single.plan!.mosque, 'Yeni Cami');
      expect(notices.notices.single.plan!.prayer, 'Öğle');
    });

    testWidgets('AC-14.4 geçen günün programı sonradan kaydedilebilir', (
      tester,
    ) async {
      signIn();
      final notice = own(
        day: -1,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      );
      await show(tester, DeathNoticePlanScreen(notice: notice));
      await tapText(tester, 'Kaydet');
      expect(find.text('Geçmiş bir saat seçtiniz.'), findsNothing);
      expect(find.byType(DeathNoticePlanScreen), findsNothing);
    });

    testWidgets('AC-14.4 mezar yeri haritada işaretlenir ve aranabilir', (
      tester,
    ) async {
      signIn();
      own(day: 0);
      await show(
        tester,
        const DeathNoticeDetailScreen(noticeId: 'Deneme Kişi'),
      );
      await tapText(tester, 'Mezar Yerini Kaydet');
      expect(find.byType(LocationPickerScreen), findsOneWidget);
      expect(find.text('Mezar Yerini İşaretleyin'), findsOneWidget);
      expect(find.textContaining('Mezarın başındaysanız'), findsOneWidget);

      // Harita oynatılmadan mezarlığın orta noktası kaydedilmez.
      await tapText(tester, 'Mezar Yerini Kaydet');
      expect(find.textContaining('orta noktası'), findsOneWidget);
      expect(notices.notices.single.graveLocation, isNull);

      // Mezarlığın dışındaki bir yer kabul edilmez, ekran açık kalır.
      await tester.tap(find.byTooltip('Konumuma git'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Mezar Yerini Kaydet');
      expect(
        find.textContaining('Karşıyaka Mezarlığı dışında'),
        findsOneWidget,
      );
      expect(notices.notices.single.graveLocation, isNull);

      const grave = LatLng(40.0012, 32.7881);
      FakeBackend.location.point = grave;
      await tester.tap(find.byTooltip('Konumuma git'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Mezar Yerini Kaydet');
      expect(find.text('Mezar yeri kaydedildi.'), findsOneWidget);
      expect(find.text('Mezar Yeri Kayıtlı'), findsOneWidget);
      expect(find.text('Mezar Yerini Kaydet'), findsNothing);
      expect(find.text('Düzenle'), findsNothing);
      await tapText(tester, 'Mezara Yol Tarifi');
      expect(FakeBackend.directions.opened, [grave]);
      final found = await FakeBackend.cemeteries.searchGraves('deneme kişi');
      expect(found.single.location, grave);

      // Yanlış işaretlenen yer düzeltilebilir.
      const better = LatLng(40.0015, 32.7890);
      FakeBackend.location.point = better;
      await tapText(tester, 'Düzelt');
      await tester.tap(find.byTooltip('Konumuma git'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Mezar Yerini Kaydet');
      expect(notices.notices.single.graveLocation, better);
    });

    testWidgets('AC-14.4 mezar yeri cenaze gününden önce kaydedilemez', (
      tester,
    ) async {
      signIn();
      own(day: 1);
      await show(
        tester,
        const DeathNoticeDetailScreen(noticeId: 'Deneme Kişi'),
      );
      expect(find.text('Mezar Yerini Kaydet'), findsNothing);
      expect(find.textContaining('günü burada açılır'), findsOneWidget);
      await tapText(tester, 'Duyuruyu Paylaş');
      expect(FakeBackend.share.shared.single, contains('Merkez Camii'));
    });

    testWidgets('AC-14.4 onaylanınca mezar kaydıyla birlikte kaldırılır', (
      tester,
    ) async {
      signIn();
      own(day: -1);
      await notices.saveGrave('Deneme Kişi', cemetery.location);
      await show(tester, const MyRequestsScreen(initialTab: 1));
      await tapText(tester, 'Deneme Kişi');
      await tapText(tester, 'Duyuruyu Kaldır');
      expect(find.textContaining('mezar yeri kaydı silinir'), findsOneWidget);
      await tapText(tester, 'Vazgeç');
      expect(notices.notices, hasLength(1));

      notices.failNext = const AppFailure('İnternet yok.');
      await tapText(tester, 'Duyuruyu Kaldır');
      await tapText(tester, 'Kaldır');
      expect(find.text('İnternet yok.'), findsOneWidget);
      expect(find.byType(DeathNoticeDetailScreen), findsOneWidget);

      await tapText(tester, 'Duyuruyu Kaldır');
      await tapText(tester, 'Kaldır');
      expect(find.text('Cenaze duyurusu kaldırıldı.'), findsOneWidget);
      expect(find.text('Henüz vefat bildiriminiz yok'), findsOneWidget);
      expect(await FakeBackend.cemeteries.searchGraves('deneme kişi'), isEmpty);
    });

    testWidgets('AC-14.4 okunamazsa hata ve tekrar deneme çıkar', (
      tester,
    ) async {
      signIn();
      notices.streamFailure = const AppFailure('İnternet yok.');
      await show(tester, const MyRequestsScreen(initialTab: 1));
      expect(find.text('İnternet yok.'), findsOneWidget);
      notices.streamFailure = null;
      await tapText(tester, 'Tekrar dene');
      expect(find.text('Henüz vefat bildiriminiz yok'), findsOneWidget);
      await show(tester, const DeathNoticeDetailScreen(noticeId: 'yok'));
      expect(find.text('Bildirim bulunamadı'), findsOneWidget);
    });

    testWidgets('AC-14.4 mezarlıklar yüklenemezse tekrar denenir', (
      tester,
    ) async {
      signIn();
      FakeBackend.cemeteries.failure = const AppFailure('İnternet yok.');
      await show(tester, DeathNoticePlanScreen(notice: own()));
      expect(find.text('İnternet yok.'), findsOneWidget);
      FakeBackend.cemeteries.failure = null;
      await tapText(tester, 'Tekrar dene');
      expect(find.text(cemetery.name), findsOneWidget);
    });

    for (final (who, start) in [
      ('misafir', () {}),
      ('başka vatandaş', signIn),
    ]) {
      testWidgets('AC-14.4 $who duyuruyu yalnızca okur ve paylaşır', (
        tester,
      ) async {
        start();
        for (final day in [null, 0, 1]) {
          final notice = notices.seed(
            'Yakını Olmayan $day',
            day: day,
            ownerId: 'baska-kisi',
          );
          await show(
            tester,
            DeathNoticeDetailScreen(key: UniqueKey(), noticeId: notice.id),
          );
          expect(find.text('Cenaze Duyurusu'), findsOneWidget);
          expect(find.text(notice.name), findsOneWidget);
          expect(
            find.text('Bu duyuruyu vefat edenin yakınları yayımladı.'),
            findsOneWidget,
          );
          expect(find.text('Duyuruyu Paylaş'), findsOneWidget);
          for (final action in [
            'Programı Ekle',
            'Düzenle',
            'Mezar Yerini Kaydet',
            'Düzelt',
            'Süreç Takibi',
            'Duyuruyu Kaldır',
          ]) {
            expect(find.text(action), findsNothing, reason: action);
          }
          expect(
            find.text('Henüz belli değil. Belli olunca burada yazacak.'),
            day == null ? findsOneWidget : findsNothing,
          );
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  group('Bildirdiğim Vefatlar', () {
    testWidgets('AC-14.7 Cenaze Hizmetleri ekranından açılıp program eklenir', (
      tester,
    ) async {
      signIn();
      own();
      notices.seed('Başka Kişi');
      await show(tester, const FuneralServicesScreen());
      expect(find.text('Bildirdiğim Vefatlar'), findsOneWidget);
      expect(find.text('Program Bekleniyor'), findsOneWidget);
      expect(find.text('Başka Kişi'), findsNothing);
      // En altta durur; duyurusu olana nasıl ilerlediği ayrıca anlatılmaz.
      expect(
        tester.getTopLeft(find.text('Bildirdiğim Vefatlar')).dy,
        greaterThan(tester.getTopLeft(find.text('Mezar Yeri Bul')).dy),
      );
      expect(find.textContaining('nasıl ilerler?'), findsNothing);
      await tapText(tester, 'Deneme Kişi');
      await tapText(tester, 'Programı Ekle');
      await fillPlan(tester);
      await tapText(tester, 'Kaydet');
      expect(notices.notices.first.plan, isNotNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Duyuru Yayında'), findsOneWidget);
      expect(find.textContaining('gününden itibaren'), findsOneWidget);
    });

    testWidgets(
      'AC-14.7 eklenecek bilgisi olanlar önce, en fazla üç duyuru görünür',
      (tester) async {
        signIn();
        final now = DateTime.now();
        for (final (i, name) in ['Bir', 'İki', 'Üç', 'Dört'].indexed) {
          notices.seed(
            name,
            ownerId: 'citizen-vatandas@demo.com',
            day: -1,
            graveLocation: name == 'Bir' ? cemetery.location : null,
            createdAt: now.subtract(Duration(hours: i)),
          );
        }
        await show(tester, const FuneralServicesScreen());
        expect(find.text('Bir'), findsNothing);
        expect(
          find.text('Mezar yerini haritada işaretleyin.'),
          findsNWidgets(3),
        );
        await tapText(tester, 'Tümü (4)');
        expect(find.byType(MyRequestsScreen), findsOneWidget);
        expect(find.text('Bir'), findsOneWidget);
      },
    );

    testWidgets(
      'AC-14.7 duyurusu olmayan ve misafir görmez, okunamazsa hata çıkar',
      (tester) async {
        notices.seed('Başka Kişi');
        await show(tester, const FuneralServicesScreen());
        expect(find.text('Bildirdiğim Vefatlar'), findsNothing);
        signIn();
        await tester.pumpAndSettle();
        expect(find.text('Bildirdiğim Vefatlar'), findsNothing);
        expect(find.textContaining('nasıl ilerler?'), findsOneWidget);
        SessionStore.instance.signOut();
        await tester.pumpAndSettle();
        notices.streamFailure = const AppFailure('İnternet yok.');
        signIn();
        await tester.pumpAndSettle();
        expect(find.text('İnternet yok.'), findsOneWidget);
        expect(find.text('Vefat Bildir'), findsOneWidget);
      },
    );

    testWidgets(
      'AC-14.7 Cenaze Duyuruları listesinde yalnızca kendi duyurusu güncellenir',
      (tester) async {
        signIn();
        own(day: 0);
        notices.seed('Başka Kişi', day: 0);
        await show(tester, const DeathNoticesScreen());
        expect(find.text('Başka Kişi'), findsOneWidget);
        await tapText(tester, 'Güncelle');
        expect(find.byType(DeathNoticeDetailScreen), findsOneWidget);
        expect(find.text('Mezar Yerini Kaydet'), findsOneWidget);
      },
    );
  });

  testWidgets('AC-14.8 Ekranlar küçük ekranda ve büyük yazıda taşmaz', (
    tester,
  ) async {
    signIn();
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final pending = notices.seed(
      'Uzun Adlı Bekleyen Bir Örnek Kişi',
      ownerId: 'citizen-vatandas@demo.com',
    );
    own(day: 1);
    notices
      ..seed('Mezar Yeri Bekleyen Kişi', day: 0)
      ..seed('Mezarlı', day: -1, graveLocation: cemetery.location);
    for (final screen in [
      const FuneralServicesScreen(),
      const DeathNoticesScreen(),
      const DeathNoticeFormScreen(),
      DeathNoticePlanScreen(notice: pending),
      for (final notice in notices.notices)
        DeathNoticeDetailScreen(noticeId: notice.id),
    ]) {
      await show(tester, screen, size: const Size(320, 568));
      expect(tester.takeException(), isNull, reason: '$screen');
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$screen (aşağıda)');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
