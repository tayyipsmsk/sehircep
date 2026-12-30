// Doğrulanan kriterler: AC-7.6, AC-7.8, AC-7.9, AC-8.4

import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/city_guide_screen.dart';
import 'package:sehircep/screens/citizen/city_places_screen.dart';
import 'package:sehircep/screens/citizen/news_screen.dart' show newsTitle;
import 'package:sehircep/screens/citizen/pharmacies_screen.dart'
    show pharmaciesTitle;
import 'package:sehircep/screens/citizen/place_detail_screen.dart';

import 'support/fake_backend.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Önceki ekranın açtığı sayfalar kalmasın.
    await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: screen));
    await tester.pumpAndSettle();
  }

  Finder pin(String id) => find.byKey(ValueKey('place-$id'));

  testWidgets(
    'AC-8.4 Menüde Keşfet, Kent Rehberi ve Tesisler ayrı ayrı açılır',
    (tester) async {
      for (final (item, screen) in [
        (discoverTitle, CityPlacesScreen),
        (guideTitle, CityGuideScreen),
        (facilitiesTitle, CityPlacesScreen),
      ]) {
        await show(tester, const CitizenHomeScreen());
        await tester.tap(find.byTooltip('Menüyü aç'));
        await tester.pumpAndSettle();
        final tile = find.widgetWithText(ListTile, item);
        await tester.ensureVisible(tile);
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byType(screen), findsOneWidget, reason: item);
        expect(find.widgetWithText(AppBar, item), findsOneWidget);
      }
    },
  );

  testWidgets('AC-8.4 Menüdeki her madde aynı adlı sayfayı açar', (
    tester,
  ) async {
    Finder items() => find.descendant(
      of: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(ListView),
      ),
      matching: find.byType(ListTile),
    );
    Future<void> openMenu() async {
      await show(tester, const CitizenHomeScreen());
      await tester.tap(find.byTooltip('Menüyü aç'));
      await tester.pumpAndSettle();
    }

    await openMenu();
    final count = tester.widgetList(items()).length;
    expect(count, 8);
    expect(find.text('Sosyal Yardım & Başvuru'), findsNothing);
    String labelAt(int index) =>
        (tester.widget<ListTile>(items().at(index)).title! as Text).data!;
    expect(
      [for (var index = 0; index < count; index++) labelAt(index)],
      [
        'Ulaşım & Akıllı Durak',
        pharmaciesTitle,
        'Acil Toplanma Alanları',
        'Cenaze Hizmetleri',
        newsTitle,
        guideTitle,
        discoverTitle,
        facilitiesTitle,
      ],
    );
    // Grup başlıkları kendi maddelerinin hemen üstündedir.
    for (final (group, first) in [('Hizmetler', 0), ('Şehir Yaşamı', 4)]) {
      final heading = tester.getRect(find.text(group));
      expect(
        heading.bottom,
        lessThan(tester.getRect(items().at(first)).top + 1),
      );
      if (first > 0) {
        expect(
          heading.top,
          greaterThan(tester.getRect(items().at(first - 1)).bottom),
        );
      }
    }
    for (var index = 0; index < count; index++) {
      if (index > 0) await openMenu();
      final label = labelAt(index);
      await tester.ensureVisible(items().at(index));
      await tester.tap(items().at(index));
      await tester.pumpAndSettle();
      expect(find.byType(CitizenHomeScreen), findsNothing, reason: label);
      expect(find.widgetWithText(AppBar, label), findsOneWidget, reason: label);
    }
  });

  testWidgets(
    'AC-8.4 Menü küçük telefonda ve büyük yazıda taşmaz, kaydırılır',
    (tester) async {
      await show(
        tester,
        const CitizenHomeScreen(),
        size: const Size(320, 568),
        textScale: 1.6,
      );
      await tester.tap(find.byTooltip('Menüyü aç'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Giriş Yap / Kayıt Ol').hitTestable(), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(facilitiesTitle),
        100,
        scrollable: find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(facilitiesTitle).hitTestable(), findsOneWidget);
    },
  );

  testWidgets('AC-7.6 Keşfet yalnızca görülecek yerleri, türe göre gösterir', (
    tester,
  ) async {
    await show(tester, const CityPlacesScreen(PlaceGroup.sight));
    expect(find.text('Örnek Kalesi'), findsOneWidget);
    expect(find.text('Örnek Halk Kütüphanesi'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Kütüphane'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Park'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek Kalesi'), findsNothing);
    expect(find.text('Kuğulu Örnek Parkı'), findsOneWidget);
  });

  testWidgets('AC-7.6 Tesisler yalnızca tesisleri, çalışma saatiyle gösterir', (
    tester,
  ) async {
    await show(tester, const CityPlacesScreen(PlaceGroup.facility));
    expect(find.text('Örnek Halk Kütüphanesi'), findsOneWidget);
    expect(find.text('Her gün 09.00 – 23.00'), findsOneWidget);
    expect(find.text('Örnek Spor Salonu'), findsOneWidget);
    expect(find.text('Örnek Kalesi'), findsNothing);
  });

  testWidgets('AC-7.6 Yerin ayrıntısından yol tarifi açılır', (tester) async {
    await show(tester, const CityPlacesScreen(PlaceGroup.sight));
    await tester.tap(find.text('Örnek Kalesi'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaceDetailScreen), findsOneWidget);
    expect(find.text('Kale Mahallesi, Merkez'), findsOneWidget);
    expect(find.text('Surlardan şehir görünür.'), findsOneWidget);

    final directions = find.text('Yol Tarifi Al');
    await tester.scrollUntilVisible(
      directions,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(directions);
    await tester.pumpAndSettle();
    expect(FakeBackend.directions.opened, [testPlaces.first.location]);
  });

  testWidgets('AC-7.6 Haritada tesisler ve görülecek yerler birlikte görünür', (
    tester,
  ) async {
    await show(tester, const CityGuideScreen());
    for (final place in testPlaces) {
      expect(pin(place.id), findsOneWidget);
    }
    final facilities = find.widgetWithText(ChoiceChip, 'Tesisler');
    await tester.ensureVisible(facilities);
    await tester.tap(facilities);
    await tester.pumpAndSettle();
    expect(pin('kutuphane'), findsOneWidget);
    expect(pin('kale'), findsNothing);
  });

  testWidgets(
    'AC-7.6 Haritadaki yere dokununca kartı, oradan ayrıntısı açılır',
    (tester) async {
      await show(tester, const CityGuideScreen());
      expect(find.text('Örnek Kalesi'), findsNothing);
      await tester.tap(pin('kale'));
      await tester.pumpAndSettle();
      expect(find.text('Örnek Kalesi'), findsOneWidget);

      await tester.tap(find.text('Yol Tarifi'));
      expect(FakeBackend.directions.opened, [testPlaces.first.location]);
      await tester.tap(find.text('Ayrıntılar'));
      await tester.pumpAndSettle();
      expect(find.byType(PlaceDetailScreen), findsOneWidget);
    },
  );

  testWidgets('AC-7.6 Haritada yer adı, tür ve mahalle aranır', (tester) async {
    await show(tester, const CityGuideScreen());
    await tester.enterText(find.byType(TextField), 'kugulu');
    await tester.pumpAndSettle();
    expect(pin('park'), findsOneWidget);
    expect(pin('kale'), findsNothing);

    await tester.enterText(find.byType(TextField), 'okul mah');
    await tester.pumpAndSettle();
    expect(pin('kutuphane'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'yokböyleyer');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Aramanıza uyan yer bulunamadı.'), findsOneWidget);
  });

  testWidgets('AC-7.6 Listedeki Haritada Gör, haritayı aynı bölümle açar', (
    tester,
  ) async {
    await show(tester, const CityPlacesScreen(PlaceGroup.sight));
    await tester.tap(find.text('Haritada Gör'));
    await tester.pumpAndSettle();
    expect(find.byType(CityGuideScreen), findsOneWidget);
    expect(pin('kale'), findsOneWidget);
    expect(pin('kutuphane'), findsNothing);
  });

  testWidgets('AC-7.6 Yer yokken ve bağlantı kesikken ekranlar bunu bildirir', (
    tester,
  ) async {
    FakeBackend.content.places.clear();
    await show(tester, const CityPlacesScreen(PlaceGroup.facility));
    expect(find.text('Henüz tesis eklenmedi'), findsOneWidget);
    await show(tester, const CityGuideScreen());
    expect(find.text('Haritaya henüz yer eklenmedi.'), findsOneWidget);

    FakeBackend.content
      ..places.addAll(testPlaces)
      ..streamFailure = const AppFailure('Bağlantı yok.');
    await show(tester, const CityPlacesScreen(PlaceGroup.sight));
    expect(find.text('Bağlantı yok.'), findsOneWidget);
    FakeBackend.content.streamFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Örnek Kalesi'), findsOneWidget);
  });

  testWidgets('AC-7.9 Küçük ekranda ve büyük yazıda taşma olmaz', (
    tester,
  ) async {
    const size = Size(320, 568);
    await show(
      tester,
      const CityPlacesScreen(PlaceGroup.sight),
      size: size,
      textScale: 1.5,
    );
    await show(
      tester,
      const CityPlacesScreen(PlaceGroup.facility),
      size: size,
      textScale: 1.5,
    );
    await show(tester, const CityGuideScreen(), size: size, textScale: 1.3);
    await tester.tap(pin('park'));
    await tester.pumpAndSettle();
    expect(find.text('Ayrıntılar'), findsOneWidget);
    await show(
      tester,
      PlaceDetailScreen(testPlaces.first),
      size: size,
      textScale: 1.5,
    );
  });

  test('AC-7.8 Konumu ya da türü eksik kayıt gösterilmez', () {
    CityPlace? read(Map<String, dynamic> data) =>
        FirestoreCityContentRepository.placeFrom('yer', {
          'name': 'Yer',
          'type': 'museum',
          'location': const GeoPoint(39.9, 32.8),
          ...data,
        });
    expect(read({})?.location, const LatLng(39.9, 32.8));
    expect(read({})?.group, PlaceGroup.sight);
    expect(read({'location': null}), isNull);
    expect(read({'type': 'bilinmiyor'}), isNull);
    expect(read({'name': ' '}), isNull);
  });
}
