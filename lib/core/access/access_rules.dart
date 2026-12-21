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

/// Kategoriye göre talebin sorumlu birimi. Atama yapıldıysa atanan birim esastır.
String responsibleDepartment(OperationTicket ticket) {
  if (ticket.assignedTeam.isNotEmpty) return ticket.assignedTeam;
  return suggestedDepartment(ticket);
}

/// Yönetici atama ekranındaki kategori → birim önerisi.
String suggestedDepartment(OperationTicket ticket) {
  if (ticket.kind == OperationKind.funeral) return 'Cenaze Hizmetleri';
  final category = ticket.category.toLowerCase();
  if (category.contains('aydınlatma') || category.contains('elektrik')) {
    return 'Elektrik ve Aydınlatma';
  }
  if (category.contains('çöp') ||
      category.contains('temizlik') ||
      category.contains('çevre')) {
    return 'Temizlik İşleri';
  }
  if (category.contains('su') || category.contains('kanal')) {
    return 'Su ve Kanalizasyon';
  }
  if (category.contains('park') ||
      category.contains('bahçe') ||
      category.contains('yeşil')) {
    return 'Park ve Bahçeler';
  }
  if (category.contains('hayvan')) return 'Veteriner İşleri';
  return 'Fen İşleri';
}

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
