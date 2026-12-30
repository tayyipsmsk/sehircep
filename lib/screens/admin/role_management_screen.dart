// P-18.3 – Roller ve yetkiler

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/admin/admin_widgets.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Rollerin listesi; her rolün işlem bazında yetkileri buradan yönetilir.
class RoleManagementScreen extends StatelessWidget {
  const RoleManagementScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Roller ve Yetkiler'),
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
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    children: [
                      const AdminIntro(
                        'Bir role dokunarak hangi işlemleri yapabileceğini '
                        'belirleyin. Değişiklik kaydedilir ve o roldeki '
                        'kullanıcılara bir sonraki girişlerinde uygulanır.',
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
                  ),
                ),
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

  /// Yetki hemen değişir; kaydedilemezse geri alınır ve uyarı gösterilir.
  Future<void> _toggle(
    BuildContext context,
    Permission permission,
    bool enabled,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await OrganizationStore.instance.setPermission(
      role,
      permission,
      enabled,
    );
    if (error == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Permission>>{};
    for (final p in Permission.values) {
      groups.putIfAbsent(p.group, () => []).add(p);
    }
    final locked = AccessControl.isLocked(role);
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: screenAppBar(role.label),
      body: !user.can(Permission.manageRoles)
          ? const NoPermissionView()
          : ListenableBuilder(
              listenable: Listenable.merge([
                AccessControl.instance,
                OrganizationStore.instance,
              ]),
              builder: (context, _) {
                final access = AccessControl.instance;
                final members = OrganizationStore.instance.users
                    .where((u) => u.role == role)
                    .length;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                      children: [
                        AppPanel(
                          child: Row(
                            children: [
                              AdminIcon(
                                roleIcon(role),
                                color: roleColor(role),
                                size: 48,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      role.description,
                                      style: const TextStyle(
                                        color: AppBrand.ink,
                                        fontSize: 14,
                                        height: 1.3,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '$members kullanıcı · '
                                      '${access.permissionsOf(role).length} / '
                                      '${Permission.values.length} yetki açık',
                                      key: const ValueKey('role-summary'),
                                      style: const TextStyle(
                                        color: AppBrand.muted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (locked) ...[
                          const SizedBox(height: 12),
                          const OperationNotice(
                            icon: Icons.lock_outline_rounded,
                            text:
                                'Sistem Yöneticisi yetkileri kilitlidir; '
                                'yönetim erişiminin kaybedilmesini önlemek '
                                'için değiştirilemez.',
                          ),
                        ],
                        for (final entry in groups.entries) ...[
                          const SizedBox(height: 18),
                          AdminSectionTitle(entry.key),
                          Material(
                            color: AppBrand.card,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: AppBrand.cardBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                for (
                                  var i = 0;
                                  i < entry.value.length;
                                  i++
                                ) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      indent: 16,
                                      endIndent: 16,
                                      color: AppBrand.cardBorder,
                                    ),
                                  SwitchListTile(
                                    key: ValueKey(
                                      'perm-${entry.value[i].name}',
                                    ),
                                    value: access.can(role, entry.value[i]),
                                    onChanged: locked
                                        ? null
                                        : (value) => _toggle(
                                            context,
                                            entry.value[i],
                                            value,
                                          ),
                                    title: Text(
                                      entry.value[i].label,
                                      style: const TextStyle(
                                        color: AppBrand.ink,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const SampleNote(
                          'Değişiklik kaydedilir; o roldeki kullanıcılar yeni '
                          'yetkileri bir sonraki girişlerinde kullanır.',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
