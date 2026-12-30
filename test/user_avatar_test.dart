// Doğrulanan kriterler: AC-2.2

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sehircep/app.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/widgets/user_avatar.dart';

import 'support/fake_backend.dart';

void main() {
  tearDown(SessionStore.instance.signOut);

  for (final role in UserRole.values) {
    testWidgets(
      'AC-2.2 ${role.label}: üst çubuktaki baş harf rolün rengindedir',
      (tester) async {
        final user = demoAccounts.firstWhere((u) => u.role == role);
        FakeBackend.auth.restoredUserId = user.id;
        await tester.pumpWidget(const SmartCityApp());
        await tester.pumpAndSettle();
        final avatar = find.byType(UserAvatar).first;
        final circle = tester.widget<CircleAvatar>(
          find.descendant(of: avatar, matching: find.byType(CircleAvatar)),
        );
        expect(circle.foregroundColor, roleColor(role));
        expect(circle.backgroundColor, roleColor(role).withValues(alpha: .1));
        expect(
          find.descendant(
            of: avatar,
            matching: find.text(initialsOf(user.name)),
          ),
          findsOneWidget,
        );
      },
    );
  }
}
