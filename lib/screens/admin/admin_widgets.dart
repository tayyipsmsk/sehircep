import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Yönetim ekranlarının ortak parçaları. Renkler ve kart dili uygulamanın
/// geri kalanıyla aynıdır ([AppBrand]); her rolün kendi vurgu rengi vardır.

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

/// Rol adını rolün rengiyle gösteren yuvarlak etiket.
class RoleBadge extends StatelessWidget {
  const RoleBadge(this.role, {super.key});
  final UserRole role;
  @override
  Widget build(BuildContext context) =>
      AdminTag(role.label, color: roleColor(role), filled: true);
}

/// Küçük, yuvarlak etiket (birim adı, "Pasif" gibi).
class AdminTag extends StatelessWidget {
  const AdminTag(
    this.label, {
    super.key,
    this.color = AppBrand.primaryDark,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: filled ? color.withValues(alpha: .1) : null,
      border: filled ? null : Border.all(color: color.withValues(alpha: .35)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );
}

/// Yönetim ekranlarında beyaz, ince kenarlı, dokunulabilir kart.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.iconColor = AppBrand.primaryDark,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        child: Row(
          children: [
            AdminIcon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing ??
                (onTap == null
                    ? null
                    : const Icon(
                        Icons.chevron_right_rounded,
                        color: AppBrand.muted,
                      )),
          ],
        ),
      ),
    ),
  );
}

/// Renkli, yumuşak zeminli kare ikon (rol renkleri için).
class AdminIcon extends StatelessWidget {
  const AdminIcon(
    this.icon, {
    super.key,
    this.color = AppBrand.primaryDark,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color == AppBrand.primaryDark
          ? AppBrand.softTint
          : color.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(icon, color: color, size: size * .52),
  );
}

/// Ekran başındaki kısa açıklama yazısı.
class AdminIntro extends StatelessWidget {
  const AdminIntro(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(color: AppBrand.muted, fontSize: 13, height: 1.35),
  );
}

/// Bölüm başlığı (ör. yetki grupları, form bölümleri).
class AdminSectionTitle extends StatelessWidget {
  const AdminSectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: AppBrand.ink,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Yetkisi olmayan kullanıcı bir yönetim ekranına ulaşırsa gösterilir.
class NoPermissionView extends StatelessWidget {
  const NoPermissionView({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: EmptyStateView(
      icon: Icons.lock_outline_rounded,
      title: 'Bu bölüme erişim yetkiniz yok.',
      message: 'Yetkiler Sistem Yöneticisi tarafından rol ekranından verilir.',
    ),
  );
}

/// Liste boşken gösterilen kart.
class AdminEmptyNotice extends StatelessWidget {
  const AdminEmptyNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: EdgeInsets.zero,
    child: EmptyStateView(icon: icon, title: title, message: message),
  );
}

/// Yönetim ekranlarındaki ana düğme (Kaydet, Oluştur).
class AdminPrimaryButton extends StatelessWidget {
  const AdminPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Kayıt sürerken düğme kapanır ve yerinde ilerleme göstergesi döner.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      backgroundColor: AppBrand.primary,
      disabledBackgroundColor: AppBrand.primary.withValues(alpha: .7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    );
    if (busy) {
      return FilledButton(
        onPressed: null,
        style: style,
        child: const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: Colors.white,
          ),
        ),
      );
    }
    return icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon),
            label: Text(label),
          );
  }
}

/// Yönetim ekranlarındaki "yeni ekle" düğmesi.
class AdminAddButton extends StatelessWidget {
  const AdminAddButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: onPressed,
    backgroundColor: AppBrand.primaryDark,
    foregroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    icon: Icon(icon),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}

/// Yönetim ekranlarındaki onay ve giriş pencereleri için ortak başlık stili.
Text adminDialogTitle(String text) => Text(
  text,
  style: const TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
);
