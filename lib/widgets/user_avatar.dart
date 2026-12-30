// P-17.3 – Profil fotoğrafı

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/models/user_role.dart';
import 'package:sehircep/providers/profile_store.dart';

/// Kullanıcının profil fotoğrafı; fotoğraf yoksa baş harfi, kendi türünün
/// rengiyle. Üst çubuktaki unvan etiketiyle aynı rengi ve aynı açık zemini
/// kullanır.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    required this.role,
    this.userId,
    this.radius = 18,
  });

  final String initials;
  final UserRole role;

  /// Oturumdaki kullanıcının kimliği. Fotoğrafı yalnızca sahibi gördüğünden
  /// başka kullanıcılar için verilmez.
  final String? userId;
  final double radius;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ProfileStore.instance,
    builder: (context, _) {
      final color = roleColor(role);
      final photo = userId == null
          ? null
          : ProfileStore.instance.photoOf(userId!);
      return CircleAvatar(
        radius: radius,
        backgroundColor: color.withValues(alpha: .1),
        foregroundColor: color,
        foregroundImage: photo == null ? null : MemoryImage(photo),
        child: Text(
          initials,
          style: TextStyle(fontSize: radius * .85, fontWeight: FontWeight.w800),
        ),
      );
    },
  );
}
