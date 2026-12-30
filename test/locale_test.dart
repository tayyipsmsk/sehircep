// Doğrulanan kriterler: AC-1.1

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/screens/auth/login_screen.dart';

void main() {
  testWidgets('AC-1.1 Uygulama Türkçe sistem yazılarıyla açılır', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(LoginScreen));
    expect(Localizations.localeOf(context), const Locale('tr', 'TR'));

    final material = MaterialLocalizations.of(context);
    expect(material.backButtonTooltip, 'Geri');
    expect(material.copyButtonLabel, 'Kopyala');
    expect(material.pasteButtonLabel, 'Yapıştır');
    expect(material.selectAllButtonLabel, 'Tümünü seç');
    expect(CupertinoLocalizations.of(context).pasteButtonLabel, 'Yapıştır');
  });

  testWidgets('AC-1.1 Metin alanındaki seçim menüsü Türkçedir', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    final field = find.byType(TextField).first;
    await tester.enterText(field, 'ornek metin');
    await tester.longPress(field);
    await tester.pumpAndSettle();
    expect(find.text('Tümünü seç'), findsOneWidget);
    expect(find.text('Select all'), findsNothing);
  });
}
