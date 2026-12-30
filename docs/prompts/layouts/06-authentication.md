# Kimlik Doğrulama ve Yetki – Yerleşim ve Ölçüler

Küme: [06-authentication.md](../06-authentication.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir. Kodu yazarken prompt metniyle birlikte kullanılır:
davranışı prompt, görünümü bu döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur (`child`) |
| girintili satırlar | çocuklar (`children`) sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `x ise:` … `değilse:` | koşula göre gösterilen parça |
| `her … için:` | listedeki her öğe için yinelenen parça |
| `ipucu`, `örnek yazı`, `etiket` | `tooltip`, `hintText`, `labelText` |
| `_Ad(…):` | yalnızca o dosyada kullanılan yardımcı bileşen |

`onTap → …`, `onPressed → …` dokununca çalışan işlevi, `denetim(v) → …` alanın `validator` kuralını verir. Alt çizgiyle başlayan işlevler
(`_save` gibi) o ekrana özeldir; ne yaptıkları promptta anlatılır.

## P-6.5 · `lib/screens/auth/startup_screen.dart`

```text
StartupScreen:
  destination = _destination
  destination != null ise:
    destination
  error = _error
  Scaffold:
    body: Column:
      Spacer
      Padding(dolgu yatay 24) > _BrandReveal(progress _intro)
      Expanded > SingleChildScrollView(dolgu 32,32,32,24) > Center > ConstrainedBox(constraints maxWidth 400):
        error == null ise:
          _OpeningSession(intro _intro)
        değilse:
          _StartupError(message error, onRetry → _retry, onLogin → setState(() => _destination = LoginScreen()))
_BrandReveal(progress):
  _logoSize = 144.0
  slide = progress.drive(CurveTween(curve: Interval(.1, .45, curve: Curves.easeInOutCubic)))
  fade = progress.drive(CurveTween(curve: Interval(.25, .55, curve: Curves.easeOut)))
  FittedBox(fit scaleDown) > Row(mainAxisSize min):
    SmartCityLogo(size: _logoSize)
    SizeTransition(sizeFactor slide, axis horizontal, hiza centerLeft) > FadeTransition(opacity fade) > Padding(dolgu sol 22) > Column(mainAxisSize min, çapraz start):
      Text(AppBrand.appName, textScaler TextScaler.noScaling, 36/w800 SmartCityLogo.ink satır 1.15 harf aralığı -.4)
      · 2
      Text(AppBrand.tagline, textScaler TextScaler.noScaling, 14 0xFF51647A)
_OpeningSession(intro):
  AnimatedBuilder:
    intro.isCompleted ise:
      child!
    değilse:
      SizedBox.shrink
    Column:
      SizedBox.square(dimension 28) > CircularProgressIndicator(strokeWidth 3, renk primary)
      · 14
      Text('Oturumunuz açılıyor…', textAlign center, 14 muted)
_StartupError(message, onRetry, onLogin):
  Column(çapraz stretch):
    Icon(cloud_off_rounded, 36, renk muted)
    · 10
    Text(message, textAlign center, 15 ink satır 1.4)
    · 20
    FilledButton(stil zemin primary, en az boy 50, onPressed → onRetry) > Text('Tekrar dene')
    · 8
    TextButton(onPressed → onLogin) > Text('Giriş ekranına git')
```

## P-6.6 · `lib/screens/auth/login_screen.dart`

```text
LoginScreen:
  _openPasswordReset alt penceresi (showDragHandle true, isScrollControlled true, zemin white):
    PasswordResetSheet(initialEmail _emailController.text)
  textTheme = Theme.of(context).textTheme
  Scaffold:
    body: SafeArea > Center > SingleChildScrollView(dolgu 24,28,24,24) > ConstrainedBox(constraints maxWidth 440) > AutofillGroup > Form(anahtar _formKey) > Column(çapraz stretch):
      Center > SmartCityLogo(size: 100)
      · 10
      Text(AppBrand.appName, textAlign center, 28/w800 SmartCityLogo.ink harf aralığı .3)
      · 4
      Text(AppBrand.tagline, textAlign center, 14 muted)
      · 34
      Text('Hoş geldiniz', headlineSmall w800 ink)
      · 4
      Text('Devam etmek için hesabınıza giriş yapın.', 14 muted)
      · 20
      TextFormField(keyboardType emailAddress, etiket 'E-posta adresi', ön simge mail_outline_rounded, denetim(value) → if (value == null || value.trim().isEmpty) {return 'E-posta adresinizi girin.';} if (!value.contains('@')) {return 'Geçerli bir e-posta adresi girin.';} return null;)
      · 14
      TextFormField(obscureText _obscurePassword, onFieldSubmitted → _login(), denetim(value) → if (value == null || value.isEmpty) {return 'Şifrenizi girin.';} if (value.length < 6) {return 'Şifre en az 6 karakter olmalı.';} return null;):
        decoration: InputDecoration(etiket 'Şifre'):
          prefixIcon: Icon(lock_outline_rounded)
          suffixIcon: IconButton(ipucu _obscurePassword ? 'Şifreyi göster' : 'Şifreyi gizle', icon _obscurePassword ? visibility_off_outlined : visibility_outlined, onPressed → setState(() => _obscurePassword = !_obscurePassword))
      Align(hiza centerRight) > TextButton(onPressed → _openPasswordReset) > Text('Şifremi unuttum')
      · 6
      SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, onPressed → _busy ? null : _login):
        _busy ise:
          SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.5, renk white)
        değilse:
          Text('Giriş yap')
      · 10
      SizedBox(boy 50) > OutlinedButton.icon(icon explore_outlined 20, label 'Misafir olarak devam et', stil ön renk primary, kenar 1px fieldBorder, biçim yarıçap 22, yazı 15/w600, onPressed → _continueAsGuest)
      · 8
      Center > Wrap(çapraz center):
        Text('Hesabınız yok mu?', ink)
        TextButton(onPressed → Navigator.push(sayfa(CitizenRegistrationScreen()))) > Text('Kayıt olun', w700)
homeForUser(user):
  switch user.role:
    UserRole.citizen → CitizenHomeScreen
    UserRole.fieldTeam → FieldTeamPanel(user user, onLogout → returnToLogin)
    UserRole.unitManager → UnitManagerPanel(user user, onLogout → returnToLogin)
    UserRole.systemAdmin → AdminPanel(user user, onLogout → returnToLogin)
    UserRole.observer → ObserverPanel(user user, onLogout → returnToLogin)
PasswordResetSheet(initialEmail = ''):
  sentTo = _sentTo
  SafeArea > SingleChildScrollView(dolgu 24,0,24,20 + MediaQuery.viewInsetsOf(context).bottom) > Form(anahtar _formKey) > Column(mainAxisSize min, çapraz stretch):
    Icon(sentTo == null ? lock_reset_rounded : mark_email_read_outlined, 40, renk primary)
    · 12
    Text(sentTo == null ? 'Şifrenizi yenileyin' : 'E-postanızı kontrol edin', textAlign center, 19/w800 ink)
    · 8
    Text(sentTo == null ? 'Hesabınıza kayıtlı e-posta adresini girin; şifre yenileme bağlantısını gönderelim.' : '$sentTo adresine kayıtlı bir hesap varsa şifre yenileme bağlantısı gönderildi. Gelen kutunuzu ve istenmeyen e-posta klasörünü kontrol edin.', textAlign center, 14 muted satır 1.4)
    · 20
    sentTo == null ise:
      TextFormField(keyboardType emailAddress, etiket 'E-posta adresi', ön simge mail_outline_rounded, onFieldSubmitted → _send(), denetim(value) → final email = value?.trim() ?? ''; if (email.isEmpty) return 'E-posta adresinizi girin.'; return email.contains('@') ? null : 'Geçerli bir e-posta adresi girin.';)
      · 16
      FilledButton(stil zemin primary, en az boy 50, onPressed → _busy ? null : _send):
        _busy ise:
          SizedBox.square(dimension 20) > CircularProgressIndicator(strokeWidth 2.5, renk white)
        değilse:
          Text('Bağlantı gönder')
    değilse:
      FilledButton(stil zemin primary, en az boy 50, onPressed → Navigator.pop()) > Text('Giriş ekranına dön')
```

## P-6.7 · `lib/screens/auth/citizen_registration_screen.dart`

```text
CitizenRegistrationScreen:
  Scaffold:
    appBar: AppBar(zemin background)
    body: SafeArea > Center > ConstrainedBox(constraints maxWidth 480) > AutofillGroup > Form(anahtar _formKey) > ListView(dolgu 24,4,24,28):
      Text('Hesap oluşturun', headlineMedium w800 ink)
      · 8
      Text('Vatandaş hesabınızla bildirimlerinizi oluşturabilir ve süreçlerini takip edebilirsiniz.', 15 muted satır 1.4)
      · 28
      TextFormField(textCapitalization words, etiket 'Ad ve soyad', ön simge person_outline_rounded, denetim(value) → final parts = (value ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty); if (parts.isEmpty) {return 'Adınızı ve soyadınızı girin.';} if (parts.length < 2) {return 'Adınızı ve soyadınızı birlikte girin.';} return null;)
      · 14
      TextFormField(keyboardType emailAddress, etiket 'E-posta adresi', örnek yazı 'ornek@eposta.com', ön simge mail_outline_rounded, denetim(value) → final email = value?.trim() ?? ''; if (email.isEmpty) return 'E-posta adresinizi girin.'; return RegExp(r'^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$').hasMatch(email) ? null : 'Geçerli bir e-posta adresi girin.';)
      · 14
      TextFormField(keyboardType phone, etiket 'Telefon numarası', örnek yazı '0 5XX XXX XX XX', ön simge phone_outlined, denetim(value) → final digits = (value ?? '').replaceAll(RegExp(r'\D'), ''); if (digits.isEmpty) return 'Telefon numaranızı girin.'; return RegExp(r'^05\d{9}$').hasMatch(digits) ? null : '0 5XX XXX XX XX biçiminde bir cep telefonu girin.';):
        inputFormatters: 
          TurkishPhoneFormatter
      · 14
      TextFormField(obscureText _hidePassword, denetim(value) → final password = value ?? ''; if (password.length < 8) {return 'Şifreniz en az 8 karakter olmalı.';} if (!RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(password) || !RegExp(r'\d').hasMatch(password)) {return 'Şifreniz en az bir harf ve bir rakam içermeli.';} return null;):
        decoration: InputDecoration(etiket 'Şifre', yardım 'En az 8 karakter, harf ve rakam içermeli.'):
          prefixIcon: Icon(lock_outline_rounded)
          suffixIcon: IconButton(ipucu _hidePassword ? 'Şifreyi göster' : 'Şifreyi gizle', icon _hidePassword ? visibility_off_outlined : visibility_outlined, onPressed → setState(() => _hidePassword = !_hidePassword))
      · 14
      TextFormField(obscureText _hidePassword, etiket 'Şifre (tekrar)', ön simge lock_reset_rounded, onFieldSubmitted → _register(), denetim(value) → value != _passwordController.text ? 'Şifreler birbiriyle aynı değil.' : null)
      · 16
      Row(çapraz start):
        Checkbox(value _acceptedTerms, onChanged(value) → setState(() => _acceptedTerms = value ?? false))
        Expanded > Padding(dolgu üst 12) > Text.rich:
          TextSpan(14 ink satır 1.4):
            TextSpan(text 'KVKK Aydınlatma Metni', stil _linkStyle)
            TextSpan(text '’ni ve ')
            TextSpan(text 'Kullanım Koşulları', stil _linkStyle)
            TextSpan(text '’nı okudum, onaylıyorum.')
      · 20
      SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, onPressed → _busy ? null : _register):
        _busy ise:
          SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.5, renk white)
        değilse:
          Text('Hesap oluştur')
      · 12
      Center > Wrap(çapraz center):
        Text('Zaten hesabınız var mı?', ink)
        TextButton(onPressed → Navigator.pop()) > Text('Giriş yapın', w700)
_linkStyle = w700 primary decoration underline
```

## P-6.7 · `lib/widgets/legal_text_sheet.dart`

```text
showLegalTextSheet alt penceresi (showDragHandle true, isScrollControlled true, zemin white):
  DraggableScrollableSheet(expand false, initialChildSize .62, maxChildSize .92):
    ListView(dolgu 24,0,24,28):
      Text(text.title, 20/w800 ink)
      · 14
      her final paragraph in text.paragraphs için:
        Text(paragraph, 14 ink satır 1.5)
        · 12
      · 8
      FilledButton(stil zemin primary, onPressed → Navigator.pop()) > Text('Anladım')
```

## P-6.8 · `lib/core/auth_gate.dart`

```text
_filledStyle = zemin primary, en az boy 50
_showGate alt penceresi (showDragHandle true, isScrollControlled true, zemin white):
  SafeArea > SingleChildScrollView(dolgu EdgeInsets.zero) > Padding(dolgu 24,0,24,20) > Column(mainAxisSize min, çapraz stretch):
    Icon(icon, 40, renk primary)
    · 12
    Text(title, textAlign center, 19/w800 ink)
    · 8
    Text(reason, textAlign center, 14 muted satır 1.4)
    · 20
    …buttons(sheetContext)
```
