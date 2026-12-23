import 'package:flutter/material.dart';

import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/profile/profile_widgets.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/legal_text_sheet.dart';

/// Profil ekranındaki ortak düzen: sola hizalı başlık, ortalanmış liste.
Widget _profilePage({required String title, required Widget child}) => Scaffold(
  backgroundColor: AppBrand.background,
  appBar: screenAppBar(title),
  body: SafeArea(
    top: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: child,
      ),
    ),
  ),
);

const _introStyle = TextStyle(color: AppBrand.muted, height: 1.4);

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideRepeat = true;
  bool _busy = false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  /// Mevcut şifre Firebase'de doğrulanır, ardından yeni şifre kaydedilir.
  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await AuthService.instance.changePassword(
        currentPassword: _current.text,
        newPassword: _password.text,
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _busy = false);
      showProfileInfo(context, failure.message);
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Şifreniz güncellendi.')));
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool hidden,
    required VoidCallback onToggle,
    required FormFieldValidator<String> validator,
    IconData icon = Icons.lock_outline_rounded,
    String? helper,
    TextInputAction action = TextInputAction.next,
  }) => TextFormField(
    controller: controller,
    obscureText: hidden,
    textInputAction: action,
    onFieldSubmitted: action == TextInputAction.done ? (_) => _submit() : null,
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      prefixIcon: Icon(icon),
      suffixIcon: IconButton(
        tooltip: hidden ? '$label göster' : '$label gizle',
        onPressed: onToggle,
        icon: Icon(
          hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        ),
      ),
    ),
    validator: validator,
  );

  @override
  Widget build(BuildContext context) => _profilePage(
    title: 'Şifre Değiştir',
    child: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const AppPanel(
            child: Row(
              children: [
                TintedIcon(Icons.shield_outlined),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Güçlü bir şifre seçin',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'En az 8 karakter, harf ve rakam kullanın; adınız veya doğum tarihiniz gibi kolay tahmin edilen bilgilerden kaçının.',
                        style: TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _passwordField(
            controller: _current,
            label: 'Mevcut şifre',
            hidden: _hideCurrent,
            onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
            validator: (value) => value == null || value.isEmpty
                ? 'Mevcut şifrenizi girin.'
                : null,
          ),
          const SizedBox(height: 14),
          _passwordField(
            controller: _password,
            label: 'Yeni şifre',
            icon: Icons.lock_reset_rounded,
            hidden: _hideNew,
            onToggle: () => setState(() => _hideNew = !_hideNew),
            helper: 'En az 8 karakter, harf ve rakam',
            validator: (value) {
              if (value == null || value.length < 8) {
                return 'Yeni şifreniz en az 8 karakter olmalı.';
              }
              if (!RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(value) ||
                  !RegExp(r'\d').hasMatch(value)) {
                return 'Yeni şifreniz en az bir harf ve bir rakam içermeli.';
              }
              return value == _current.text
                  ? 'Yeni şifre mevcut şifreden farklı olmalı.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          _passwordField(
            controller: _repeat,
            label: 'Yeni şifre tekrar',
            icon: Icons.lock_reset_rounded,
            hidden: _hideRepeat,
            onToggle: () => setState(() => _hideRepeat = !_hideRepeat),
            action: TextInputAction.done,
            validator: (value) => value == null || value.isEmpty
                ? 'Yeni şifrenizi tekrar girin.'
                : value != _password.text
                ? 'Şifreler eşleşmiyor.'
                : null,
          ),
          const SizedBox(height: 26),
          ProfileSubmitButton(
            label: 'Şifreyi Güncelle',
            onPressed: _submit,
            busy: _busy,
          ),
        ],
      ),
    ),
  );
}

class PrivacyPermissionsScreen extends StatelessWidget {
  const PrivacyPermissionsScreen({super.key});

  void _permissionInfo(
    BuildContext context,
    String permission,
  ) => showProfileInfo(
    context,
    '$permission iznini telefonunuzun ayarlarından, ${AppBrand.appName} uygulamasının izinler bölümünde değiştirebilirsiniz.',
  );

