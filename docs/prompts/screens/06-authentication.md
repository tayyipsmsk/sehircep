# Kimlik Doğrulama – Yerleşim ve Ölçüler

Küme: [06-authentication.md](../security/06-authentication.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir; promptla birlikte kullanılır: davranışı prompt, görünümü bu
döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir. Kodu sen yazarsın.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur |
| girintili satırlar | çocuklar, sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `mesaj varsa:` … `değilse:` | koşula göre gösterilen parça |
| `… içindeki her … için:` | listedeki her öğe için yinelenen parça |
| `(a ise 8, değilse 10)` | duruma göre değişen değer |
| `'{n} kayıt'` | süslü ayraç içi, o andaki değerle yazılır |
| `dokununca → …`, `basınca → …` | o işlev çalışır; ne yaptığı promptta anlatılır |
| `denetim (value) → …` | form alanının uyarı kuralı |
| `cardBorder %55` | rengin saydamlığı |

Promptta adı geçmeyen bileşen ve işlevler yalnızca o dosyada kullanılır; gizli (`_` ile başlayan) tanımlanır.

## P-6.5 · `lib/screens/auth/startup_screen.dart`

```text
StartupScreen:
  destination varsa:
    destination
  Scaffold:
    gövde: Column:
      Spacer
      Padding(dolgu yatay 24) > BrandReveal(progress intro)
      Expanded > SingleChildScrollView(dolgu 32,32,32,24) > Center > ConstrainedBox(sınır maxWidth 400):
        error yoksa:
          OpeningSession(intro)
        değilse:
          StartupError(ileti error, onRetry → retry, onLogin → destination: LoginScreen)
BrandReveal(progress):
  logoSize = 144.0
  slide = progress.drive(CurveTween(curve Interval(.1, .45, curve Curves.easeInOutCubic)))
  fade = progress.drive(CurveTween(curve Interval(.25, .55, curve Curves.easeOut)))
  FittedBox(sığdırma scaleDown) > Row(ana boyut min):
    SmartCityLogo(boyut logoSize)
    SizeTransition(sizeFactor slide, axis horizontal, hiza centerLeft) > FadeTransition(opacity fade) > Padding(dolgu sol 22) > Column(ana boyut min, çapraz start):
      Text(appName, textScaler TextScaler.noScaling, 36/w800 SmartCityLogo.ink satır 1.15 harf aralığı -.4)
      · 2
      Text(tagline, textScaler TextScaler.noScaling, 14 0xFF51647A)
OpeningSession(intro):
  AnimatedBuilder:
    intro.isCompleted ise:
      child
    değilse:
      boş (yer kaplamaz)
    Column:
      SizedBox.square(dimension 28) > CircularProgressIndicator(çizgi kalınlığı 3, renk primary)
      · 14
      Text('Oturumunuz açılıyor…', yazı hizası center, 14 muted)
StartupError(message, onRetry, onLogin):
  Column(çapraz stretch):
    Icon(cloud_off_rounded, 36, renk muted)
    · 10
    Text(message, yazı hizası center, 15 ink satır 1.4)
    · 20
    FilledButton(stil zemin primary, en az boy 50, basınca → onRetry) > Text('Tekrar dene')
    · 8
    TextButton(basınca → onLogin) > Text('Giriş ekranına git')
```

## P-6.6 · `lib/screens/auth/login_screen.dart`

```text
LoginScreen:
  openPasswordReset alt penceresi (tutamaç true, tam boy açılabilir true, zemin white):
    PasswordResetSheet(initialEmail emailController yazısı)
  textTheme = tema.textTheme
  Scaffold:
    gövde: SafeArea > Center > SingleChildScrollView(dolgu 24,28,24,24) > ConstrainedBox(sınır maxWidth 440) > AutofillGroup > Form(anahtar formKey) > Column(çapraz stretch):
      Center > SmartCityLogo(boyut 100)
      · 10
      Text(appName, yazı hizası center, 28/w800 SmartCityLogo.ink harf aralığı .3)
      · 4
      Text(tagline, yazı hizası center, 14 muted)
      · 34
      Text('Hoş geldiniz', headlineSmall w800 ink)
      · 4
      Text('Devam etmek için hesabınıza giriş yapın.', 14 muted)
      · 20
      TextFormField(klavye emailAddress, etiket 'E-posta adresi', ön simge mail_outline_rounded, denetim (value) → value yok ya da value (kırpılmış) boşsa 'E-posta adresinizi girin.'; value içinde '@' yoksa 'Geçerli bir e-posta adresi girin.'; değilse uyarı yok)
      · 14
      TextFormField(gizli yazı obscurePassword, klavyeden onaylanınca → login, denetim (value) → value yok ya da value boşsa 'Şifrenizi girin.'; value sayısı < 6 ise 'Şifre en az 6 karakter olmalı.'; değilse uyarı yok):
        süs: InputDecoration(etiket 'Şifre'):
          ön simge: Icon(lock_outline_rounded)
          son simge: IconButton(ipucu (obscurePassword ise 'Şifreyi göster', değilse 'Şifreyi gizle'), simge (obscurePassword ise visibility_off_outlined, değilse visibility_outlined), basınca → obscurePassword: obscurePassword değil)
      Align(hiza centerRight) > TextButton(basınca → openPasswordReset) > Text('Şifremi unuttum')
      · 6
      SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, basınca → busy ise yok, değilse login):
        busy ise:
          SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.5, renk white)
        değilse:
          Text('Giriş yap')
      · 10
      SizedBox(boy 50) > OutlinedButton.icon(simge explore_outlined 20, yazı 'Misafir olarak devam et', stil ön renk primary, kenar 1px fieldBorder, biçim yarıçap 22, yazı 15/w600, basınca → continueAsGuest)
      · 8
      Center > Wrap(çapraz center):
        Text('Hesabınız yok mu?', ink)
        TextButton(basınca → CitizenRegistrationScreen açılır) > Text('Kayıt olun', w700)
homeForUser(user):
  user.role değerine göre:
    citizen → CitizenHomeScreen
    fieldTeam → FieldTeamPanel(user, onLogout → returnToLogin)
    unitManager → UnitManagerPanel(user, onLogout → returnToLogin)
    systemAdmin → AdminPanel(user, onLogout → returnToLogin)
    observer → ObserverPanel(user, onLogout → returnToLogin)
PasswordResetSheet(initialEmail (varsayılan '')):
  SafeArea > SingleChildScrollView(dolgu 24,0,24,20 + klavye yüksekliği) > Form(anahtar formKey) > Column(ana boyut min, çapraz stretch):
    Icon((sentTo yoksa lock_reset_rounded, değilse mark_email_read_outlined), 40, renk primary)
    · 12
    Text((sentTo yoksa 'Şifrenizi yenileyin', değilse 'E-postanızı kontrol edin'), yazı hizası center, 19/w800 ink)
    · 8
    Text((sentTo yoksa 'Hesabınıza kayıtlı e-posta adresini girin; şifre yenileme bağlantısını gönderelim.', değilse '{sentTo} adresine kayıtlı bir hesap varsa şifre yenileme bağlantısı gönderildi. Gelen kutunuzu ve istenmeyen e-posta klasörünü kontrol edin.'), yazı hizası center, 14 muted satır 1.4)
    · 20
    sentTo yoksa:
      TextFormField(klavye emailAddress, etiket 'E-posta adresi', ön simge mail_outline_rounded, klavyeden onaylanınca → send, denetim (value) → email = value (kırpılmış), yoksa ''; email boşsa 'E-posta adresinizi girin.'; email içinde '@' varsa yok, değilse 'Geçerli bir e-posta adresi girin.')
      · 16
      FilledButton(stil zemin primary, en az boy 50, basınca → busy ise yok, değilse send):
        busy ise:
          SizedBox.square(dimension 20) > CircularProgressIndicator(çizgi kalınlığı 2.5, renk white)
        değilse:
          Text('Bağlantı gönder')
    değilse:
      FilledButton(stil zemin primary, en az boy 50, basınca → kapanır) > Text('Giriş ekranına dön')
```

## P-6.7 · `lib/screens/auth/citizen_registration_screen.dart`

```text
CitizenRegistrationScreen:
  Scaffold:
    üst çubuk: AppBar(zemin background)
    gövde: SafeArea > Center > ConstrainedBox(sınır maxWidth 480) > AutofillGroup > Form(anahtar formKey) > ListView(dolgu 24,4,24,28):
      Text('Hesap oluşturun', headlineMedium w800 ink)
      · 8
      Text('Vatandaş hesabınızla bildirimlerinizi oluşturabilir ve süreçlerini takip edebilirsiniz.', 15 muted satır 1.4)
      · 28
      TextFormField(textCapitalization words, etiket 'Ad ve soyad', ön simge person_outline_rounded, denetim (value) → parts = (value, yoksa '') (kırpılmış), RegExp('\s+') ile bölünmüş içinde isNotEmpty olanlar; parts boşsa 'Adınızı ve soyadınızı girin.'; parts sayısı < 2 ise 'Adınızı ve soyadınızı birlikte girin.'; değilse uyarı yok)
      · 14
      TextFormField(klavye emailAddress, etiket 'E-posta adresi', örnek yazı 'ornek@eposta.com', ön simge mail_outline_rounded, denetim (value) → email = value (kırpılmış), yoksa ''; email boşsa 'E-posta adresinizi girin.'; email, '^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$' kalıbına uyuyor ise uyarı yok, değilse 'Geçerli bir e-posta adresi girin.')
      · 14
      TextFormField(klavye phone, etiket 'Telefon numarası', örnek yazı '0 5XX XXX XX XX', ön simge phone_outlined, denetim (value) → digits = (value, yoksa '') içindeki rakamlar; digits boşsa 'Telefon numaranızı girin.'; digits, '^05\d{9}$' kalıbına uyuyor ise uyarı yok, değilse '0 5XX XXX XX XX biçiminde bir cep telefonu girin.'):
        inputFormatters: 
          TurkishPhoneFormatter
      · 14
      TextFormField(gizli yazı hidePassword, denetim (value) → password = value, yoksa ''; password sayısı < 8 ise 'Şifreniz en az 8 karakter olmalı.'; password, '[A-Za-zÇĞİÖŞÜçğıöşü]' kalıbına uymuyor ya da password, '\d' kalıbına uymuyor ise 'Şifreniz en az bir harf ve bir rakam içermeli.'; değilse uyarı yok):
        süs: InputDecoration(etiket 'Şifre', yardım 'En az 8 karakter, harf ve rakam içermeli.'):
          ön simge: Icon(lock_outline_rounded)
          son simge: IconButton(ipucu (hidePassword ise 'Şifreyi göster', değilse 'Şifreyi gizle'), simge (hidePassword ise visibility_off_outlined, değilse visibility_outlined), basınca → hidePassword: hidePassword değil)
      · 14
      TextFormField(gizli yazı hidePassword, etiket 'Şifre (tekrar)', ön simge lock_reset_rounded, klavyeden onaylanınca → register, denetim (value) → value ≠ passwordController yazısı ise 'Şifreler birbiriyle aynı değil.', değilse uyarı yok)
      · 16
      Row(çapraz start):
        Checkbox(değer acceptedTerms, değişince (value) → acceptedTerms: value)
        Expanded > Padding(dolgu üst 12) > Text.rich:
          TextSpan(14 ink satır 1.4):
            TextSpan(yazı 'KVKK Aydınlatma Metni', stil linkStyle)
            TextSpan(yazı '’ni ve ')
            TextSpan(yazı 'Kullanım Koşulları', stil linkStyle)
            TextSpan(yazı '’nı okudum, onaylıyorum.')
      · 20
      SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, basınca → busy ise yok, değilse register):
        busy ise:
          SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.5, renk white)
        değilse:
          Text('Hesap oluştur')
      · 12
      Center > Wrap(çapraz center):
        Text('Zaten hesabınız var mı?', ink)
        TextButton(basınca → kapanır) > Text('Giriş yapın', w700)
linkStyle = w700 primary decoration underline
```

## P-6.7 · `lib/widgets/legal_text_sheet.dart`

```text
showLegalTextSheet alt penceresi (tutamaç true, tam boy açılabilir true, zemin white):
  DraggableScrollableSheet(expand false, initialChildSize .62, maxChildSize .92):
    ListView(dolgu 24,0,24,28):
      Text(text.title, 20/w800 ink)
      · 14
      text.paragraphs içindeki her paragraph için:
        Text(paragraph, 14 ink satır 1.5)
        · 12
      · 8
      FilledButton(stil zemin primary, basınca → kapanır) > Text('Anladım')
```
