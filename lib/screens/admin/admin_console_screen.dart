import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_widgets.dart';
import 'package:kentbag/screens/admin/department_management_screen.dart';
import 'package:kentbag/screens/admin/role_management_screen.dart';
import 'package:kentbag/screens/admin/user_management_screen.dart';
import 'package:kentbag/widgets/app_surfaces.dart';

/// Yönetim bölümü ayrı sayfa olarak. Kendi paneli henüz hazırlanmayan
/// roller, yönetim yetkisi verilmişse ortak paneldeki "Yönetim" düğmesiyle
/// buraya ulaşır.
class AdminConsoleScreen extends StatelessWidget {
  const AdminConsoleScreen({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Yönetim'),
    body: SafeArea(top: false, child: AdminManagementView(user: user)),
  );
}

/// Kullanıcılar, roller ve birimler bölümlerine giriş. Sistem Yöneticisi
/// panelinde "Yönetim" sekmesidir; her bölüm ilgili yetki varsa görünür.
class AdminManagementView extends StatelessWidget {
  const AdminManagementView({super.key, required this.user, this.title});

  final AppUser user;

  /// Verilirse en üstte büyük başlık olarak gösterilir (sekme).
  final String? title;

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      OrganizationStore.instance,
      AccessControl.instance,
      OperationsStore.instance,
    ]),
    builder: (context, _) {
      final org = OrganizationStore.instance;
      final users = org.users;
      final passive = users.where((u) => !u.active).length;
      final open = OperationsStore.instance.tickets
          .where((t) => t.status != OperationStatus.completed)
          .length;
      final sections = <Widget>[
        if (user.can(Permission.manageUsers))
          AdminCard(
            key: const ValueKey('admin-users'),
            icon: Icons.group_outlined,
            title: 'Kullanıcılar',
            subtitle:
                '${users.length} kullanıcı · '
                '${passive == 0 ? 'pasif hesap yok' : '$passive pasif'}',
            onTap: () => _push(context, UserManagementScreen(user: user)),
          ),
        if (user.can(Permission.manageRoles))
          AdminCard(
            key: const ValueKey('admin-roles'),
            icon: Icons.verified_user_outlined,
            title: 'Roller ve Yetkiler',
            subtitle: '${UserRole.values.length} rol · işlem bazında yetkiler',
            onTap: () => _push(context, RoleManagementScreen(user: user)),
          ),
        if (user.can(Permission.manageDepartments))
          AdminCard(
            key: const ValueKey('admin-departments'),
            icon: Icons.account_tree_outlined,
            title: 'Birimler ve Ekipler',
            subtitle: '${org.departments.length} birim · $open açık talep',
            onTap: () => _push(context, DepartmentManagementScreen(user: user)),
          ),
      ];
      if (sections.isEmpty) return const NoPermissionView();
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            children: [
              if (title != null) ...[
                const SizedBox(height: 8),
                Text(
                  title!,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              const AdminIntro(
                'Kullanıcıları, rollerin yetkilerini ve belediye birimlerini '
                'tek yerden yönetin.',
              ),
              const SizedBox(height: 14),
              for (final section in sections) ...[
                section,
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 6),
              const SampleNote(
                'Yönetim değişiklikleri şimdilik yalnızca bu oturumda saklanır; '
                'Firebase bağlantısıyla kalıcı hâle gelecek.',
              ),
            ],
          ),
        ),
      );
    },
  );
}
