// Doğrulanan kriterler: AC-1.3, AC-3.1, AC-3.2, AC-15.1, AC-15.5

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/city_map.dart';

import 'support/fake_backend.dart';

void main() {
  Future<void> pumpTransport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: TransportScreen(
          onMap: () {},
          onReport: () {},
          onRequests: () {},
          onProfile: () {},
        ),
      ),
    );
  }

  Future<void> openService(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(
      find.text(title),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('AC-15.5 Ulaşım giriş ekranı üç hizmeti dar ekranda gösterir', (
    tester,
  ) async {
    SessionStore.instance.signOut();
    await pumpTransport(tester);
    expect(find.text('Ulaşım & Akıllı Durak'), findsOneWidget);
    expect(find.text('ŞEHİR'), findsNothing);
    expect(find.text('Hatlar'), findsOneWidget);
    expect(find.text('Duraklar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Giriş gerekir'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ulaşım Kartım'), findsOneWidget);
    expect(find.text('Giriş gerekir'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/transport_hero.png',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AC-15.5 Hatlar aranır, hat ayrıntısında duraklar ve saatler görünür',
    (tester) async {
      await pumpTransport(tester);
      await openService(tester, 'Hatlar');
      expect(find.text('Merkez – Üniversite'), findsOneWidget);
      expect(find.text('Meydan – Hastane'), findsOneWidget);
      expect(
        find.text('Örnek hatlar ve sefer saatleri gösterilmektedir.'),
        findsOneWidget,
      );

      // Türkçe harf farkı önemsenmez: "sehir" yazınca Şehir Hastanesi bulunur.
      await tester.enterText(find.byType(TextField), 'sehir');
      await tester.pumpAndSettle();
      expect(find.text('Merkez – Üniversite'), findsNothing);
      expect(find.text('Meydan – Hastane'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '999');
      await tester.pumpAndSettle();
      expect(find.text('Hat bulunamadı'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '102');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meydan – Hastane'));
      await tester.pumpAndSettle();
      expect(find.text('Hat Detayı'), findsOneWidget);
      expect(find.text('Merkez Meydanı → Şehir Hastanesi'), findsOneWidget);
      expect(find.byType(CityMap), findsOneWidget);
      expect(find.text('Sıradaki kalkış'), findsOneWidget);
      expect(find.text('Merkez Meydanı durağından'), findsOneWidget);

      await tester.tap(find.text('Dönüş'));
      await tester.pumpAndSettle();
      expect(find.text('Şehir Hastanesi → Merkez Meydanı'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kalkış durağı'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      final departure = tester.getTopLeft(find.text('Kalkış durağı')).dy;
      final hospital = tester.getTopLeft(find.text('Şehir Hastanesi').last).dy;
      expect(hospital, lessThan(departure));

      await tester.ensureVisible(find.text('Sefer Saatleri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sefer Saatleri'));
      await tester.pumpAndSettle();
      expect(find.text('İlk sefer'), findsOneWidget);
      // Gece bakılırsa sıradaki kalkış da ilk seferdir.
      expect(find.text(clockLabel(line102.firstDeparture)), findsWidgets);
      expect(find.text('Kalkış: Şehir Hastanesi · Her gün'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Örnek sefer saatleri gösterilmektedir.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AC-15.5 Hatlar yüklenemezse açıklama ve tekrar deneme çıkar', (
    tester,
  ) async {
    FakeBackend.transit.failure = const AppFailure('Sunucuya ulaşılamadı.');
    await pumpTransport(tester);
    await openService(tester, 'Hatlar');
    expect(find.text('Sunucuya ulaşılamadı.'), findsOneWidget);
    FakeBackend.transit.failure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
  });

  testWidgets('AC-15.5 Kayıtlı hat yoksa boş durum gösterilir', (tester) async {
    FakeBackend.transit.network = const TransitNetwork(stops: [], lines: []);
    await pumpTransport(tester);
    await openService(tester, 'Duraklar');
    expect(find.text('Henüz hat bilgisi yok'), findsOneWidget);
  });

  group('Geliş saatleri', () {
    DateTime at(int hour, int minute, {int day = 10}) =>
        DateTime(2026, 6, day, hour, minute);
    List<DateTime> next(
      TransitLine line,
      TransitStop stop,
      DateTime now, {
      bool returnTrip = false,
    }) => line.nextArrivals(stop, returnTrip: returnTrip, now: now);

    test('AC-3.1 kalkıştan sonra geçen süreyi ekler', () {
      expect(next(line101, meydan, at(8, 1)), [at(8, 15), at(8, 30)]);
      // Belediye'ye 5 dakikada varılır; tam o dakikadaki otobüs de sayılır.
      expect(next(line101, belediye, at(8, 5)), [at(8, 5), at(8, 20)]);
    });

    test('AC-3.1 dönüşte süre son duraktan sayılır', () {
      // Üniversite'den Belediye'ye 12 − 5 = 7 dakika.
      expect(next(line101, belediye, at(8, 1), returnTrip: true), [
        at(8, 7),
        at(8, 22),
      ]);
    });

    test('AC-3.1 son seferden sonra yarınki ilk sefer gelir', () {
      expect(next(line101, meydan, at(22, 50)), [
        at(23, 0),
        at(6, 30, day: 11),
      ]);
      expect(next(line101, meydan, at(23, 30)).first, at(6, 30, day: 11));
    });

    test('AC-3.1 gece yarısını geçen dünkü sefer kaçırılmaz', () {
      const night = TransitLine(
        id: 'g',
        number: 'G1',
        name: 'Gece',
        route: [
          (stop: meydan, minutes: 0),
          (stop: belediye, minutes: 30),
          (stop: hastane, minutes: 40),
        ],
        firstDeparture: 1200,
        lastDeparture: 1430,
        headwayMinutes: 230,
      );
      expect(next(night, belediye, at(0, 5)).first, at(0, 20));
    });

    test('AC-3.1 son durağa ve geçilmeyen durağa geliş yazılmaz', () {
      expect(next(line101, universite, at(8, 0)), isEmpty);
      expect(next(line101, meydan, at(8, 0), returnTrip: true), isEmpty);
      expect(next(line101, hastane, at(8, 0)), isEmpty);
      // Hat ayrıntısında son durağa varış da sorulabilir.
      expect(
        line101.nextArrivals(
          universite,
          returnTrip: false,
          now: at(8, 1),
          count: 1,
          includeLastStop: true,
        ),
        [at(8, 12)],
      );
    });

    test(
      'AC-15.1 durağa gelenler yakınlığa göre, iniş seçilince tek yönde',
      () {
        final all = testNetwork.arrivalsAt(belediye, now: at(8, 1));
        expect(all, hasLength(4));
        expect(all.first.times.first, at(8, 5));
        final toCenter = testNetwork.arrivalsAt(
          belediye,
          to: meydan,
          now: at(8, 1),
        );
        expect(toCenter, hasLength(2));
        expect(toCenter.every((arrival) => arrival.returnTrip), isTrue);
        expect(
          testNetwork.arrivalsAt(universite, to: hastane, now: at(8, 1)),
          isEmpty,
        );
      },
    );
  });

  group('Yoldaki otobüsler', () {
    DateTime at(int hour, int minute, [int second = 0]) =>
        DateTime(2026, 6, 10, hour, minute, second);

    /// 6 dakikada bir kalkan, yolu 14 dakika süren hat.
    const busy = TransitLine(
      id: 'sik',
      number: '7',
      name: 'Sık Hat',
      route: [
        (stop: meydan, minutes: 0),
        (stop: belediye, minutes: 6),
        (stop: hastane, minutes: 14),
      ],
      firstDeparture: 480,
      lastDeparture: 1430,
      headwayMinutes: 6,
    );

    test('AC-3.2 yolda olanların hepsi, en öndekinden başlayarak bulunur', () {
      final buses = busy.busesAt(at(9, 1), returnTrip: false);
      expect(
        [for (final bus in buses) bus.departure],
        [at(8, 48), at(8, 54), at(9, 0)],
      );
      expect(
        [for (final bus in buses) bus.nextStop],
        [hastane, hastane, belediye],
      );
      expect({for (final bus in buses) bus.id}, hasLength(3));
    });

    test('AC-3.2 otobüs iki durak arasında zamanla orantılı ilerler', () {
      LatLng where(DateTime now) =>
          busy.busesAt(now, returnTrip: false).last.location;
      expect(where(at(9, 0)), meydan.location);
      // 6 dakikalık yolun yarısı.
      expect(where(at(9, 3)).latitude, closeTo(39.925, 1e-9));
      expect(where(at(9, 3)).longitude, closeTo(32.855, 1e-9));
      expect(
        where(at(9, 3, 30)).latitude,
        greaterThan(where(at(9, 3)).latitude),
      );
    });

    test('AC-3.2 dönüşte duraklar ters sırayla geçilir', () {
      final bus = busy.busesAt(at(8, 1), returnTrip: true).single;
      expect(bus.nextStop, belediye);
      expect(bus.nextIndex, 1);
      expect(bus.arrivalAt(belediye), at(8, 8));
      expect(bus.arrivalAt(meydan), at(8, 14));
    });

    test(
      'AC-3.2 ilk seferden önce ve son varıştan sonra yolda otobüs yoktur',
      () {
        expect(busy.busesAt(at(7, 59), returnTrip: false), isEmpty);
        expect(line101.busesAt(at(23, 12), returnTrip: false), isEmpty);
        // 23.50'de kalkan otobüs gece yarısından sonra da yoldadır.
        final night = busy.busesAt(at(0, 1), returnTrip: false);
        expect(night.single.departure, DateTime(2026, 6, 9, 23, 48));
      },
    );

    test('AC-3.2 durağa yalnızca yaklaşanlar sayılır, geçenler sayılmaz', () {
      const network = TransitNetwork(
        stops: [meydan, belediye, hastane],
        lines: [busy],
      );
      List<DateTime> departures(TransitStop from, {TransitStop? to}) => [
        for (final bus in network.busesTowards(from, to: to, now: at(9, 1)))
          bus.departure,
      ];
      // Belediye'ye gidişte bir, dönüşte iki otobüs yaklaşıyor.
      expect(departures(belediye), hasLength(3));
      expect(departures(belediye, to: hastane), [at(9, 0)]);
      expect(departures(belediye, to: meydan), [at(8, 54), at(9, 0)]);
      // Kalkış durağına yaklaşan olmaz; otobüs oradan kalkar.
      expect(departures(meydan, to: hastane), isEmpty);
    });
  });

  test('AC-15.1 Sefer çizelgesi ilk ve son seferi kapsar', () {
    final hours = line101.departuresByHour;
    expect(hours.keys.first, 6);
    expect(hours[6], [30, 45]);
    expect(hours[7], [0, 15, 30, 45]);
    expect(hours.keys.last, 23);
    expect(hours[23], [0]);
  });

  test('AC-1.3 Arama anahtarı Türkçe harfleri sadeleştirir', () {
    expect(searchKey('ŞEHİR Hastanesi'), 'sehir hastanesi');
    expect(searchKey('Üniversite'), searchKey('universite'));
  });
}
