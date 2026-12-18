import 'package:flutter/material.dart';

import 'package:kentbag/core/navigation.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/funeral_requests_store.dart'
    show clearFuneralRequests;
import 'package:kentbag/providers/infrastructure_requests_store.dart'
    show clearInfrastructureRequests;
import 'package:kentbag/providers/profile_store.dart';
import 'package:kentbag/providers/session_store.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart'
    show CitizenHomeScreen;
import 'package:kentbag/screens/citizen/citizen_map.dart' show CitizenMapScreen;
import 'package:kentbag/screens/citizen/infrastructure_report.dart'
    show InfrastructureReportScreen;
import 'package:kentbag/screens/citizen/my_requests_screen.dart';
import 'package:kentbag/screens/profile/profile_support_screens.dart'
    show ChangePasswordScreen, PrivacyPermissionsScreen, HelpSupportScreen;
import 'package:kentbag/screens/profile/profile_widgets.dart';
import 'package:kentbag/widgets/app_surfaces.dart';
import 'package:kentbag/widgets/turkish_phone_formatter.dart';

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
  late String _name = widget.name;
  String _email = SessionStore.instance.user?.email ?? '';

  /// Profil bilgileri hesaba göre tutulur; oturum yoksa (testler) yerel anahtar.
  String get _userId => SessionStore.instance.user?.id ?? 'local';

  bool get _isCitizen => widget.roleLabel == 'Vatandaş hesabı';

  Future<void> _openPersonalInformation() async {
    final details = ProfileStore.instance.detailsOf(_userId);
    final result = await Navigator.of(context).push<_ProfileValues>(
      MaterialPageRoute<_ProfileValues>(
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
    if (!mounted || result == null) return;
    ProfileStore.instance.save(
      _userId,
      details.copyWith(phone: result.phone, district: result.district),
    );
    SessionStore.instance.updateProfile(name: result.name, email: result.email);
    setState(() {
      _name = result.name;
      _email = result.email;
    });
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _logout() {
    clearFuneralRequests();
    clearInfrastructureRequests();
    returnToLogin(context);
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
              listenable: ProfileStore.instance,
              builder: (context, _) {
                final details = ProfileStore.instance.detailsOf(_userId);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    _ProfileHeader(
                      name: _name,
                      email: _email,
                      roleLabel: widget.roleLabel,
                      initials: _name.trim().isEmpty
                          ? widget.initials
                          : initialsOf(_name),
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
                    _LogoutButton(onPressed: _logout),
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.initials,
  });

  final String name;
  final String email;
  final String roleLabel;
  final String initials;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: AppBrand.primaryDark,
          foregroundColor: Colors.white,
          child: Text(
            initials,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
        ),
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
                  color: AppBrand.softTint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: AppBrand.primaryDark,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        roleLabel,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppBrand.primaryDark,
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

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onPressed});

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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(
      _ProfileValues(
        name: _name.text.trim(),
        email: _email.text.trim().toLowerCase(),
        phone: _phone.text.trim(),
        district: _district.text.trim(),
      ),
    );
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
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'E-posta adresi',
                    hintText: 'ornek@eposta.com',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return 'E-posta adresinizi girin.';
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$')
                            .hasMatch(email)
                        ? null
                        : 'Geçerli bir e-posta adresi girin.';
                  },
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
                const SizedBox(height: 14),
                const SampleNote(
                  'Bilgiler şimdilik uygulama açık kaldığı sürece saklanır.',
                ),
                const SizedBox(height: 22),
                ProfileSubmitButton(
                  label: 'Değişiklikleri Kaydet',
                  onPressed: _save,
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
                          onChanged: (value) => ProfileStore.instance
                              .setNotification(userId, topic, value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const SampleNote(
                    'Bildirim gönderimi, altyapı bağlandığında bu tercihlere göre başlayacak.',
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
                        onTap: () => push(const InfrastructureReportScreen()),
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
