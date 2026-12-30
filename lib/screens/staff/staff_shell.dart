// P-11.2 – Personel iskeleti ve talep bileşenleri

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/core/theme/role_style.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/session_store.dart' show initialsOf;
import 'package:sehircep/screens/profile/profile_support_screens.dart'
    show ChangePasswordScreen, PrivacyPermissionsScreen;
import 'package:sehircep/screens/profile/profile_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';
import 'package:sehircep/widgets/user_avatar.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Personel panellerinin (Birim Yöneticisi, Saha Ekibi, Sistem Yöneticisi,
/// Gözlemci) ortak iskeleti. Vatandaş ana sayfasıyla aynı marka çubuğunu,
/// kartları ve alt menü dilini kullanır; her rol kendi sekmelerini verir.

/// Alt menüdeki bir sekme. [builder], sekmeler arasında geçiş için
/// `select` fonksiyonunu alır.
class StaffTab {
  const StaffTab({
    required this.icon,
    required this.label,
    required this.builder,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final Widget Function(BuildContext context, ValueChanged<int> select) builder;

  /// Sıfırdan büyükse ikonun üstünde sayı olarak gösterilir.
  final int badge;
}

class StaffShell extends StatefulWidget {
  const StaffShell({super.key, required this.user, required this.tabs})
    : assert(tabs.length >= 2);

  final AppUser user;

  /// Son sekme her zaman "Hesabım" olmalıdır; üstteki profil düğmesi onu açar.
  final List<StaffTab> tabs;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _index = 0;

  /// Yetki değişince sekme eklenip kalkabilir; açık olan sekme korunur,
  /// kalktıysa ana sayfaya dönülür.
  @override
  void didUpdateWidget(StaffShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final open = oldWidget.tabs[_index].label;
    final index = widget.tabs.indexWhere((tab) => tab.label == open);
    _index = index < 0 ? 0 : index;
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _StaffTopBar(
            user: widget.user,
            onAccount: () => _select(widget.tabs.length - 1),
          ),
          const _TicketFeedStatus(),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                for (final tab in widget.tabs) tab.builder(context, _select),
              ],
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        color: AppBrand.card,
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
        child: Row(
          children: [
            for (var i = 0; i < widget.tabs.length; i++)
              _StaffNavItem(
                tab: widget.tabs[i],
                selected: i == _index,
                onTap: () => _select(i),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Talepler ilk kez yüklenirken ince bir çubuk, okunamazsa tekrar deneme
/// şeridi gösterir; her panelde aynıdır.
class _TicketFeedStatus extends StatelessWidget {
  const _TicketFeedStatus();

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.error case final message?) {
          return ErrorBanner(message: message, onRetry: store.retry);
        }
        if (!store.loading) return const SizedBox.shrink();
        return const LinearProgressIndicator(
          minHeight: 3,
          color: AppBrand.primary,
          backgroundColor: AppBrand.softTint,
          semanticsLabel: 'Talepler yükleniyor',
        );
      },
    );
  }
}

class _StaffTopBar extends StatelessWidget {
  const _StaffTopBar({required this.user, required this.onAccount});

  final AppUser user;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 8, 0),
    child: Row(
      children: [
        const SmartCityLogo(size: 32),
        const SizedBox(width: 8),
        // Marka adı her zaman tam görünür; unvan kalan yeri kullanır ve
        // çok dar ekranda kısaltılır.
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * .6),
                  child: const Text(
                    AppBrand.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SmartCityLogo.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: _RoleTitle(user.role)),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Hesabım',
          onPressed: onAccount,
          icon: UserAvatar(
            initials: initialsOf(user.name),
            role: user.role,
            userId: user.id,
          ),
        ),
      ],
    ),
  );
}

