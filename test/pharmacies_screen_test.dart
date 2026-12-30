// Doğrulanan kriterler: AC-3.4, AC-7.5, AC-16.1, AC-16.2, AC-16.3, AC-16.4,
//   AC-16.5, AC-16.6

import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/pharmacies_screen.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

void main() {
  // 10 Haziran 2026 çarşamba, 14 Haziran pazar.
  late DateTime now;
  setUp(() {
    now = DateTime(2026, 6, 10, 12);
    NowBuilder.clock = () => now;
  });
  tearDown(() => NowBuilder.clock = DateTime.now);

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: PharmaciesScreen()));
    await tester.pumpAndSettle();
  }

  Finder pharmacies() => find.textContaining('Eczanesi');

  testWidgets(
    'AC-16.1 Gündüz açık eczaneler, mesai bitince nöbetçiler listelenir',
    (tester) async {
      await show(tester);
      expect(find.text('Açık eczaneler'), findsOneWidget);
      expect(find.text('10 Haziran Çarşamba 09.00 – 19.00'), findsOneWidget);
      expect(pharmacies(), findsNWidgets(4));
      expect(
        find.text('Nöbetçi eczaneler bugün saat 19.00 itibarıyla görünür.'),
        findsOneWidget,
      );

      // Sayfa açıkken saat ilerleyince liste kendiliğinden değişir.
      now = DateTime(2026, 6, 10, 19);
      await tester.pump(const Duration(seconds: 15));
      expect(find.text('Açık eczaneler'), findsNothing);
      expect(find.text('Nöbetçi eczaneler'), findsOneWidget);
      expect(pharmacies(), findsNWidgets(3));

      now = DateTime(2026, 6, 11, 9);
      await tester.pump(const Duration(seconds: 15));
      expect(find.text('Açık eczaneler'), findsOneWidget);
    },
  );

  testWidgets('AC-16.1 Pazar günü yalnızca o gün açık olan eczane listelenir', (
    tester,
  ) async {
    now = DateTime(2026, 6, 14, 12);
    await show(tester);
    expect(pharmacies(), findsOneWidget);
    expect(find.text('Örnek Eczanesi'), findsOneWidget);
  });

  testWidgets('AC-16.2 Gündüz de en yakın eczane üstte, uzaklığıyla görünür', (
    tester,
  ) async {
    FakeBackend.location.allowed = true;
    await show(tester);
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Çınar Örnek Eczanesi'), lessThan(top('Şehir Örnek Eczanesi')));
    expect(top('Şehir Örnek Eczanesi'), lessThan(top('Demo Eczanesi')));
    expect(find.textContaining('uzağınızda'), findsNWidgets(4));
  });

  testWidgets(
    'AC-16.3 Arama düğmesi ada ve adrese göre süzer, kapanınca liste döner',
    (tester) async {
      FakeBackend.location.allowed = true;
      await show(tester);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.byTooltip('Eczane ara'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'DEMO CADDESI');
      await tester.pumpAndSettle();
      expect(pharmacies(), findsOneWidget);
      expect(find.text('Demo Eczanesi'), findsOneWidget);
      // Aramada kalan tek eczane, en yakın eczane sayılmaz.
      expect(find.text('Size en yakın'), findsNothing);

      await tester.enterText(find.byType(TextField), 'cinar');
      await tester.pumpAndSettle();
      expect(find.text('Çınar Örnek Eczanesi'), findsOneWidget);
      expect(find.text('Size en yakın'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'yok böyle bir yer');
      await tester.pumpAndSettle();
      expect(find.text('Aramanıza uyan sonuç bulunamadı.'), findsOneWidget);

      await tester.tap(find.byTooltip('Aramayı kapat'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(pharmacies(), findsNWidgets(4));
    },
  );

  testWidgets('AC-16.4 Ara düğmesi eczanenin numarasını açar', (tester) async {
    await show(tester);
    // Telefonu yazılmamış eczanede düğme yoktur.
    expect(find.text('Ara'), findsNWidgets(3));
    await tester.tap(find.text('Ara').first);
    await tester.pumpAndSettle();
    expect(FakeBackend.phone.dialed, ['0312 000 00 01']);

    FakeBackend.phone.works = false;
    await tester.tap(find.text('Ara').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Arama ekranı açılamadı. Örnek Eczanesi: 0312 000 00 01'),
      findsOneWidget,
    );
  });

  testWidgets('AC-7.5 Yükleniyor, hata ve boş durumları gösterilir', (
    tester,
  ) async {
    FakeBackend.content.streamFailure = const AppFailure('Bağlantı yok.');
    await tester.pumpWidget(const MaterialApp(home: PharmaciesScreen()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı yok.'), findsOneWidget);

    FakeBackend.content.streamFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Açık eczaneler'), findsOneWidget);

    FakeBackend.content
      ..pharmacies.clear()
      ..changed();
    await tester.pumpAndSettle();
    expect(find.text('Şu an açık eczane yok'), findsOneWidget);
  });

  test('AC-3.4 Eczane yalnızca çalıştığı gün ve saatlerde açıktır', () {
    final pharmacy = testPharmacies.last;
    expect(pharmacy.isOpen(DateTime(2026, 6, 10, 8, 59)), isFalse);
    expect(pharmacy.isOpen(DateTime(2026, 6, 10, 9)), isTrue);
    expect(pharmacy.isOpen(DateTime(2026, 6, 10, 18, 59)), isTrue);
    expect(pharmacy.isOpen(DateTime(2026, 6, 10, 19)), isFalse);
    expect(pharmacy.isOpen(DateTime(2026, 6, 14, 12)), isFalse);
  });

  test('AC-16.5 Eczane belgesi okunur, saati yazılmamış belge listelenmez', () {
    final data = {
      'name': 'Örnek Eczanesi',
      'address': 'Adres',
      'phone': '0312 000 00 01',
      'location': const GeoPoint(39.92, 32.85),
      'opensAt': 540,
      'closesAt': 1140,
      'weekdays': [1, 6],
    };
    final pharmacy = FirestoreCityContentRepository.pharmacyFrom('a', data)!;
    expect(pharmacy.place.phone, '0312 000 00 01');
    expect(pharmacy.place.location, const LatLng(39.92, 32.85));
    expect(pharmacy.weekdays, {1, 6});
    expect(
      FirestoreCityContentRepository.pharmacyFrom(
        'a',
        {...data}..remove('opensAt'),
      ),
      isNull,
    );
  });

  testWidgets(
    'AC-16.6 Gündüz listesi ve arama dar ekranda, büyük yazıda taşmaz',
    (tester) async {
      FakeBackend.location.allowed = true;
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
          home: const PharmaciesScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Eczane ara'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
