// Doğrulanan kriterler: AC-14.1, AC-14.3, AC-14.6

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/funeral/death_notices_screen.dart';
import 'package:sehircep/screens/funeral/funeral_services.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/screens/funeral/grave_search_screen.dart';
import 'package:sehircep/widgets/city_map.dart';

import 'support/fake_backend.dart';

void main() {
  tearDown(SessionStore.instance.signOut);

  final notices = FakeBackend.notices;

  void usePhone(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(320, 740),
  }) async {
    usePhone(tester, size: size);
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AC-14.1 Cenaze ekranı üç hizmeti ve telefonla verilenleri gösterir',
    (tester) async {
      await show(
        tester,
        const FuneralServicesScreen(),
        size: const Size(320, 1400),
      );
      for (final text in [
        'Vefat Bildir',
        'Cenaze Duyuruları',
        'Mezar Yeri Bul',
        'Giriş gerekir',
        'Cenaze Hizmetleri Hattı',
        'Nakil aracı, taziye çadırı, masa ve sandalye için arayın.',
        'Vefat bildirimi nasıl ilerler?',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(tester.takeException(), isNull);

      // Hat en üsttedir.
      expect(
        tester.getTopLeft(find.byType(FuneralHotlineCard)).dy,
        lessThan(tester.getTopLeft(find.text('Vefat Bildir')).dy),
      );

      // Misafir de hattı arayabilir; arama ekranı numarayla açılır.
      await tester.tap(find.text(AppBrand.funeralHotline));
      await tester.pumpAndSettle();
      expect(FakeBackend.phone.dialed, [AppBrand.funeralHotline]);
      expect(find.byType(SnackBar), findsNothing);
      FakeBackend.phone.works = false;
      await tester.tap(find.text(AppBrand.funeralHotline));
      await tester.pumpAndSettle();
      expect(find.textContaining('Arama ekranı açılamadı'), findsOneWidget);
    },
  );

  testWidgets('AC-14.1 Misafir vefat bildirmek için giriş penceresini görür', (
    tester,
  ) async {
    await show(
      tester,
      const FuneralServicesScreen(),
      size: const Size(390, 844),
    );
    await tester.tap(find.text('Vefat Bildir'));
    await tester.pumpAndSettle();
    expect(find.text('Bu işlem için giriş yapın'), findsOneWidget);
    expect(find.text('Vefat Eden Kişi'), findsNothing);
  });

  group('Cenaze duyuruları', () {
    testWidgets(
      'AC-14.3 yaklaşan önce sıralanır, güne ve aramaya göre süzülür',
      (tester) async {
        for (final (name, day) in [
          ('Dünkü Kişi', -1),
          ('Yarınki Kişi', 1),
          ('Bugünkü Kişi', 0),
          ('Eski Kişi', -9),
          ('Bekleyen Kişi', null),
        ]) {
          notices.seed(name, day: day, condolence: 'Güven Mah.');
        }
        await show(
          tester,
          const DeathNoticesScreen(),
          size: const Size(320, 2600),
        );
        double top(String name) => tester.getTopLeft(find.text(name)).dy;
        expect(top('Bugünkü Kişi'), lessThan(top('Yarınki Kişi')));
        expect(top('Yarınki Kişi'), lessThan(top('Bekleyen Kişi')));
        expect(top('Bekleyen Kişi'), lessThan(top('Dünkü Kişi')));
        expect(find.text('Program bekleniyor'), findsOneWidget);
        expect(find.text('Eski Kişi'), findsNothing);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Yarın'));
        await tester.pumpAndSettle();
        expect(find.text('Yarınki Kişi'), findsOneWidget);
        expect(find.text('Bugünkü Kişi'), findsNothing);
        expect(find.text('Bekleyen Kişi'), findsNothing);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Son 7 gün'));
        await tester.enterText(find.byType(TextField), 'güven');
        await tester.pumpAndSettle();
        expect(find.text('Dünkü Kişi'), findsOneWidget);
        expect(find.text('Yarınki Kişi'), findsNothing);
        await tester.enterText(find.byType(TextField), 'bulunmayan');
        await tester.pumpAndSettle();
        expect(find.text('Duyuru bulunamadı'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AC-14.3 yol tarifi açılır, paylaşılamazsa kopyalandığı söylenir',
      (tester) async {
        notices.seed('Bugünkü Kişi', day: 0);
        await show(tester, const DeathNoticesScreen());
        await tester.tap(find.text('Yol Tarifi'));
        expect(FakeBackend.directions.opened, [testCemeteries[1].location]);
        await tester.tap(find.text('Paylaş'));
        await tester.pumpAndSettle();
        expect(FakeBackend.share.shared.single, contains('Bugünkü Kişi'));
        expect(find.text('Duyuru metni panoya kopyalandı.'), findsNothing);
        FakeBackend.share.works = false;
        await tester.tap(find.text('Paylaş'));
        await tester.pumpAndSettle();
        expect(find.text('Duyuru metni panoya kopyalandı.'), findsOneWidget);
      },
    );

    testWidgets('AC-14.3 programı belli olmayan duyuru yalnızca paylaşılır', (
      tester,
    ) async {
      notices.seed('Bekleyen Kişi');
      await show(tester, const DeathNoticesScreen());
      expect(find.textContaining('henüz belli değil'), findsOneWidget);
      expect(find.text('Yol Tarifi'), findsNothing);
      await tester.tap(find.text('Paylaş'));
      await tester.pumpAndSettle();
      expect(
        FakeBackend.share.shared.single,
        'Cenaze duyurusu: Bekleyen Kişi\nCenaze programı henüz belli değil.',
      );
    });

    testWidgets('AC-14.3 mezar yeri işaretlenince yol tarifi mezara gider', (
      tester,
    ) async {
      const grave = LatLng(40.0005, 32.7885);
      notices.seed('Dünkü Kişi', day: -1, graveLocation: grave);
      await show(tester, const DeathNoticesScreen());
      expect(find.text('Haritada işaretlendi'), findsOneWidget);
      await tester.tap(find.text('Mezara Yol Tarifi'));
      expect(FakeBackend.directions.opened, [grave]);
    });

    testWidgets('AC-14.3 boşken ve okunamadığında bilgi verilir', (
      tester,
    ) async {
      notices.streamFailure = const AppFailure('İnternet yok.');
      await show(tester, const DeathNoticesScreen());
      expect(find.text('İnternet yok.'), findsOneWidget);
      notices.streamFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Yayında cenaze duyurusu yok'), findsOneWidget);
    });
  });

  group('Mezar yeri', () {
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    testWidgets('AC-14.6 isimle ve mezarlıkla aranır, haritada gösterilir', (
      tester,
    ) async {
      await show(
        tester,
        const GraveSearchScreen(),
        size: const Size(320, 1400),
      );
      expect(find.text('Aradığınız kişinin adını yazın'), findsOneWidget);
      await type(tester, 'ornek');
      expect(find.text('4 kayıt bulundu'), findsOneWidget);
      expect(find.byType(MapPreview), findsNothing);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Karşıyaka Mezarlığı'));
      await tester.pumpAndSettle();
      expect(find.text('2 kayıt bulundu'), findsOneWidget);
      expect(find.text('Mehmet Ali Örnek'), findsOneWidget);

      // Tek sonuçta harita kendiliğinden açılır.
      await type(tester, 'mehmet örnek');
      expect(find.text('1 kayıt bulundu'), findsOneWidget);
      expect(find.byType(MapPreview), findsOneWidget);
      await tester.ensureVisible(find.text('Yol Tarifi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yol Tarifi'));
      expect(FakeBackend.directions.opened, [testCemeteries[1].location]);

      await type(tester, 'Yok Böyle');
      expect(find.text('Kayıt bulunamadı'), findsOneWidget);
      expect(find.text('Hattı Ara'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AC-14.6 yazarken değil, yazma bitince tek sorgu gönderilir', (
      tester,
    ) async {
      await show(tester, const GraveSearchScreen());
      for (final text in ['a', 'ah', 'ahm', 'ahmet']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(FakeBackend.cemeteries.searches, ['ahmet']);
      expect(find.text('Ahmet Örnek'), findsOneWidget);
    });

    testWidgets('AC-14.6 arama yapılamazsa hata ve tekrar deneme çıkar', (
      tester,
    ) async {
      FakeBackend.cemeteries.failure = const AppFailure('İnternet yok.');
      await show(tester, const GraveSearchScreen());
      await type(tester, 'ahmet');
      expect(find.text('İnternet yok.'), findsOneWidget);
      FakeBackend.cemeteries.failure = null;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('Ahmet Örnek'), findsOneWidget);
    });
  });
}