class _StaffNavItem extends StatelessWidget {
  const _StaffNavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final StaffTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.black87;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            decoration: BoxDecoration(
              color: selected ? AppBrand.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Badge(
                  isLabelVisible: tab.badge > 0,
                  backgroundColor: const Color(0xFFC44843),
                  label: Text('${tab.badge}'),
                  child: Icon(tab.icon, color: color, size: 24),
                ),
                const SizedBox(height: 3),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Vatandaş ana sayfasındaki gibi günün saatine göre selamlama ve tarih;
/// sağda rolün kısa bilgi kartı (ör. birim adı).
class StaffGreeting extends StatelessWidget {
  const StaffGreeting({
    super.key,
    required this.user,
    required this.badge,
    this.showDate = true,
  });

  final AppUser user;
  final Widget badge;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstName = user.name.trim().split(' ').first;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${greetingFor(now)}, $firstName',
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (showDate) ...[
                const SizedBox(height: 2),
                Text(
                  longDate(now),
                  style: const TextStyle(color: AppBrand.muted, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        badge,
      ],
    );
  }
}

/// Selamlamanın yanındaki küçük bilgi kartı (Vatandaş'taki hava durumu
/// kartıyla aynı biçim).
class StaffInfoBadge extends StatelessWidget {
  const StaffInfoBadge({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppBrand.primaryDark, size: 24),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 104),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // "Elektrik ve Aydınlatma" gibi uzun adlar ikinci satıra iner.
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 12.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppBrand.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Ana sayfalardaki bölüm başlığı; isteğe bağlı sağda bir bağlantı.
class StaffSectionHeading extends StatelessWidget {
  const StaffSectionHeading(
    this.title, {
    super.key,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 19,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            foregroundColor: AppBrand.primary,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(action!),
        ),
    ],
  );
}

/// Üst çubukta marka adının yanındaki unvan: kullanıcının rolü, rolün kendi
/// rengi ve ikonuyla (giriş ekranı ve Yönetim ekranlarındaki renklerle aynı).
class _RoleTitle extends StatelessWidget {
  const _RoleTitle(this.role);
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final color = roleColor(role);
    return Container(
      key: const ValueKey('staff-role-title'),
      padding: const EdgeInsets.fromLTRB(7, 3, 9, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(roleIcon(role), size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              role.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ana sayfanın en üstündeki koyu yeşil kart: rolün sizden beklenen asıl
/// işini sayılarla gösterir; kutulara dokununca ilgili liste açılır.
class StaffHighlightCard extends StatelessWidget {
  const StaffHighlightCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tiles,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<StaffHighlightTile> tiles;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(compact ? 14 : 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppBrand.primaryDark, AppBrand.primary],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .82),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 10 : 14),
        Row(
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _HighlightTile(tile: tiles[i], compact: compact),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

/// [StaffHighlightCard] içindeki sayı kutusu.
class StaffHighlightTile {
  const StaffHighlightTile({
    required this.key,
    required this.count,
    required this.label,
    required this.onTap,
  });

  final Key key;
  final int count;
  final String label;
  final VoidCallback onTap;
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({required this.tile, required this.compact});

  final StaffHighlightTile tile;
  final bool compact;

  @override
  Widget build(BuildContext context) => Material(
    key: tile.key,
    color: Colors.white.withValues(alpha: .13),
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: tile.onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 6, compact ? 8 : 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${tile.count}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 19 : 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tile.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: .85),
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Ana sayfalardaki sayı şeridi; Vatandaş ana sayfasındaki döviz şeridi
/// düzeninde, ince çizgilerle ayrılmış ve dokunulabilir değerler.
class StaffStatusStrip extends StatelessWidget {
  const StaffStatusStrip({
    super.key,
    required this.title,
    required this.items,
    this.compact = false,
  });

  final String title;
  final List<StaffStatusItem> items;

  /// Kısa ekranda başlık gizlenir ve boşluklar daralır.
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(14, compact ? 10 : 12, 14, compact ? 8 : 10),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) ...[
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                color: AppBrand.primaryDark,
                size: 18,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                Container(
                  width: 1,
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: AppBrand.cardBorder,
                ),
              _StatusCell(
                key: items[i].key,
                label: items[i].label,
                value: items[i].value,
                color: items[i].color,
                onTap: items[i].onTap,
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

/// [StaffStatusStrip] içindeki bir değer.
class StaffStatusItem {
  const StaffStatusItem({
    required this.key,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final Key key;
  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 20,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Tüm personel rollerinin "Hesabım" sekmesi: kişi kartı, rolün yetkileri,
/// şifre ve gizlilik ayarları, çıkış.
class StaffAccountView extends StatelessWidget {
  const StaffAccountView({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final AppUser user;
  final ValueChanged<BuildContext> onLogout;

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final department = user.department;
    return ListenableBuilder(
      listenable: AccessControl.instance,
      builder: (context, _) {
        final permissions = [
          for (final permission in Permission.values)
            if (user.can(permission)) permission,
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          children: [
            const Text(
              'Hesabım',
              style: TextStyle(
                color: AppBrand.ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Hesap bilgileriniz ve bu roldeki yetkileriniz',
              style: TextStyle(color: AppBrand.muted, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ProfileHeaderCard(
              userId: user.id,
              name: user.name,
              email: user.email,
              roleLabel: department == null
                  ? user.role.label
                  : '${user.role.label} · $department',
              initials: initialsOf(user.name),
              role: user.role,
            ),
            const SettingsGroupLabel('Yetkilerim'),
            AppPanel(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Column(
                children: [
                  if (permissions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Bu rol için tanımlı yetki yok.',
                        style: TextStyle(color: AppBrand.muted),
                      ),
                    ),
                  for (final permission in permissions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: AppBrand.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              permission.label,
                              style: const TextStyle(
                                color: AppBrand.ink,
                                fontSize: 13.5,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const SampleNote(
              'Yetkiler Sistem Yöneticisi tarafından rol ekranından belirlenir.',
            ),
            const SettingsGroupLabel('Hesap ve gizlilik'),
            SettingsGroup(
              children: [
                SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Şifre Değiştir',
                  subtitle: 'Hesabınızın güvenliği için',
                  onTap: () => _open(context, const ChangePasswordScreen()),
                ),
                SettingsTile(
                  icon: Icons.shield_outlined,
                  title: 'Gizlilik ve İzinler',
                  subtitle: 'Uygulama izinleri ve yasal metinler',
                  onTap: () => _open(context, const PrivacyPermissionsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LogoutButton(onPressed: () => onLogout(context)),
          ],
        );
      },
    );
  }
}
