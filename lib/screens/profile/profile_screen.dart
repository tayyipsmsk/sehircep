import 'package:flutter/material.dart';

import 'package:kentbag/screens/citizen/citizen_home.dart' show CitizenHomeScreen;
import 'package:kentbag/screens/citizen/citizen_map.dart' show CitizenMapScreen;
import 'package:kentbag/providers/funeral_requests_store.dart' show clearFuneralRequests;
import 'package:kentbag/screens/citizen/infrastructure_report.dart' show InfrastructureReportScreen;
import 'package:kentbag/providers/infrastructure_requests_store.dart' show clearInfrastructureRequests;
import 'package:kentbag/screens/auth/login_screen.dart';
import 'package:kentbag/screens/citizen/my_requests_screen.dart';
import 'package:kentbag/screens/profile/profile_support_screens.dart'
    show ChangePasswordScreen, PrivacyPermissionsScreen, HelpSupportScreen;

const _petrol = Color(0xFF07575E);
const _background = Color(0xFFF7FAFA);
const _muted = Color(0xFF627576);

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
  String _email = '';
  String _phone = '';
  String _district = '';
  final Map<String, bool> _preferences = {
    'Talep durumu': true,
    'Duyuru ve kesintiler': true,
    'Etkinlikler': false,
    'Yakınımdaki gelişmeler': true,
  };

  bool get _isCitizen => widget.roleLabel == 'Vatandaş hesabı';

  Future<void> _openPersonalInformation() async {
    final result = await Navigator.of(context).push<_ProfileValues>(
      MaterialPageRoute<_ProfileValues>(
        builder: (_) => _PersonalInformationScreen(
          initial: _ProfileValues(
            name: _name,
            email: _email,
            phone: _phone,
            district: _district,
          ),
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _name = result.name;
      _email = result.email;
      _phone = result.phone;
      _district = result.district;
    });
  }

  Future<void> _openNotificationPreferences() async {
    final result = await Navigator.of(context).push<Map<String, bool>>(
      MaterialPageRoute<Map<String, bool>>(
        builder: (_) => _NotificationPreferencesScreen(initial: _preferences),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _preferences
        ..clear()
        ..addAll(result);
    });
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _logout() {
    clearFuneralRequests();
    clearInfrastructureRequests();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        title: const Text(
          'Profil ve Ayarlar',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                'ŞEHİR',
                style: TextStyle(color: _petrol, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: _petrol,
                      foregroundColor: Colors.white,
                      child: Text(
                        _name.trim().isEmpty
                            ? widget.initials
                            : _name.trim().characters.first.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _name,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.roleLabel,
                            style: const TextStyle(color: _muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _ProfileRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Kişisel Bilgiler',
                  onTap: _openPersonalInformation,
                ),
                _ProfileRow(
                  icon: Icons.lock_outline_rounded,
                  label: 'Şifre Değiştir',
                  onTap: () => _open(const ChangePasswordScreen()),
                ),
                _ProfileRow(
                  icon: Icons.notifications_none_rounded,
                  label: 'Bildirim Tercihleri',
                  onTap: _openNotificationPreferences,
                ),
                _ProfileRow(
                  icon: Icons.shield_outlined,
                  label: 'Gizlilik ve İzinler',
                  onTap: () => _open(const PrivacyPermissionsScreen()),
                ),
                _ProfileRow(
                  icon: Icons.help_outline_rounded,
                  label: 'Yardım ve Destek',
                  onTap: () => _open(const HelpSupportScreen()),
                ),
                _ProfileRow(
                  icon: Icons.logout_rounded,
                  label: 'Çıkış Yap',
                  onTap: _logout,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _isCitizen ? const _ProfileBottomBar() : null,
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFD8E2E1)),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        leading: Icon(icon, color: _petrol),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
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
    Navigator.of(context).pop(
      _ProfileValues(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        district: _district.text.trim(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bilgiler bu profil ekranında güncellendi.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: AppBar(title: const Text('Kişisel Bilgiler')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Bilgilerinizin güncel olması belediye hizmetleriyle ilgili bilgilendirmeleri doğru almanıza yardımcı olur.',
                  style: TextStyle(color: _muted, height: 1.4),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Değişiklikler şimdilik yalnızca bu profil ekranında tutulur.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Ad ve soyad'),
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
                  ),
                  validator: (value) {
                    final input = value?.trim() ?? '';
                    if (input.isNotEmpty && !input.contains('@')) {
                      return 'Geçerli bir e-posta adresi girin.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Telefon numarası',
                  ),
                  validator: (value) {
                    final input =
                        value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
                    return input.isNotEmpty &&
                            (input.length < 10 || input.length > 15)
                        ? 'Geçerli bir telefon numarası girin.'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _district,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'Mahalle'),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(backgroundColor: _petrol),
                    child: const Text('Değişiklikleri Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _NotificationPreferencesScreen extends StatefulWidget {
  const _NotificationPreferencesScreen({required this.initial});
  final Map<String, bool> initial;

  @override
  State<_NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<_NotificationPreferencesScreen> {
  late final Map<String, bool> _values = Map.of(widget.initial);

  void _close() => Navigator.of(context).pop(_values);

  @override
  Widget build(BuildContext context) {
    const rows = <(String, String, IconData)>[
      (
        'Talep durumu',
        'Başvuru ve taleplerinizle ilgili durum güncellemeleri.',
        Icons.assignment_turned_in_outlined,
      ),
      (
        'Duyuru ve kesintiler',
        'Önemli duyurular, planlı çalışmalar ve kesintiler.',
        Icons.campaign_outlined,
      ),
      (
        'Etkinlikler',
        'Belediyenin düzenlediği etkinlikler ve faaliyetler.',
        Icons.event_outlined,
      ),
      (
        'Yakınımdaki gelişmeler',
        'Çevrenizdeki belediye çalışmaları ve gelişmeler.',
        Icons.location_on_outlined,
      ),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: const Text('Bildirim Tercihleri'),
          leading: IconButton(
            tooltip: 'Geri',
            onPressed: _close,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Belediye hizmetleriyle ilgili hangi bildirimleri almak istediğinizi seçebilirsiniz.',
                    style: TextStyle(color: _muted, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tercihler bu profil ekranı açıkken örnek olarak tutulur; gerçek bildirimler henüz bağlı değildir.',
                    style: TextStyle(color: _muted, fontSize: 12, height: 1.35),
                  ),
                  const SizedBox(height: 18),
                  for (final (title, description, icon) in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: const BorderSide(color: Color(0xFFD8E2E1)),
                        ),
                        child: SwitchListTile(
                          secondary: Icon(icon, color: _petrol),
                          title: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            description,
                            style: const TextStyle(fontSize: 12, color: _muted),
                          ),
                          value: _values[title] ?? false,
                          activeTrackColor: _petrol,
                          onChanged: (value) =>
                              setState(() => _values[title] = value),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
                      color: _petrol,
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
          color: selected ? _petrol : Colors.transparent,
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
