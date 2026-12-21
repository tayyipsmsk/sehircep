import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/transport/transport_samples.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';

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

  testWidgets('Ulaşım giriş ekranı üç hizmeti dar ekranda gösterir', (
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

  testWidgets('Hatlar aranır, hat ayrıntısında duraklar ve saatler görünür', (
    tester,
  ) async {
    await pumpTransport(tester);
    await openService(tester, 'Hatlar');
    expect(find.text('Merkez – Üniversite'), findsOneWidget);
    expect(find.text('Meydan – Hastane'), findsOneWidget);
    expect(find.text('Örnek hatlar gösterilmektedir.'), findsOneWidget);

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
    expect(find.text('Örnek gösterim'), findsOneWidget);
    expect(find.text('Canlı araç konumu'), findsOneWidget);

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
    await tester.tap(find.text('Sefer Saatleri'));
    await tester.pumpAndSettle();
    final line = transitLines[1];
    expect(find.text('İlk sefer'), findsOneWidget);
    expect(find.text(clockLabel(line.firstDeparture)), findsOneWidget);
    expect(find.text('Kalkış: Şehir Hastanesi · Hafta içi'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Örnek sefer saatleri gösterilmektedir.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  test('Sefer çizelgesi ilk ve son seferi kapsar', () {
    final hours = transitLines.first.departuresByHour;
    expect(hours.keys.first, 6);
    expect(hours[6], [30, 45]);
    expect(hours[7], [0, 15, 30, 45]);
    expect(hours.keys.last, 23);
    expect(hours[23], [0]);
  });

  test('Arama anahtarı Türkçe harfleri sadeleştirir', () {
    expect(searchKey('ŞEHİR Hastanesi'), 'sehir hastanesi');
    expect(searchKey('Üniversite'), searchKey('universite'));
  });
}
