// P-3.1 – Kullanıcı, rol ve yetki

import 'package:flutter/foundation.dart';

import 'package:sehircep/models/user_role.dart';

export 'package:sehircep/models/user_role.dart';

/// Uygulamada oturum açmış (veya yönetim ekranında listelenen) kullanıcı.
@immutable
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.department,
    this.active = true,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// Birim Yöneticisi için yönettiği birim, Saha Ekibi için bağlı olduğu ekip.
  /// Birimi olmayan saha görevlisi bütün ekiplerin görevlerini görür.
  final String? department;
  final bool active;

  AppUser copyWith({
    String? name,
    String? email,
    UserRole? role,
    String? department,
    bool clearDepartment = false,
    bool? active,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    department: clearDepartment ? null : department ?? this.department,
    active: active ?? this.active,
  );
}
