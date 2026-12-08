import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kentbag/main.dart';
import 'package:kentbag/manager_operations_screen.dart';
import 'package:kentbag/field_operations_screen.dart';

void main() {
  testWidgets('Demo girişinden yönetici ekranı açılır ve çıkış yapılır', (tester) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.scrollUntilVisible(find.text('Yönetici'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Yönetici'));
    await tester.pumpAndSettle();
    expect(find.byType(ManagerOperationsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Çıkış Yap'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets('Demo girişinden saha ekranı açılır', (tester) async {
    await tester.pumpWidget(const SmartCityApp());
    await tester.scrollUntilVisible(find.text('Saha Ekibi'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Saha Ekibi'));
    await tester.pumpAndSettle();
    expect(find.byType(FieldOperationsScreen), findsOneWidget);
  });
}
