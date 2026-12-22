import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/admin/admin_panel.dart';
import 'package:sehircep/screens/admin/admin_widgets.dart'
    show roleColor, roleIcon;
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/field/field_team_panel.dart';
import 'package:sehircep/screens/manager/unit_manager_panel.dart';
import 'package:sehircep/screens/observer/observer_panel.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/demo_role_button.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  /// Giriş isteği sürerken form ve demo düğmeleri kilitlenir.
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    _signIn(_emailController.text, _passwordController.text);
  }

  /// Firebase ile giriş yapar ve kullanıcıyı rolüne ait ana ekrana
  /// yönlendirir. Yanlış şifre, pasif hesap gibi durumlar mesajla bildirilir.
  Future<void> _signIn(String email, String password) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final user = await SessionStore.instance.signInWithEmail(
        email: email,
        password: password,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => homeForUser(user)),
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openPasswordReset() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (_) => PasswordResetSheet(initialEmail: _emailController.text),
  );

  /// Giriş yapmadan herkese açık hizmetlere göz atma.
  void _continueAsGuest() {
    SessionStore.instance.continueAsGuest();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const CitizenHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: SmartCityLogo(size: 84)),
                      const SizedBox(height: 10),
                      const Text(
                        AppBrand.appName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppBrand.primaryDark,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        AppBrand.tagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppBrand.muted, fontSize: 14),
                      ),
                      const SizedBox(height: 34),
                      Text(
                        'Hoş geldiniz',
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Devam etmek için hesabınıza giriş yapın.',
                        style: TextStyle(color: AppBrand.muted, fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: 'E-posta adresi',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'E-posta adresinizi girin.';
                          }
                          if (!value.contains('@')) {
                            return 'Geçerli bir e-posta adresi girin.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Şifreyi göster'
                                : 'Şifreyi gizle',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Şifrenizi girin.';
                          }
                          if (value.length < 6) {
                            return 'Şifre en az 6 karakter olmalı.';
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _openPasswordReset,
                          child: const Text('Şifremi unuttum'),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          onPressed: _busy ? null : _login,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppBrand.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: _busy
                              ? const SizedBox.square(
                                  dimension: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Giriş yap'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _continueAsGuest,
                          icon: const Icon(Icons.explore_outlined, size: 20),
                          label: const Text('Misafir olarak devam et'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppBrand.primary,
                            side: const BorderSide(color: AppBrand.fieldBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Hesabınız yok mu?',
                              style: TextStyle(color: AppBrand.ink),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const CitizenRegistrationScreen(),
                                ),
                              ),
                              child: const Text(
                                'Kayıt olun',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Flexible(
                            flex: 8,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'Demo hesaplarıyla hızlı giriş',
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppBrand.muted,
                                ),
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AbsorbPointer(
                        absorbing: _busy,
                        child: AnimatedOpacity(
                          opacity: _busy ? .55 : 1,
                          duration: const Duration(milliseconds: 150),
                          child: _DemoRoleGrid(
                            onSelect: (user) =>
                                _signIn(user.email, demoAccountPassword),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rolün açılış ekranı. Vatandaş ana sayfaya, her personel rolü kendi
/// paneline girer.
Widget homeForUser(AppUser user) => switch (user.role) {
  UserRole.citizen => const CitizenHomeScreen(),
  UserRole.fieldTeam => FieldTeamPanel(onLogout: returnToLogin, user: user),
  UserRole.unitManager => UnitManagerPanel(onLogout: returnToLogin, user: user),
  UserRole.systemAdmin => AdminPanel(onLogout: returnToLogin, user: user),
  UserRole.observer => ObserverPanel(onLogout: returnToLogin, user: user),
};

/// Hızlı kontrol için her rolden bir demo kullanıcıyla tek dokunuşla giriş.
/// Demo hesaplar Firebase'de ortak [demoAccountPassword] ile açılmıştır.
class _DemoRoleGrid extends StatelessWidget {
  const _DemoRoleGrid({required this.onSelect});
  final ValueChanged<AppUser> onSelect;

  static const _order = [
    ('Vatandaş', 'vatandas@demo.com'),
    ('Sistem Yöneticisi', 'admin@demo.com'),
    ('Birim Yöneticisi', 'yonetici@demo.com'),
    ('Saha Ekibi', 'usta@demo.com'),
    ('Gözlemci', 'gozlemci@demo.com'),
  ];

  @override
  Widget build(BuildContext context) {
    final users = [
      for (final (title, email) in _order)
        if (OrganizationStore.instance.userByEmail(email) case final user?)
          (title, user),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        // İki sütunlu düzen; dar ekranda tek sütuna iner.
        final columns = box.maxWidth < 300 ? 1 : 2;
        final width = (box.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (title, user) in users)
              SizedBox(
                width: width,
                child: DemoRoleButton(
                  title: title,
                  person: user.name,
                  icon: roleIcon(user.role),
                  color: roleColor(user.role),
                  onPressed: () => onSelect(user),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "Şifremi unuttum": e-posta adresine şifre yenileme bağlantısı gönderir.
class PasswordResetSheet extends StatefulWidget {
  const PasswordResetSheet({super.key, this.initialEmail = ''});
  final String initialEmail;

  @override
  State<PasswordResetSheet> createState() => _PasswordResetSheetState();
}

class _PasswordResetSheetState extends State<PasswordResetSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail.trim());
  bool _busy = false;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    setState(() => _busy = true);
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (mounted) setState(() => _sentTo = email);
    } on AppFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentTo = _sentTo;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                sentTo == null
                    ? Icons.lock_reset_rounded
                    : Icons.mark_email_read_outlined,
                size: 40,
                color: AppBrand.primary,
              ),
              const SizedBox(height: 12),
              Text(
                sentTo == null
                    ? 'Şifrenizi yenileyin'
                    : 'E-postanızı kontrol edin',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                sentTo == null
                    ? 'Hesabınıza kayıtlı e-posta adresini girin; şifre '
                          'yenileme bağlantısını gönderelim.'
                    : '$sentTo adresine kayıtlı bir hesap varsa şifre '
                          'yenileme bağlantısı gönderildi. Gelen kutunuzu ve '
                          'istenmeyen e-posta klasörünü kontrol edin.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (sentTo == null) ...[
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.send,
                  autofillHints: const [AutofillHints.email],
                  onFieldSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    labelText: 'E-posta adresi',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return 'E-posta adresinizi girin.';
                    return email.contains('@')
                        ? null
                        : 'Geçerli bir e-posta adresi girin.';
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _send,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.primary,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Bağlantı gönder'),
                ),
              ] else
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppBrand.primary,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text('Giriş ekranına dön'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
