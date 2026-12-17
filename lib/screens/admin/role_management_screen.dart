import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_widgets.dart';

/// Rollerin listesi; her rolün işlem bazında yetkileri buradan yönetilir.
class RoleManagementScreen extends StatelessWidget {
  const RoleManagementScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: adminPage,
    appBar: AppBar(
      backgroundColor: adminPage,
      title: const Text('Roller ve Yetkiler'),
    ),
    body: !user.can(Permission.manageRoles)
        ? const NoPermissionView()
        : ListenableBuilder(
            listenable: Listenable.merge([
              AccessControl.instance,
              OrganizationStore.instance,
            ]),
            builder: (context, _) {
              final access = AccessControl.instance;
              final users = OrganizationStore.instance.users;
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  const Text(
                    'Bir role dokunarak hangi işlemleri yapabileceğini belirleyin. '
                    'Değişiklik o roldeki tüm kullanıcılara anında uygulanır.',
                    style: TextStyle(color: adminMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  for (final role in UserRole.values) ...[
                    AdminCard(
                      key: ValueKey('role-${role.name}'),
                      icon: roleIcon(role),
                      iconColor: roleColor(role),
                      title: role.label,
                      subtitle:
                          '${users.where((u) => u.role == role).length} kullanıcı · '
                          '${access.permissionsOf(role).length} yetki'
                          '${AccessControl.isLocked(role) ? ' · kilitli' : ''}',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              RolePermissionsScreen(user: user, role: role),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
  );
}

/// Tek bir rolün yetki anahtarları, gruplara ayrılmış hâlde.
class RolePermissionsScreen extends StatelessWidget {
  const RolePermissionsScreen({
    super.key,
    required this.user,
    required this.role,
  });
  final AppUser user;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Permission>>{};
    for (final p in Permission.values) {
      groups.putIfAbsent(p.group, () => []).add(p);
    }
    final locked = AccessControl.isLocked(role);
    return Scaffold(
      backgroundColor: adminPage,
      appBar: AppBar(backgroundColor: adminPage, title: Text(role.label)),
      body: !user.can(Permission.manageRoles)
          ? const NoPermissionView()
          : ListenableBuilder(
              listenable: AccessControl.instance,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  Text(
                    role.description,
                    style: const TextStyle(color: adminMuted, fontSize: 13),
                  ),
                  if (locked) ...[
                    const SizedBox(height: 10),
                    const AdminEmptyNotice(
                      'Sistem Yöneticisi yetkileri kilitlidir; yönetim '
                      'erişiminin kaybedilmesini önlemek için değiştirilemez.',
                    ),
                  ],
                  for (final entry in groups.entries) ...[
                    const SizedBox(height: 16),
                    Text(
                      entry.key,
                      style: const TextStyle(
                        color: adminInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final permission in entry.value)
                            SwitchListTile(
                              key: ValueKey('perm-${permission.name}'),
                              value: AccessControl.instance.can(
                                role,
                                permission,
                              ),
                              onChanged: locked
                                  ? null
                                  : (value) => AccessControl.instance
                                        .setPermission(role, permission, value),
                              title: Text(
                                permission.label,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
