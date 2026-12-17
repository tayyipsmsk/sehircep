import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/core/navigation.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/auth/citizen_registration_screen.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart';
import 'package:kentbag/screens/field/field_operations_screen.dart';
import 'package:kentbag/screens/manager/manager_operations_screen.dart';
import 'package:kentbag/widgets/demo_role_button.dart';
import 'package:kentbag/widgets/smart_city_logo.dart';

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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim().toLowerCase();
    final user = OrganizationStore.instance.userByEmail(email);
    if (user == null) {
      // Kayıtlı personel değilse vatandaş olarak devam eder.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const CitizenHomeScreen()),
      );
      return;
    }
    _enter(user);
  }

  /// Kullanıcıyı rolüne ait ana ekrana yönlendirir. Pasif hesaplar giremez.
  void _enter(AppUser user) {
    if (!user.active) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bu hesap pasif durumda. Sistem yöneticinizle görüşün.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => homeForUser(user)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SmartCityLogo(size: 136)),
                    const SizedBox(height: 12),
                    const Text(
                      'ŞEHİR',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF111111),
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Akıllı Şehir Yönetim Platformu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF242424),
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 42),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'E-posta adresi',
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
                      onFieldSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        hintText: 'Şifre',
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
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Şifre yenileme ekranı sonraki adımda eklenecek.',
                                ),
                              ),
                            ),
                        child: const Text('Şifremi unuttum'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _login,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Giriş yap'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Vize Demo Girişi',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _DemoRoleGrid(onSelect: _enter),
                    const SizedBox(height: 38),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Hesabın yok mu? '),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const CitizenRegistrationScreen(),
                              ),
                            ),
                            child: const Text('Vatandaş olarak kayıt ol'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rolün açılış ekranı. Sistem Yöneticisi, Birim Yöneticisi ve Gözlemci aynı
/// operasyon panelini kendi yetki ve görünürlük kurallarıyla kullanır.
Widget homeForUser(AppUser user) => switch (user.role) {
  UserRole.citizen => const CitizenHomeScreen(),
  UserRole.fieldTeam => FieldOperationsScreen(
    onLogout: returnToLogin,
    user: user,
  ),
  UserRole.systemAdmin || UserRole.unitManager || UserRole.observer =>
    ManagerOperationsScreen(onLogout: returnToLogin, user: user),
};

/// Hızlı kontrol için her rolden bir demo kullanıcıyla tek dokunuşla giriş.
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
    Widget button((String, AppUser) entry) => DemoRoleButton(
      title: entry.$1,
      person: entry.$2.name,
      onPressed: () => onSelect(entry.$2),
    );
    return Column(
      children: [
        for (var i = 0; i < users.length; i += 3) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var j = i; j < i + 3; j++) ...[
                if (j > i) const SizedBox(width: 8),
                Expanded(
                  child: j < users.length
                      ? button(users[j])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
