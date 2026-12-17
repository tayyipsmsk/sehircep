import 'package:flutter/material.dart';

const _teal = Color(0xFF07575E);
const _muted = Color(0xFF627576);
const _background = Color(0xFFF7FAFA);

void _unavailable(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

AppBar _screenHeader(String title) => AppBar(
  backgroundColor: _background,
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
  actions: const [
    Padding(
      padding: EdgeInsets.only(right: 18),
      child: Center(
        child: Text(
          'ŞEHİR',
          style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
        ),
      ),
    ),
  ],
);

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

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _unavailable(
      context,
      'Şifre değiştirme henüz bağlı değil; şifreniz değiştirilmedi.',
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool hidden,
    required VoidCallback onToggle,
    required FormFieldValidator<String> validator,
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
      prefixIcon: const Icon(Icons.lock_outline_rounded),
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: _screenHeader('Şifre Değiştir'),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1F2EF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.lock_rounded,
                      color: _teal,
                      size: 35,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Şifrenizi güncelleyin',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 30),
                _passwordField(
                  controller: _current,
                  label: 'Mevcut şifre',
                  hidden: _hideCurrent,
                  onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Mevcut şifrenizi girin.'
                      : null,
                ),
                const SizedBox(height: 16),
                _passwordField(
                  controller: _password,
                  label: 'Yeni şifre',
                  hidden: _hideNew,
                  onToggle: () => setState(() => _hideNew = !_hideNew),
                  helper: 'En az 6 karakter',
                  validator: (value) => value == null || value.length < 6
                      ? 'Yeni şifreniz en az 6 karakter olmalı.'
                      : null,
                ),
                const SizedBox(height: 16),
                _passwordField(
                  controller: _repeat,
                  label: 'Yeni şifre tekrar',
                  hidden: _hideRepeat,
                  onToggle: () => setState(() => _hideRepeat = !_hideRepeat),
                  action: TextInputAction.done,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Yeni şifrenizi tekrar girin.'
                      : value != _password.text
                      ? 'Şifreler eşleşmiyor.'
                      : null,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(backgroundColor: _teal),
                    child: const Text('Şifreyi Güncelle'),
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

class PrivacyPermissionsScreen extends StatelessWidget {
  const PrivacyPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: _screenHeader('Gizlilik ve İzinler'),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              const Text(
                'Uygulamanın kullanacağı izinleri ve gizlilik bilgilerini yönetin.',
                style: TextStyle(color: _muted, height: 1.4),
              ),
              const SizedBox(height: 20),
              _PermissionCard(
                icon: Icons.location_on_outlined,
                title: 'Konum',
                description: 'Yakındaki hizmetleri göstermek ve bildirimlere konum eklemek için.',
                onTap: () => _unavailable(
                  context,
                  'Konum izni yönetimi henüz bağlı değil.',
                ),
              ),
              _PermissionCard(
                icon: Icons.camera_alt_outlined,
                title: 'Kamera',
                description: 'Arıza bildirimlerinize fotoğraf eklemek için.',
                onTap: () => _unavailable(
                  context,
                  'Kamera izni yönetimi henüz bağlı değil.',
                ),
              ),
              _PermissionCard(
                icon: Icons.notifications_none_rounded,
                title: 'Bildirimler',
                description: 'Talep durumları ve önemli duyurular hakkında bilgilendirme için.',
                onTap: () => _unavailable(
                  context,
                  'Bildirim izni yönetimi henüz bağlı değil.',
                ),
              ),
              const SizedBox(height: 12),
              _LinkCard(
                icon: Icons.shield_outlined,
                title: 'Gizlilik Politikası',
                onTap: () => _unavailable(
                  context,
                  'Gizlilik politikası henüz eklenmedi.',
                ),
              ),
              _LinkCard(
                icon: Icons.description_outlined,
                title: 'Kişisel Veriler',
                onTap: () => _unavailable(
                  context,
                  'Kişisel veriler bilgilendirmesi henüz eklenmedi.',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFDCE5E4)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE1F2EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onTap, child: const Text('Yönet')),
        ],
      ),
    ),
  );
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFDCE5E4)),
    ),
    child: ListTile(
      leading: Icon(icon, color: _teal),
      title: Text(
        title,
        style: const TextStyle(color: _teal, fontWeight: FontWeight.w700),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );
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
      'Alt menüdeki Arıza Bildir düğmesine dokunun. Fotoğraf ve konum adımını tamamlayıp kategori seçerek bildiriminizi gözden geçirebilirsiniz.',
    ),
    (
      'Talebimin durumunu nasıl takip ederim?',
      'Alt menüden İşlemlerim ekranını açıp ilgili bildirim veya talebe dokunarak ayrıntıları görebilirsiniz.',
    ),
    (
      'Bildirimleri nasıl açarım?',
      'Bildirim tercihleri ekranından seçenekleri inceleyebilirsiniz. Cihaz izinleri bağlantısı daha sonra eklenecek.',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final questions = _questions
        .where(
          (question) =>
              query.isEmpty ||
              '${question.$1} ${question.$2}'.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      backgroundColor: _background,
      appBar: _screenHeader('Yardım ve Destek'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const Text(
                  'Size nasıl yardımcı olabiliriz?',
                  style: TextStyle(color: _muted, fontSize: 16),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Yardım konularında ara',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Sık Sorulan Sorular',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (questions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Bu aramayla eşleşen yardım konusu bulunamadı.',
                    ),
                  )
                else
                  for (final question in questions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFFDCE5E4)),
                        ),
                        child: Theme(
                          data: Theme.of(context)
                              .copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            title: Text(
                              question.$1,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            children: [
                              Text(
                                question.$2,
                                style: const TextStyle(
                                  color: _muted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCE5E4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.support_agent_rounded,
                            color: _teal,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Destek ile iletişime geçin',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Sorularınız için bize ulaşabilirsiniz.',
                                  style: TextStyle(color: _muted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _unavailable(
                          context,
                          'Canlı destek henüz bağlantılı değil.',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _teal,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text('Canlı Destek'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _unavailable(
                          context,
                          'E-posta desteği henüz bağlantılı değil.',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _teal,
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
          ),
        ),
      ),
    );
  }
}
