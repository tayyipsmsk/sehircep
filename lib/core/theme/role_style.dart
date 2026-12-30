// P-2.1 – Marka ve tema

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/user_role.dart';

/// Kullanıcı türlerinin renk ve simgeleri. Unvan etiketi, baş harf dairesi ve
/// yönetim ekranları aynı rengi buradan alır.
Color roleColor(UserRole role) => switch (role) {
  UserRole.systemAdmin => const Color(0xFF7A3E8E),
  UserRole.unitManager => AppBrand.primaryDark,
  UserRole.fieldTeam => const Color(0xFF977006),
  UserRole.citizen => const Color(0xFF32698A),
  UserRole.observer => const Color(0xFF5A6B6D),
};

IconData roleIcon(UserRole role) => switch (role) {
  UserRole.systemAdmin => Icons.admin_panel_settings_outlined,
  UserRole.unitManager => Icons.account_tree_outlined,
  UserRole.fieldTeam => Icons.engineering_outlined,
  UserRole.citizen => Icons.person_outline_rounded,
  UserRole.observer => Icons.visibility_outlined,
};
