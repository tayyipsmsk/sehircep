// Doğrulanan kriterler: AC-8.1

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/widgets/now_builder.dart';

import 'support/fake_backend.dart';

/// Test yazı tipi her harfi kare çizdiği için gerçek ekran yerleşimini
/// ölçmek üzere Flutter'ın kendi Roboto yazı tipi yüklenir.
Future<bool> _loadRealFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return false;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  if (!File('$dir/Roboto-Regular.ttf').existsSync()) return false;
  ByteData read(String name) =>
      ByteData.sublistView(File('$dir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(Future.value(read('Roboto-$weight.ttf')));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(read('MaterialIcons-Regular.otf')))).load();
  return true;
}

void main() {
  var fontsLoaded = false;
  setUpAll(() async => fontsLoaded = await _loadRealFonts());
  setUp(() {
    // Durum halkaları saate göre çıkar; akşam saatinde hepsi yer kaplar.
    NowBuilder.clock = () => testEvening;
    SessionStore.instance.signInCitizen(
      email: 'ayse@ornek.com',
      name: 'Ayşe Yılmaz',
    );
  });
  tearDown(() {
    NowBuilder.clock = DateTime.now;
    SessionStore.instance.signOut();
  });

  Future<ScrollPosition> pumpHome(
    WidgetTester tester, {
    required Size size,
    required double top,
    required double bottom,
  }) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = size * 3;
    tester.view.padding = FakeViewPadding(top: top * 3, bottom: bottom * 3);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: CitizenHomeScreen()));
    await tester.pumpAndSettle();
    return tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
  }

  // Samsung ölçüleri, ekran yakınlaştırma ayarına göre değişebildiği için
  // birkaç olası değerle ve en çok yer kaplayan üç tuşlu gezinme çubuğuyla
  // (48 dp) denenir.
  const phones = {
    'iPhone 17 Pro': (Size(402, 874), 62.0, 34.0),
    'Samsung Galaxy A34': (Size(384, 832), 32.0, 48.0),
    'Samsung Galaxy A34 (küçük yazı)': (Size(412, 892), 32.0, 48.0),
    'Samsung Galaxy S serisi': (Size(360, 780), 32.0, 48.0),
  };
  for (final MapEntry(key: name, value: (size, top, bottom))
      in phones.entries) {
    testWidgets('AC-8.1 Ana sayfa $name ekranına kaydırmadan sığar', (
      tester,
    ) async {
      if (!fontsLoaded) return markTestSkipped('Roboto bulunamadı');
      final position = await pumpHome(
        tester,
        size: size,
        top: top,
        bottom: bottom,
      );
      expect(position.maxScrollExtent, 0);
      final market = tester.getRect(find.text('USD'));
      final navigation = tester.getRect(find.text('Ana sayfa'));
      expect(market.bottom, lessThan(navigation.top));
      expect(find.text('Gram Gümüş'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('AC-8.1 Uzun selamlama dar ekranda tek satırda kalır', (
    tester,
  ) async {
    if (!fontsLoaded) return markTestSkipped('Roboto bulunamadı');
    // Selamlama saate göre değiştiği için en uzun hâli uzun bir adla
    // denenir; böylece test günün her saatinde aynı sonucu verir.
    SessionStore.instance.signInCitizen(
      email: 'aysegul@ornek.com',
      name: 'Ayşegül Karaosmanoğlu',
    );
    final position = await pumpHome(
      tester,
      size: const Size(360, 780),
      top: 32,
      bottom: 48,
    );
    expect(tester.takeException(), isNull);
    expect(position.maxScrollExtent, 0);
    expect(find.textContaining('Ayşegül'), findsOneWidget);
  });

  testWidgets('AC-8.1 Küçük ekranda içerik kesilmez, sayfa kaydırılır', (
    tester,
  ) async {
    if (!fontsLoaded) return markTestSkipped('Roboto bulunamadı');
    final position = await pumpHome(
      tester,
      size: const Size(375, 667),
      top: 20,
      bottom: 0,
    );
    expect(tester.takeException(), isNull);
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.scrollUntilVisible(
      find.text('Gram Gümüş'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Gram Gümüş').hitTestable(), findsOneWidget);
  });
}