  @override
  Widget build(BuildContext context) {
    const settingsIcon = Icon(
      Icons.open_in_new_rounded,
      size: 19,
      color: AppBrand.muted,
    );
    return _profilePage(
      title: 'Gizlilik ve İzinler',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const Text(
            'Uygulamanın hangi izinleri neden kullandığını görün, yasal metinlere buradan ulaşın.',
            style: _introStyle,
          ),
          const SettingsGroupLabel('Uygulama izinleri'),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.location_on_outlined,
                title: 'Konum',
                subtitle: 'Yakındaki hizmetleri göstermek ve bildirimlere konum eklemek için.',
                trailing: settingsIcon,
                onTap: () => _permissionInfo(context, 'Konum'),
              ),
              SettingsTile(
                icon: Icons.camera_alt_outlined,
                title: 'Kamera',
                subtitle: 'Arıza bildirimlerinize fotoğraf eklemek için.',
                trailing: settingsIcon,
                onTap: () => _permissionInfo(context, 'Kamera'),
              ),
              SettingsTile(
                icon: Icons.notifications_none_rounded,
                title: 'Bildirimler',
                subtitle: 'Talep durumları ve önemli duyurular hakkında bilgilendirme için.',
                trailing: settingsIcon,
                onTap: () => _permissionInfo(context, 'Bildirim'),
              ),
            ],
          ),
          const SettingsGroupLabel('Yasal metinler'),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: LegalText.kvkk.title,
                subtitle: 'Kişisel verilerinizin nasıl işlendiği',
                onTap: () => showLegalTextSheet(context, LegalText.kvkk),
              ),
              SettingsTile(
                icon: Icons.description_outlined,
                title: LegalText.terms.title,
                subtitle: 'Uygulamayı kullanırken uyulacak kurallar',
                onTap: () => showLegalTextSheet(context, LegalText.terms),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SampleNote('Kayıt olurken onayladığınız metinlerin aynısıdır.'),
        ],
      ),
    );
  }
}

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _search = TextEditingController();
  String _query = '';

  static const _questions = <(String, String)>[
    (
      'Nasıl arıza bildirimi oluştururum?',
      'Alt menüdeki Arıza Bildir düğmesine dokunun. Fotoğraf ve konum ekleyip kategoriyi seçin, ardından bildiriminizi gözden geçirip gönderin.',
    ),
    (
      'Talebimin durumunu nasıl takip ederim?',
      'Alt menüden İşlemlerim ekranını açın. Arıza ve vefat bildirimleriniz ayrı sekmelerde, güncel durumlarıyla listelenir.',
    ),
    (
      'Giriş yapmadan neleri kullanabilirim?',
      'Duyurular, harita, hatlar ve duraklar, vefat ilanları ve mezar yeri arama giriş yapmadan kullanılabilir. Arıza ve vefat bildirimi, talep takibi ve ulaşım kartı için giriş yapmanız gerekir.',
    ),
    (
      'Bir vefatı nasıl bildiririm?',
      'Menüden Cenaze, Defin & Vefat Hizmeti bölümünü açıp Vefat Bildir adımlarını izleyin; ilan hemen yayımlanır. Nakil aracı, taziye çadırı, masa ve sandalye için Cenaze Hizmetleri Hattı’nı arayın.',
    ),
    (
      'Cenaze programını ve mezar yerini nasıl eklerim?',
      'Cenaze Hizmetleri ekranının sonundaki Bildirdiğim Vefatlar bölümünden ilanınızı açın; İşlemlerim ekranında da bulunur. Program belli olunca Programı Ekle düğmesiyle ekleyin; cenaze gününden itibaren Mezar Yerini Kaydet düğmesiyle mezarı haritada işaretleyin.',
    ),
    (
      'Ulaşım kartımı nasıl eklerim?',
      'Menüden Ulaşım & Akıllı Durak bölümünü açıp Ulaşım Kartım’a dokunun. Kartınızı ekledikten sonra bakiyenizi ve son işlemlerinizi görebilirsiniz.',
    ),
    (
      'Bildirim tercihlerimi nasıl değiştiririm?',
      'Profil ve Ayarlar ekranındaki Bildirim Tercihleri bölümünden hangi konularda bildirim almak istediğinizi seçebilirsiniz.',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final query = searchKey(_query);
    final questions = _questions
        .where(
          (question) =>
              query.isEmpty ||
              searchKey('${question.$1} ${question.$2}').contains(query),
        )
        .toList();
    return _profilePage(
      title: 'Yardım ve Destek',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const Text('Size nasıl yardımcı olabiliriz?', style: _introStyle),
          const SizedBox(height: 14),
          TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Yardım konularında ara',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SettingsGroupLabel('Sık Sorulan Sorular'),
          if (questions.isEmpty)
            const AppPanel(
              padding: EdgeInsets.zero,
              child: EmptyStateView(
                icon: Icons.search_off_rounded,
                title: 'Sonuç bulunamadı',
                message: 'Farklı bir kelimeyle aramayı deneyin ya da aşağıdan bize ulaşın.',
              ),
            )
          else
            SettingsGroup(
              dividerIndent: 16,
              children: [
                for (final question in questions)
                  ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    iconColor: AppBrand.primaryDark,
                    collapsedIconColor: AppBrand.muted,
                    tilePadding: const EdgeInsets.fromLTRB(16, 2, 12, 2),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    title: Text(
                      question.$1,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    children: [Text(question.$2, style: _introStyle)],
                  ),
              ],
            ),
          const SettingsGroupLabel('Bize ulaşın'),
          AppPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    TintedIcon(Icons.support_agent_rounded),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Destek ekibine yazın',
                            style: TextStyle(
                              color: AppBrand.ink,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Sorunuzun yanıtını bulamadıysanız bize ulaşın.',
                            style: TextStyle(
                              color: AppBrand.muted,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => showProfileInfo(
                    context,
                    'Canlı destek, destek altyapısı bağlandığında kullanılabilecek.',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.primary,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded),
                  label: const Text('Canlı Destek'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => showProfileInfo(
                    context,
                    'E-posta desteği, destek altyapısı bağlandığında kullanılabilecek.',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppBrand.primaryDark,
                    side: const BorderSide(color: AppBrand.cardBorder),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.mail_outline_rounded),
                  label: const Text('E-posta Gönder'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
