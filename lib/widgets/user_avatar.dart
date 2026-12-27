import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/models/user_role.dart';

/// Kullanıcının baş harfini kendi türünün rengiyle gösteren daire. Üst
/// çubuktaki unvan etiketiyle aynı rengi ve aynı açık zemini kullanır.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    required this.role,
    this.radius = 18,
  });

  final String initials;
  final UserRole role;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = roleColor(role);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: .1),
      foregroundColor: color,
      child: Text(
        initials,
        style: TextStyle(fontSize: radius * .85, fontWeight: FontWeight.w800),
      ),
    );
  }
}
