// Doğrulanan kriterler: AC-7.7, AC-7.8, AC-7.10, AC-16.2, AC-16.6

import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/city_info_screen.dart';
import 'package:sehircep/screens/citizen/pharmacies_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

const _page = PharmaciesScreen();

void main() {
  setUp(() => NowBuilder.clock = () => testEvening);
  tearDown(() => NowBuilder.clock = DateTime.now);

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: _page));
    await tester.pumpAndSettle();
  }

  /// Ekrandaki eczaneler, yukarıdan aşağıya.
  List<String> listed(WidgetTester tester) {
    final names = [
      for (final place in testRosters.first.pharmacies) place.name,
    ];
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    return names..sort((a, b) => top(a).compareTo(top(b)));
  }

  const nearestFirst = [
    'Şehir Örnek Eczanesi',
    'Örnek Eczanesi',
    'Demo Eczanesi',
  ];

  testWidgets(
    'AC-7.7 İzin varsa eczaneler yakından uzağa, uzaklıklarıyla açılır',
    (tester) async {
      FakeBackend.location.allowed = true;
      await show(tester);
      expect(listed(tester), nearestFirst);
      expect(find.text('500 m uzağınızda'), findsOneWidget);
      expect(find.text('3,3 km uzağınızda'), findsOneWidget);
      expect(find.text('4,0 km uzağınızda'), findsOneWidget);
      expect(find.text('Size en yakın'), findsOneWidget);
      expect(find.text('Konumumu Kullan'), findsNothing);
    },
  );

  testWidgets(
    'AC-7.10 Toplanma alanları uzaklığı ve yol tarifiyle listelenir',
    (tester) async {
      FakeBackend.location.allowed = true;
      FakeBackend.content.stories.add(testAssembly);
      await tester.pumpWidget(
        const MaterialApp(
          home: CityInfoScreen(
            channel: StoryChannel.assembly,
            title: 'Acil Toplanma Alanları',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Size en yakın'), findsOneWidget);
      expect(find.text('1,5 km uzağınızda'), findsOneWidget);
      expect(find.text('3,3 km uzağınızda'), findsOneWidget);
      await tester.tap(find.text('Yol Tarifi').last);
      await tester.pumpAndSettle();
      expect(FakeBackend.directions.opened, [
        testAssembly.places.last.location,
      ]);
    },
  );

  testWidgets('AC-16.2 Yol tarifi seçilen eczanenin konumuna açılır', (
    tester,
  ) async {
    FakeBackend.location.allowed = true;
    await show(tester);
    await tester.tap(find.text('Yol Tarifi').first);
    await tester.pumpAndSettle();
    expect(FakeBackend.directions.opened, [const LatLng(39.9455, 32.8541)]);

    FakeBackend.directions.works = false;
    await tester.ensureVisible(find.text('Yol Tarifi').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yol Tarifi').last);
    await tester.pumpAndSettle();
    expect(FakeBackend.directions.opened.last, const LatLng(39.9216, 32.8262));
    expect(find.text('Harita uygulaması açılamadı.'), findsOneWidget);
  });

  testWidgets('AC-7.7 İzin yokken liste görünür, düğmeyle izin istenir', (
    tester,
  ) async {
    await show(tester);
    expect(listed(tester), [
      for (final place in testRosters.first.pharmacies) place.name,
    ]);
    expect(find.textContaining('uzağınızda'), findsNothing);
    expect(find.text('Size en yakın'), findsNothing);
    expect(find.text('Yol Tarifi'), findsNWidgets(3));

    await tester.tap(find.text('Konumumu Kullan'));
    await tester.pumpAndSettle();
    expect(listed(tester), nearestFirst);
    expect(find.text('500 m uzağınızda'), findsOneWidget);
  });

  testWidgets(
    'AC-7.7 Konum yenilenince sıra değişir, yenilenemezse sonuncusu kalır',
    (tester) async {
      FakeBackend.location.allowed = true;
      await show(tester);
      FakeBackend.location.point = const LatLng(39.9216, 32.8262);
      await tester.tap(find.byTooltip('Konumumu yenile'));
      await tester.pumpAndSettle();
      expect(listed(tester).first, 'Demo Eczanesi');

      FakeBackend.location.failure = const LocationFailure('Alınamadı.');
      await tester.tap(find.byTooltip('Konumumu yenile'));
      await tester.pumpAndSettle();
      expect(listed(tester).first, 'Demo Eczanesi');
      expect(find.textContaining('Konumunuz yenilenemedi.'), findsOneWidget);
    },
  );

  testWidgets(
    'AC-7.7 Konum alınamazsa yeniden denenir, izin kapalıysa ayarlar açılır',
    (tester) async {
      FakeBackend.location.failure = const LocationFailure('Alınamadı.');
      await show(tester);
      await tester.tap(find.text('Konumumu Kullan'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Konumunuz alınamadı.'), findsOneWidget);

      FakeBackend.location.failure = const LocationFailure(
        'İzin kapalı.',
        needsSettings: true,
      );
      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayarları Aç'));
      expect(FakeBackend.location.settingsOpened, 1);

      // Ayarlardan izin verip dönünce liste kendiliğinden sıralanır.
      FakeBackend.location
        ..failure = null
        ..allowed = true;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(listed(tester), nearestFirst);
      expect(find.text('Ayarları Aç'), findsNothing);
    },
  );

  testWidgets('AC-7.7 Konumu yazılmamış eczane sonda, uzaklıksız listelenir', (
    tester,
  ) async {
    FakeBackend.location.allowed = true;
    FakeBackend.content.rosters
      ..clear()
      ..addAll([
        for (final roster in testRosters)
          DutyRoster(
            weekday: roster.weekday,
            startsAt: roster.startsAt,
            endsAt: roster.endsAt,
            pharmacies: [
              (
                name: 'Konumsuz Eczane',
                address: 'Adres',
                location: null,
                phone: null,
              ),
              roster.pharmacies.first,
            ],
          ),
      ]);
    await show(tester);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Örnek Eczanesi'), lessThan(top('Konumsuz Eczane')));
    expect(find.text('Yol Tarifi'), findsOneWidget);
  });

  test(
    'AC-7.8 Çizelgedeki eczanenin konumu okunur, yazılmamışsa boş kalır',
    () {
      final roster = FirestoreCityContentRepository.rosterFrom('cuma', {
        'weekday': 5,
        'startsAt': 1140,
        'endsAt': 540,
        'pharmacies': [
          {
            'name': 'Örnek Eczanesi',
            'address': 'Adres',
            'location': const GeoPoint(39.92, 32.85),
          },
          {'name': 'Demo Eczanesi', 'address': 'Adres'},
        ],
      });
      expect(roster!.pharmacies.first.location, const LatLng(39.92, 32.85));
      expect(roster.pharmacies.last.location, isNull);
    },
  );

  for (final (label, prepare) in <(String, void Function())>[
    ('Konumla', () => FakeBackend.location.allowed = true),
    ('Konumsuz', () {}),
  ]) {
    testWidgets('AC-16.6 $label liste dar ekranda ve büyük yazıda taşmaz', (
      tester,
    ) async {
      prepare();
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: _page,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
