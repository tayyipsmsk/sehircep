import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_widgets.dart';
import 'package:kentbag/screens/admin/department_management_screen.dart';
import 'package:kentbag/screens/admin/role_management_screen.dart';
import 'package:kentbag/screens/admin/user_management_screen.dart';

/// Sistem Yöneticisinin yönetim bölümü. Operasyon panelinin başlığındaki
/// "Yönetim" düğmesiyle açılır; her bölüm ilgili yetkiye sahipse görünür.
class AdminConsoleScreen extends StatelessWidget {
  const AdminConsoleScreen({super.key, required this.user});
  final AppUser user;

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: adminPage,
    appBar: AppBar(backgroundColor: adminPage, title: const Text('Yönetim')),
    body: ListenableBuilder(
      listenable: Listenable.merge([
        OrganizationStore.instance,
        AccessControl.instance,
      ]),
      builder: (context, _) {
        final org = OrganizationStore.instance;
        final users = org.users;
        final sections = <Widget>[
          if (user.can(Permission.manageUsers))
            AdminCard(
              key: const ValueKey('admin-users'),
              icon: Icons.group_outlined,
              title: 'Kullanıcılar',
              subtitle:
                  '${users.length} kullanıcı · '
                  '${users.where((u) => !u.active).length} pasif',
              onTap: () => _push(context, UserManagementScreen(user: user)),
            ),
          if (user.can(Permission.manageRoles))
            AdminCard(
              key: const ValueKey('admin-roles'),
              icon: Icons.verified_user_outlined,
              title: 'Roller ve Yetkiler',
              subtitle:
                  '${UserRole.values.length} rol · işlem bazında yetkiler',
              onTap: () => _push(context, RoleManagementScreen(user: user)),
            ),
          if (user.can(Permission.manageDepartments))
            AdminCard(
              key: const ValueKey('admin-departments'),
              icon: Icons.account_tree_outlined,
              title: 'Birimler ve Ekipler',
              subtitle: '${org.departments.length} birim',
              onTap: () =>
                  _push(context, DepartmentManagementScreen(user: user)),
            ),
        ];
        if (sections.isEmpty) return const NoPermissionView();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            const Text(
              'Kullanıcıları, rollerin yetkilerini ve belediye birimlerini '
              'tek yerden yönetin.',
              style: TextStyle(color: adminMuted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            for (final section in sections) ...[
              section,
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            const _DemoNotice(),
          ],
        );
      },
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFE2F1EE),
      borderRadius: BorderRadius.circular(13),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: adminTeal, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Demo oturumu: yönetim değişiklikleri uygulama açıkken geçerlidir; '
            'Firebase bağlantısıyla kalıcı hâle gelecektir.',
            style: TextStyle(color: adminInk, fontSize: 12, height: 1.3),
          ),
        ),
      ],
    ),
  );
}
