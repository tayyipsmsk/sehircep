import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/operation_ticket.dart';
import 'package:sehircep/providers/access_control.dart';

export 'package:sehircep/models/app_user.dart';
export 'package:sehircep/providers/access_control.dart';

/// Yetki kontrolü merkezi [AccessControl] tablosu üzerinden yapılır.
extension UserPermissions on AppUser {
  bool can(Permission permission) =>
      active && AccessControl.instance.can(role, permission);
}

/// Talebin sorumlu birimi. Atama yapıldıysa atanan birim esastır.
String responsibleDepartment(OperationTicket ticket) {
  if (ticket.assignedTeam.isNotEmpty) return ticket.assignedTeam;
  return suggestedDepartment(ticket);
}

/// Yönetici atama ekranında önerilen birim. Bildirimlerde kategorinin bağlı
/// olduğu birimdir (`report_categories`).
String suggestedDepartment(OperationTicket ticket) =>
    ticket.kind == OperationKind.funeral
    ? 'Cenaze Hizmetleri'
    : ticket.department;

/// Kullanıcının bir talebi görüp göremeyeceği. Görünürlük rol adına göre değil,
/// rolün sahip olduğu görüntüleme yetkisine göre belirlenir.
bool canViewTicket(AppUser user, OperationTicket ticket) {
  if (!user.active) return false;
  if (user.can(Permission.viewAllTickets)) return true;
  if (user.can(Permission.viewDepartmentTickets) &&
      user.department != null &&
      responsibleDepartment(ticket) == user.department) {
    return true;
  }
  if (user.can(Permission.viewTeamTasks) && ticket.assignedTeam.isNotEmpty) {
    return user.department == null || ticket.assignedTeam == user.department;
  }
  return false;
}

/// İşlem yetkisi: hem yetki hem de talebi görme hakkı gerekir. Böylece bir
/// birim yöneticisi başka birimin talebinde işlem yapamaz.
bool canActOnTicket(AppUser user, OperationTicket ticket, Permission action) =>
    user.can(action) && canViewTicket(user, ticket);
