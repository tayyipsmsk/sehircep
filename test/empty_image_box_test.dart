// Doğrulanan kriterler: AC-2.5

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/transport/transport_screen.dart';
import 'package:sehircep/widgets/empty_image_box.dart';
import 'package:sehircep/widgets/transit_card_visual.dart';

/// Görsel dosyaları konmamış uygulama.
class _NoImages extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => key.startsWith('assets/images/')
      ? throw FlutterError('$key yok')
      : rootBundle.load(key);
}

void main() {
  Future<void> show(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _NoImages(),
        child: MaterialApp(home: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('AC-2.5 Görsel dosyası yoksa yerinde boş görsel kutusu görünür', (
    tester,
  ) async {
    await show(
      tester,
      const ContentImage('park', fallback: Text('Simgeli zemin')),
    );
    expect(find.byType(EmptyImageBox), findsOneWidget);
    expect(find.text('Simgeli zemin'), findsNothing);

    // Görseli hiç tanımlanmamış içerikte kutu değil, simgeli zemin görünür.
    await show(
      tester,
      const ContentImage(null, fallback: Text('Simgeli zemin')),
    );
    expect(find.byType(EmptyImageBox), findsNothing);
    expect(find.text('Simgeli zemin'), findsOneWidget);

    await show(
      tester,
      const Center(
        child: TransitCardVisual(number: '•••• 1234', balanceLabel: '50,00 ₺'),
      ),
    );
    expect(find.byType(EmptyImageBox), findsOneWidget);
    expect(find.text('•••• 1234'), findsOneWidget);

    await show(
      tester,
      TransportScreen(
        onMap: () {},
        onReport: () {},
        onRequests: () {},
        onProfile: () {},
      ),
    );
    expect(find.byType(EmptyImageBox), findsOneWidget);
    expect(
      find.text('Şehir içi ulaşım için ihtiyacınız olan her şey'),
      findsOneWidget,
    );
  });
}
