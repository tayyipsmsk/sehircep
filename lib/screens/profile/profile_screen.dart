// P-17.2 – Profil ve Ayarlar ekranı

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/user_role.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart'
    show CitizenHomeScreen;
import 'package:sehircep/screens/citizen/citizen_map.dart'
    show CitizenMapScreen;
import 'package:sehircep/screens/citizen/infrastructure_report.dart'
    show InfrastructureReportScreen;
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/profile/profile_support_screens.dart'
    show ChangePasswordScreen, PrivacyPermissionsScreen, HelpSupportScreen;
import 'package:sehircep/screens/profile/profile_widgets.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/turkish_phone_formatter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.name,
    required this.roleLabel,
    required this.initials,
  });

  final String name;
  final String roleLabel;
  final String initials;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _savedName = widget.name;
  final String _email = SessionStore.instance.user?.email ?? '';

  /// Oturumdaki güncel ad; başka bir ekranda değiştiyse o görünür.
  String get _name => SessionStore.instance.user?.name ?? _savedName;

  /// Profil bilgileri hesaba göre tutulur; oturum yoksa (testler) yerel anahtar.
  String get _userId => SessionStore.instance.user?.id ?? 'local';

  bool get _isCitizen => widget.roleLabel == 'Vatandaş hesabı';

  Future<void> _openPersonalInformation() async {
    final details = ProfileStore.instance.detailsOf(_userId);
    // Ekran bilgileri Firestore'a kaydedip yeni adı döner.
    final savedName = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => _PersonalInformationScreen(
          initial: _ProfileValues(
            name: _name,
            email: _email,
            phone: details.phone,
            district: details.district,
          ),
        ),
      ),
    );
    if (!mounted || savedName == null) return;
    setState(() => _savedName = savedName);
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: screenAppBar('Profil ve Ayarlar'),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: Listenable.merge([
                ProfileStore.instance,
                SessionStore.instance,
              ]),
              builder: (context, _) {
                final details = ProfileStore.instance.detailsOf(_userId);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    ProfileHeaderCard(
                      userId: _userId,
                      name: _name,
                      email: _email,
                      roleLabel: widget.roleLabel,
                      initials: _name.trim().isEmpty
                          ? widget.initials
                          : initialsOf(_name),
                      role: UserRole.citizen,
                    ),
                    const SettingsGroupLabel('Hesap'),
                    SettingsGroup(
                      children: [
                        SettingsTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Kişisel Bilgiler',
                          subtitle: 'Ad, e-posta, telefon ve mahalle',
                          onTap: _openPersonalInformation,
                        ),
                        SettingsTile(
                          icon: Icons.lock_outline_rounded,
                          title: 'Şifre Değiştir',
                          subtitle: 'Hesabınızın güvenliği için',
                          onTap: () => _open(const ChangePasswordScreen()),
                        ),
                      ],
                    ),
                    const SettingsGroupLabel('Tercihler'),
                    SettingsGroup(
                      children: [
                        SettingsTile(
                          icon: Icons.notifications_none_rounded,
                          title: 'Bildirim Tercihleri',
                          subtitle: _notificationSummary(details),
                          onTap: () => _open(
                            _NotificationPreferencesScreen(userId: _userId),
                          ),
                        ),
                        SettingsTile(
                          icon: Icons.shield_outlined,
                          title: 'Gizlilik ve İzinler',
                          subtitle: 'Uygulama izinleri ve yasal metinler',
                          onTap: () => _open(const PrivacyPermissionsScreen()),
                        ),
                      ],
                    ),
                    const SettingsGroupLabel('Destek'),
                    SettingsGroup(
                      children: [
                        SettingsTile(
                          icon: Icons.help_outline_rounded,
                          title: 'Yardım ve Destek',
                          subtitle: 'Sık sorulan sorular ve iletişim',
                          onTap: () => _open(const HelpSupportScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LogoutButton(onPressed: () => returnToLogin(context)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: _isCitizen ? const _ProfileBottomBar() : null,
    );
  }

  static String _notificationSummary(ProfileDetails details) {
    final enabled = details.enabledCount;
    if (enabled == 0) return 'Tüm bildirimler kapalı';
    if (enabled == NotificationTopic.values.length) {
      return 'Tüm bildirimler açık';
    }
    return '$enabled bildirim türü açık';
  }
}

class _ProfileValues {
  const _ProfileValues({
    required this.name,
    required this.email,
    required this.phone,
    required this.district,
  });
  final String name;
  final String email;
  final String phone;
  final String district;
}

class _PersonalInformationScreen extends StatefulWidget {
  const _PersonalInformationScreen({required this.initial});
  final _ProfileValues initial;

  @override
  State<_PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState
    extends State<_PersonalInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _phone = TextEditingController(text: widget.initial.phone);
  late final _district = TextEditingController(text: widget.initial.district);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _district.dispose();
    super.dispose();
  }

  bool _busy = false;

  /// Ad, telefon ve mahalle Firestore'daki `users` belgesine yazılır.
  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final userId = SessionStore.instance.user?.id ?? 'local';
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      await SessionStore.instance.saveProfile(
        name: name,
        details: ProfileStore.instance
            .detailsOf(userId)
            .copyWith(
              phone: _phone.text.trim(),
              district: _district.text.trim(),
            ),
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      showProfileInfo(context, failure.message);
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(name);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Bilgileriniz güncellendi.')),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Kişisel Bilgiler'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                const Text(
                  'Bilgilerinizin güncel olması, talepleriniz hakkında size doğru şekilde ulaşmamızı sağlar.',
                  style: TextStyle(color: AppBrand.muted, height: 1.4),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Ad ve soyad',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ad ve soyad girin.'
                      : null,
                ),
                const SizedBox(height: 14),
                // E-posta giriş bilgisidir; burada değiştirilemez.
                TextFormField(
                  controller: _email,
                  readOnly: true,
                  enableInteractiveSelection: false,
                  style: const TextStyle(color: AppBrand.muted),
                  decoration: const InputDecoration(
                    labelText: 'E-posta adresi',
                    helperText:
                        'Giriş için kullandığınız adres değiştirilemez.',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                    suffixIcon: Icon(Icons.lock_outline_rounded, size: 18),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [TurkishPhoneFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Telefon numarası',
                    hintText: '0 5XX XXX XX XX',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final input = value?.trim() ?? '';
                    return input.isEmpty || isTurkishMobile(input)
                        ? null
                        : '0 5XX XXX XX XX biçiminde bir cep telefonu girin.';
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _district,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Mahalle',
                    hintText: 'Örn. Cumhuriyet Mahallesi',
                    prefixIcon: Icon(Icons.home_work_outlined),
                  ),
                ),
                const SizedBox(height: 22),
                ProfileSubmitButton(
                  label: 'Değişiklikleri Kaydet',
                  onPressed: _save,
                  busy: _busy,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _NotificationPreferencesScreen extends StatelessWidget {
  const _NotificationPreferencesScreen({required this.userId});

  final String userId;

  static const _icons = <NotificationTopic, IconData>{
    NotificationTopic.requestStatus: Icons.assignment_turned_in_outlined,
    NotificationTopic.announcements: Icons.campaign_outlined,
    NotificationTopic.events: Icons.event_outlined,
    NotificationTopic.nearby: Icons.location_on_outlined,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar('Bildirim Tercihleri'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: ProfileStore.instance,
            builder: (context, _) {
              final details = ProfileStore.instance.detailsOf(userId);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  const Text(
                    'Hangi konularda bildirim almak istediğinizi seçin.',
                    style: TextStyle(color: AppBrand.muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  SettingsGroup(
                    children: [
                      for (final topic in NotificationTopic.values)
                        SwitchListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            14,
                            6,
                            10,
                            6,
                          ),
                          secondary: TintedIcon(_icons[topic]!, size: 40),
                          title: Text(
                            topic.title,
                            style: const TextStyle(
                              color: AppBrand.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            topic.description,
                            style: const TextStyle(
                              color: AppBrand.muted,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                          value: details.isOn(topic),
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppBrand.primary,
                          onChanged: (value) async {
                            try {
                              await ProfileStore.instance.setNotification(
                                userId,
                                topic,
                                value,
                              );
                            } on AppFailure catch (failure) {
                              if (context.mounted) {
                                showProfileInfo(context, failure.message);
                              }
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const SampleNote(
                    'Kapattığınız konuların bildirimleri, Bildirimler ekranında gösterilmez.',
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _ProfileBottomBar extends StatelessWidget {
  const _ProfileBottomBar();

  @override
  Widget build(BuildContext context) {
    void push(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
        child: Row(
          children: [
            _NavItem(
              icon: Icons.home_outlined,
              label: 'Ana sayfa',
              onTap: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const CitizenHomeScreen(),
                ),
                (route) => false,
              ),
            ),
            _NavItem(
              icon: Icons.map_outlined,
              label: 'Harita',
              onTap: () => push(const CitizenMapScreen()),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: 'Arıza Bildir',
                    child: Material(
                      color: AppBrand.primaryDark,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => requireSignIn(
                          context,
                          reason: SignInReason.report,
                          permission: Permission.createRequests,
                          action: () =>
                              push(const InfrastructureReportScreen()),
                        ),
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(
                            Icons.add_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text('Arıza Bildir', style: TextStyle(fontSize: 10)),
                ],
              ),
            ),
            _NavItem(
              icon: Icons.format_list_bulleted_rounded,
              label: 'İşlemlerim',
              onTap: () => push(const MyRequestsScreen()),
            ),
            _NavItem(
              icon: Icons.person_rounded,
              label: 'Profil',
              onTap: () {},
              selected: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? AppBrand.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.black87,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
