// P-17.2 – Profil ve Ayarlar ekranı

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/models/user_role.dart';
import 'package:sehircep/screens/profile/profile_photo.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Profil ve ayar ekranlarında ortak kullanılan parçalar.

/// Ayar grubunun üstündeki küçük başlık, ör. "Hesap".
class SettingsGroupLabel extends StatelessWidget {
  const SettingsGroupLabel(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
    child: Text(
      title,
      style: const TextStyle(
        color: AppBrand.muted,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: .2,
      ),
    ),
  );
}

/// Satırları ince çizgilerle ayrılmış tek bir beyaz kart.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.children,
    this.dividerIndent = 68,
  });

  final List<Widget> children;

  /// Ayırıcı çizginin soldan boşluğu; ikonsuz satırlarda daha küçük verilir.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Divider(
              height: 1,
              thickness: 1,
              indent: dividerIndent,
              color: AppBrand.cardBorder,
            ),
          children[i],
        ],
      ],
    ),
  );
}

/// İkon, başlık, kısa açıklama ve ok işaretinden oluşan ayar satırı.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Verilmezse sağda ok işareti gösterilir.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
      child: Row(
        children: [
          TintedIcon(icon, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          trailing ??
              const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
        ],
      ),
    ),
  );
}

/// Kaydet / Güncelle gibi formların ana düğmesi.
class ProfileSubmitButton extends StatelessWidget {
  const ProfileSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Kayıt sürerken düğme kilitlenir ve yükleniyor göstergesi çıkar.
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppBrand.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(label),
    ),
  );
}

/// Profil ekranlarında kısa bilgi ya da hata mesajı.
void showProfileInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Profil ve Hesabım ekranlarının üstündeki kişi kartı: profil fotoğrafı ya da
/// baş harf, ad, e-posta ve rol etiketi.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.userId,
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.initials,
    required this.role,
  });

  final String userId;
  final String name;
  final String email;
  final String roleLabel;
  final String initials;

  /// Baş harfin ve unvanın rengi bu türden gelir.
  final UserRole role;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        ProfilePhotoButton(userId: userId, initials: initials, role: role),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppBrand.muted, fontSize: 13),
                ),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: roleColor(role).withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(roleIcon(role), size: 14, color: roleColor(role)),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        roleLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: roleColor(role),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Diğer seçeneklerden ayrı duran kırmızı yazılı çıkış düğmesi.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const _red = Color(0xFFB3261E);

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: _red,
        backgroundColor: AppBrand.card,
        side: const BorderSide(color: AppBrand.cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Çıkış Yap'),
    ),
  );
}
