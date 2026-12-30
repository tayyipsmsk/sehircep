// Doğrulanan kriterler: AC-2.1, AC-6.5

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/screens/auth/startup_screen.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';

import 'support/fake_backend.dart';

void main() {
  void usePhone(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('AC-2.1 Logo ortada başlar, adı ve sloganı sağında açılır', (
    tester,
  ) async {
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(const SmartCityApp());
    final logo = find.byType(SmartCityLogo);
    // İlk kare, telefonun kendi açılış ekranıyla aynı: tam ortada logo.
    expect(tester.getCenter(logo).dx, closeTo(192, 1));
    expect(tester.getCenter(logo).dy, closeTo(416, 1));
    expect(tester.getSize(logo).height, 144);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(StartupScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    final name = tester.getRect(find.text(AppBrand.appName));
    final tagline = tester.getRect(find.text(AppBrand.tagline));
    expect(name.left, greaterThan(tester.getRect(logo).right));
    expect(tagline.top, greaterThan(name.top));
    expect(tagline.right, lessThanOrEqualTo(384 - 24));
    expect(tester.getCenter(logo).dy, closeTo(416, 1));

    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('AC-6.5 Küçük ekranda ve büyük yazıda hata bilgisi taşmaz', (
    tester,
  ) async {
    usePhone(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    FakeBackend.auth.restoredUserId = 'u-citizen';
    FakeBackend.users.failNext = const AppFailure(
      'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
    );
    await tester.pumpWidget(const SmartCityApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
    await tester.ensureVisible(find.text('Giriş ekranına git'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giriş ekranına git'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
