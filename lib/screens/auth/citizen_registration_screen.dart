import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/session_store.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart';

class CitizenRegistrationScreen extends StatefulWidget {
  const CitizenRegistrationScreen({super.key});

  @override
  State<CitizenRegistrationScreen> createState() =>
      _CitizenRegistrationScreenState();
}

class _CitizenRegistrationScreenState extends State<CitizenRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordRepeatController = TextEditingController();
  late final _kvkkLink = TapGestureRecognizer()
    ..onTap = () => _showLegalText(_LegalText.kvkk);
  late final _termsLink = TapGestureRecognizer()
    ..onTap = () => _showLegalText(_LegalText.terms);
  bool _hidePassword = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordRepeatController.dispose();
    _kvkkLink.dispose();
    _termsLink.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Devam etmek için KVKK Aydınlatma Metni ve Kullanım Koşullarını onaylayın.',
            ),
          ),
        );
      return;
    }
    SessionStore.instance.signInCitizen(
      email: _emailController.text.trim().toLowerCase(),
      name: _nameController.text,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const CitizenHomeScreen()),
      (route) => false,
    );
    // Önceki uyarılar kuyrukta beklemesin; başarı mesajı hemen görünsün.
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Hesabınız oluşturuldu, hoş geldiniz!')),
      );
  }

  void _showLegalText(_LegalText text) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .62,
      maxChildSize: .92,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        children: [
          Text(
            text.title,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          for (final paragraph in text.paragraphs) ...[
            Text(
              paragraph,
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
            child: const Text('Anladım'),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppBrand.background),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                  children: [
                    Text(
                      'Hesap oluşturun',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppBrand.ink,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Vatandaş hesabınızla bildirimlerinizi oluşturabilir ve '
                      'süreçlerini takip edebilirsiniz.',
                      style: TextStyle(
                        color: AppBrand.muted,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(
                        labelText: 'Ad ve soyad',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        final parts = (value ?? '')
                            .trim()
                            .split(RegExp(r'\s+'))
                            .where((p) => p.isNotEmpty);
                        if (parts.isEmpty) {
                          return 'Adınızı ve soyadınızı girin.';
                        }
                        if (parts.length < 2) {
                          return 'Adınızı ve soyadınızı birlikte girin.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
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
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [_TurkishPhoneFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Telefon numarası',
                        hintText: '0 5XX XXX XX XX',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(
                          RegExp(r'\D'),
                          '',
                        );
                        if (digits.isEmpty) return 'Telefon numaranızı girin.';
                        return RegExp(r'^05\d{9}$').hasMatch(digits)
                            ? null
                            : '0 5XX XXX XX XX biçiminde bir cep telefonu girin.';
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: 'Şifre',
                        helperText: 'En az 8 karakter, harf ve rakam içermeli.',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _hidePassword
                              ? 'Şifreyi göster'
                              : 'Şifreyi gizle',
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        final password = value ?? '';
                        if (password.length < 8) {
                          return 'Şifreniz en az 8 karakter olmalı.';
                        }
                        if (!RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]')
                                .hasMatch(password) ||
                            !RegExp(r'\d').hasMatch(password)) {
                          return 'Şifreniz en az bir harf ve bir rakam içermeli.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordRepeatController,
                      obscureText: _hidePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _register(),
                      decoration: const InputDecoration(
                        labelText: 'Şifre (tekrar)',
                        prefixIcon: Icon(Icons.lock_reset_rounded),
                      ),
                      validator: (value) => value != _passwordController.text
                          ? 'Şifreler birbiriyle aynı değil.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _acceptedTerms,
                          onChanged: (value) =>
                              setState(() => _acceptedTerms = value ?? false),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text.rich(
                              TextSpan(
                                style: const TextStyle(
                                  color: AppBrand.ink,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'KVKK Aydınlatma Metni',
                                    recognizer: _kvkkLink,
                                    style: _linkStyle,
                                  ),
                                  const TextSpan(text: '’ni ve '),
                                  TextSpan(
                                    text: 'Kullanım Koşulları',
                                    recognizer: _termsLink,
                                    style: _linkStyle,
                                  ),
                                  const TextSpan(
                                    text: '’nı okudum, onaylıyorum.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _register,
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
                        child: const Text('Hesap oluştur'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Zaten hesabınız var mı?',
                            style: TextStyle(color: AppBrand.ink),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Giriş yapın',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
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

const _linkStyle = TextStyle(
  color: AppBrand.primary,
  fontWeight: FontWeight.w700,
  decoration: TextDecoration.underline,
);

/// Yazılırken numarayı "0 5XX XXX XX XX" biçimine getirir; yalnızca rakam alır.
class _TurkishPhoneFormatter extends TextInputFormatter {
  static const _groups = [1, 3, 3, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);
    final buffer = StringBuffer();
    var index = 0;
    for (final size in _groups) {
      if (index >= digits.length) break;
      if (buffer.isNotEmpty) buffer.write(' ');
      final end = (index + size).clamp(0, digits.length);
      buffer.write(digits.substring(index, end));
      index = end;
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

enum _LegalText {
  kvkk('KVKK Aydınlatma Metni', [
    'Bu metin, 6698 sayılı Kişisel Verilerin Korunması Kanunu kapsamında, '
        'ŞehirCep uygulamasını kullanan vatandaşların kişisel verilerinin '
        'işlenmesine ilişkin bilgilendirme amacıyla hazırlanmıştır.',
    'İşlenen veriler: ad soyad, e-posta adresi, telefon numarası, bildirim '
        'sırasında paylaştığınız fotoğraf ve konum bilgileri.',
    'İşleme amacı: başvurularınızın ilgili belediye birimine iletilmesi, '
        'sürecin takibi ve size bilgilendirme yapılmasıdır. Verileriniz bu '
        'amaçlar dışında kullanılmaz ve üçüncü kişilerle paylaşılmaz.',
    'Kanun’un 11. maddesi kapsamındaki haklarınızı kullanmak için '
        'belediyenin iletişim kanallarından başvurabilirsiniz.',
  ]),
  terms('Kullanım Koşulları', [
    'ŞehirCep, belediye hizmetlerine ilişkin bildirim ve taleplerin '
        'iletilmesi için sunulan bir uygulamadır.',
    'Bildirimlerde gerçeğe aykırı, yanıltıcı veya başkalarının haklarını '
        'ihlal eden içerik paylaşılmamalıdır. Bu tür bildirimler kapatılabilir '
        've hesap askıya alınabilir.',
    'Paylaştığınız fotoğraflarda kişilerin yüzleri ve araç plakaları gibi '
        'kişisel bilgilerin görünmemesine özen gösterin.',
    'Acil durumlarda uygulama yerine 112 Acil Çağrı Merkezi’ni arayın.',
  ]);

  const _LegalText(this.title, this.paragraphs);
  final String title;
  final List<String> paragraphs;
}
