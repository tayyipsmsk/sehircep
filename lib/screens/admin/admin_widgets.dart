import 'package:flutter/material.dart';

import 'package:kentbag/models/app_user.dart';

// Yönetim ekranları yönetici panelinin renklerini ve kart dilini kullanır.
const adminTeal = Color(0xFF07575E);
const adminInk = Color(0xFF14383B);
const adminMuted = Color(0xFF647779);
const adminPage = Color(0xFFF2F7F6);

Color roleColor(UserRole role) => switch (role) {
  UserRole.systemAdmin => const Color(0xFF7A3E8E),
  UserRole.unitManager => adminTeal,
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

class RoleBadge extends StatelessWidget {
  const RoleBadge(this.role, {super.key});
  final UserRole role;
  @override
  Widget build(BuildContext context) {
    final color = roleColor(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Yönetim ekranlarında beyaz, yuvarlak köşeli tıklanabilir kart.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor = adminTeal,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: adminInk,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: adminMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            ?trailing ??
                (onTap == null
                    ? null
                    : const Icon(
                        Icons.chevron_right_rounded,
                        color: adminMuted,
                      )),
          ],
        ),
      ),
    ),
  );
}

/// Yetkisi olmayan kullanıcı bir yönetim ekranına ulaşırsa gösterilir.
class NoPermissionView extends StatelessWidget {
  const NoPermissionView({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded, color: adminMuted, size: 40),
          SizedBox(height: 10),
          Text(
            'Bu bölüme erişim yetkiniz yok.',
            textAlign: TextAlign.center,
            style: TextStyle(color: adminInk, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class AdminEmptyNotice extends StatelessWidget {
  const AdminEmptyNotice(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Text(text, style: const TextStyle(color: adminMuted)),
  );
}
