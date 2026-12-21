import 'package:flutter/foundation.dart';

import 'package:sehircep/models/user_role.dart';

const _defaultPermissions = <UserRole, Set<Permission>>{
  UserRole.systemAdmin: {
    Permission.viewAllTickets,
    Permission.assignTickets,
    Permission.reviewTickets,
    Permission.viewStatistics,
    Permission.manageUsers,
    Permission.manageRoles,
    Permission.manageDepartments,
  },
  UserRole.unitManager: {
    Permission.viewDepartmentTickets,
    Permission.assignTickets,
    Permission.reviewTickets,
    Permission.viewStatistics,
  },
  UserRole.fieldTeam: {Permission.viewTeamTasks, Permission.workOnTasks},
  UserRole.citizen: {Permission.createRequests, Permission.supportReports},
  UserRole.observer: {Permission.viewAllTickets, Permission.viewStatistics},
};

/// Merkezi rol–yetki tablosu. Sistem Yöneticisi rol ekranından değiştirir;
/// tüm ekranlar değişikliği anında görür. Firestore'a geçişte bu tablo
/// `roles` koleksiyonundan okunacak ve Security Rules da aynı tabloyu
/// uygulayacaktır.
class AccessControl extends ChangeNotifier {
  AccessControl._() {
    reset();
  }

  static final AccessControl instance = AccessControl._();

  final Map<UserRole, Set<Permission>> _permissions = {};

  /// Sistem Yöneticisinin yetkileri kilitlidir; kimse yönetim erişimini
  /// kaybedip sistemi kilitleyemez.
  static bool isLocked(UserRole role) => role == UserRole.systemAdmin;

  Set<Permission> permissionsOf(UserRole role) =>
      Set.unmodifiable(_permissions[role] ?? const <Permission>{});

  bool can(UserRole role, Permission permission) =>
      _permissions[role]?.contains(permission) ?? false;

  bool setPermission(UserRole role, Permission permission, bool enabled) {
    if (isLocked(role)) return false;
    final set = _permissions.putIfAbsent(role, () => <Permission>{});
    final changed = enabled ? set.add(permission) : set.remove(permission);
    if (changed) notifyListeners();
    return changed;
  }

  void reset() {
    _permissions
      ..clear()
      ..addAll({
        for (final entry in _defaultPermissions.entries)
          entry.key: {...entry.value},
      });
    notifyListeners();
  }
}
