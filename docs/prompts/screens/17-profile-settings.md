# Profil ve Ayarlar – Yerleşim ve Ölçüler

Küme: [17-profile-settings.md](../modules/17-profile-settings.md)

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

## P-17.2 · `lib/screens/profile/profile_screen.dart`

```text
ProfileScreen(name, roleLabel, initials):
  Scaffold(zemin background, appBar screenAppBar('Profil ve Ayarlar')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      details = ProfileStore.detailsOf(userId)
      ListView(dolgu 20,4,20,16):
        ProfileHeaderCard(userId, name, email, roleLabel, initials (name (kırpılmış) boşsa initials, değilse initialsOf(name)), role citizen)
        SettingsGroupLabel('Hesap')
        SettingsGroup:
          SettingsTile(simge person_outline_rounded, başlık 'Kişisel Bilgiler', alt yazı 'Ad, e-posta, telefon ve mahalle', dokununca → openPersonalInformation)
          SettingsTile(simge lock_outline_rounded, başlık 'Şifre Değiştir', alt yazı 'Hesabınızın güvenliği için', dokununca → open(ChangePasswordScreen))
        SettingsGroupLabel('Tercihler')
        SettingsGroup:
          SettingsTile(simge notifications_none_rounded, başlık 'Bildirim Tercihleri', alt yazı notificationSummary(details), dokununca → open(NotificationPreferencesScreen(userId)))
          SettingsTile(simge shield_outlined, başlık 'Gizlilik ve İzinler', alt yazı 'Uygulama izinleri ve yasal metinler', dokununca → open(PrivacyPermissionsScreen))
        SettingsGroupLabel('Destek')
        SettingsGroup:
          SettingsTile(simge help_outline_rounded, başlık 'Yardım ve Destek', alt yazı 'Sık sorulan sorular ve iletişim', dokununca → open(HelpSupportScreen))
        · 16
        LogoutButton(basınca → returnToLogin)
    alt çubuk: isCitizen ise:
      ProfileBottomBar
    değilse:
      yok
PersonalInformationScreen(initial):
  Scaffold(zemin background, appBar screenAppBar('Kişisel Bilgiler')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > Form(anahtar formKey) > ListView(dolgu 20,4,20,24):
      Text('Bilgilerinizin güncel olması, talepleriniz hakkında size doğru şekilde ulaşmamızı sağlar.', muted satır 1.4)
      · 20
      TextFormField(textCapitalization words, etiket 'Ad ve soyad', ön simge person_outline_rounded, denetim (value) → value yok ya da value (kırpılmış) boşsa 'Ad ve soyad girin.', değilse uyarı yok)
      · 14
      TextFormField(readOnly true, enableInteractiveSelection false, muted, etiket 'E-posta adresi', yardım 'Giriş için kullandığınız adres değiştirilemez.', ön simge mail_outline_rounded, son simge lock_outline_rounded 18)
      · 14
      TextFormField(klavye phone, etiket 'Telefon numarası', örnek yazı '0 5XX XXX XX XX', ön simge phone_outlined, denetim (value) → input = value (kırpılmış), yoksa ''; input boş ya da isTurkishMobile(input) ise uyarı yok, değilse '0 5XX XXX XX XX biçiminde bir cep telefonu girin.'):
        inputFormatters: 
          TurkishPhoneFormatter
      · 14
      TextFormField(textCapitalization words, etiket 'Mahalle', örnek yazı 'Örn. Cumhuriyet Mahallesi', ön simge home_work_outlined, klavyeden onaylanınca → save)
      · 22
      ProfileSubmitButton(yazı 'Değişiklikleri Kaydet', meşgul busy, basınca → save)
NotificationPreferencesScreen(userId):
  icons = (requestStatus: assignment_turned_in_outlined, announcements: campaign_outlined, events: event_outlined, nearby: location_on_outlined)
  Scaffold(zemin background, appBar screenAppBar('Bildirim Tercihleri')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      details = ProfileStore.detailsOf(userId)
      ListView(dolgu 20,4,20,24):
        Text('Hangi konularda bildirim almak istediğinizi seçin.', muted satır 1.4)
        · 16
        SettingsGroup:
          bütün NotificationTopic değerleri içindeki her topic için:
            SwitchListTile(dolgu 14,6,10,6, değer details.isOn(topic), activeThumbColor white, activeTrackColor primary, değişince (value) → ProfileStore.setNotification(userId, topic, value); AppFailure olursa context.mounted ise showProfileInfo(failure.message)):
              secondary: TintedIcon(icons içinden topic, boyut 40)
              başlık: Text(topic.title, 15/w700 ink)
              alt yazı: Text(topic.description, 12.5 muted satır 1.3)
        · 14
        SampleNote('Kapattığınız konuların bildirimleri, Bildirimler ekranında gösterilmez.')
ProfileBottomBar:
  SafeArea(üst false) > Container(renk white, dolgu 4,4,4,6) > Row:
    NavItem(simge home_outlined, yazı 'Ana sayfa', dokununca → bütün ekranların yerine CitizenHomeScreen açılır)
    NavItem(simge map_outlined, yazı 'Harita', dokununca → push(CitizenMapScreen))
    Expanded > Column(ana boyut min):
      Semantics(button true, okunan ad 'Arıza Bildir') > Material(renk primaryDark, biçim CircleBorder) > InkWell(dokununca → requireSignIn(reason report, permission createRequests, action push(InfrastructureReportScreen))) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
      · 3
      Text('Arıza Bildir', 10)
    NavItem(simge format_list_bulleted_rounded, yazı 'İşlemlerim', dokununca → push(MyRequestsScreen))
    NavItem(simge person_rounded, yazı 'Profil', seçili true)
NavItem(icon, label, onTap, selected (varsayılan false)):
  Expanded > InkWell(yarıçap 14, dokununca → onTap) > Container(dolgu yatay 2 dikey 7, renk (selected ise primaryDark, değilse transparent), yarıçap 14) > Column(ana boyut min):
    Icon(icon, renk (selected ise white, değilse black87), 24)
    · 3
    Text(label, en çok satır 1, taşma ellipsis, 10 (selected ise white, değilse black87))
```

## P-17.2 · `lib/screens/profile/profile_widgets.dart`

```text
SettingsGroupLabel(title):
  Padding(dolgu 4,14,4,8) > Text(title, 13/w700 muted harf aralığı .2)
SettingsGroup(children, dividerIndent (varsayılan 68)):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > Column:
    i, 0 ile children sayısı arasında (children sayısı hariç), her değer için:
      i > 0 ise:
        Divider(boy 1, thickness 1, indent dividerIndent, renk cardBorder)
      children (i. sıradaki)
SettingsTile(icon, title, subtitle, onTap, trailing):
  InkWell(dokununca → onTap) > Padding(dolgu 14,11,10,11) > Row:
    TintedIcon(icon, boyut 40)
    · 14
    Expanded > Column(çapraz start):
      Text(title, 15/w700 ink)
      · 2
      Text(subtitle, 12.5 muted satır 1.3)
    · 6
    (trailing, yoksa Icon(chevron_right_rounded, color muted))
ProfileSubmitButton(label, onPressed, busy (varsayılan false)):
  SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, basınca → busy ise yok, değilse onPressed):
    busy ise:
      SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.5, renk white)
    değilse:
      Text(label)
ProfileHeaderCard(userId, name, email, roleLabel, initials, role):
  AppPanel(dolgu 14) > Row:
    ProfilePhotoButton(userId, initials, role)
    · 14
    Expanded > Column(çapraz start):
      Text(name, en çok satır 1, taşma ellipsis, 18/w800 ink)
      email doluysa:
        · 2
        Text(email, en çok satır 1, taşma ellipsis, 13 muted)
      · 8
      Container(dolgu yatay 10 dikey 4, renk roleColor(role) %10, yarıçap 99) > Row(ana boyut min):
        Icon(roleIcon(role), 14, renk roleColor(role))
        · 5
        Flexible > Text(roleLabel, taşma ellipsis, 12/w700 roleColor(role))
LogoutButton(onPressed):
  red = 0xFFB3261E
  SizedBox(boy 52) > OutlinedButton.icon(stil ön renk red, zemin card, kenar 1px cardBorder, biçim yarıçap 18, yazı 15/w700, simge logout_rounded, yazı 'Çıkış Yap', basınca → onPressed)
```

## P-17.3 · `lib/screens/profile/profile_photo.dart`

```text
ProfilePhotoButton(userId, initials, role):
  size = 68.0
  ListenableBuilder:
    hasPhoto = ProfileStore.photoOf(userId) var
    Semantics(button true, açık busy değil, okunan ad (busy ise 'Profil fotoğrafı kaydediliyor', değilse (hasPhoto ise 'Profil fotoğrafını değiştir', değilse 'Profil fotoğrafı ekle')), dokununca → busy ise yok, değilse change) > SizedBox.square(dimension size) > Stack:
      UserAvatar(initials, role, userId, yarıçap size / 2)
      Positioned.fill > Material(renk (busy ise black38, değilse transparent), biçim CircleBorder, clipBehavior antiAlias) > InkWell(dokununca → busy ise yok, değilse change):
        busy ise:
          Center > SizedBox.square(dimension 24) > CircularProgressIndicator(çizgi kalınlığı 3, renk white)
        değilse:
          yok
      busy değilse:
        Positioned(sağ 0, alt 0) > IgnorePointer > CameraBadge
CameraBadge:
  Container(en 24, boy 24, renk primaryDark, biçim circle, kenar 2px card) > Icon(photo_camera_rounded, 12, renk white)
PhotoCropScreen(photo):
  frame = 320.0
  Scaffold(zemin black):
    üst çubuk: AppBar(zemin black, surfaceTintColor transparent, ön renk white, başlık 'Fotoğrafı yerleştir'):
      solda: IconButton(ipucu 'Vazgeç', simge close_rounded, basınca → kapanır)
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 480) > Column:
      Expanded > Container(en sonsuz, dolgu yatay 12) > FittedBox > SizedBox.square(dimension frame) > Stack(sığdırma expand):
        InteractiveViewer(constrained false, minScale 1, maxScale 4, transformationController position) > Image.memory(photo, en fitted.width, boy fitted.height, sığdırma fill, semanticLabel 'Seçtiğiniz fotoğraf')
        IgnorePointer > CustomPaint:
          painter: CircleFrame
      Padding(dolgu 20,16,20,20) > Column(çapraz stretch):
        Text('Fotoğrafı sürükleyin, iki parmağınızla yakınlaştırın.\nProfil fotoğrafınızı yalnızca siz görürsünüz.', yazı hizası center, white70 satır 1.45)
        · 18
        SizedBox(boy 54) > FilledButton(stil zemin primary, ön renk white, biçim yarıçap 22, yazı 16/w700, basınca → save) > Text('Kaydet')
CircleFrame:
  Kare çerçevenin içine tam sığan daire açık kalır, dışı 0xA6000000 ile örtülür; dairenin kenarı 1 içeride, 2 kalınlıkta beyaz
  çizgidir.
```

## P-17.3 · `lib/widgets/user_avatar.dart`

```text
UserAvatar(initials, role, userId, radius (varsayılan 18)):
  ListenableBuilder:
    color = roleColor(role)
    photo = userId yoksa yok, değilse ProfileStore.photoOf(userId)
    CircleAvatar(yarıçap radius, zemin color %10, ön renk color):
      foregroundImage: photo yoksa:
        yok
      değilse:
        MemoryImage(photo)
      Text(initials, radius × .85/w800)
```

## P-17.4 · `lib/screens/profile/profile_support_screens.dart`

```text
profilePage(title, child):
  Scaffold(zemin background, appBar screenAppBar(title)):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > child
introStyle = muted satır 1.4
ChangePasswordScreen:
  passwordField(controller, label, hidden, onToggle, validator, icon, helper, action):
    TextFormField(gizli yazı hidden, klavyeden onaylanınca → action = done ise submit, değilse yok, denetim → validator):
      süs: InputDecoration(etiket label, yardım helper):
        ön simge: Icon(icon)
        son simge: IconButton(ipucu (hidden ise '{label} göster', değilse '{label} gizle'), simge (hidden ise visibility_off_outlined, değilse visibility_outlined), basınca → onToggle)
  profilePage(başlık 'Şifre Değiştir') > Form(anahtar formKey) > ListView(dolgu 20,4,20,24):
    AppPanel > Row:
      TintedIcon(shield_outlined)
      · 14
      Expanded > Column(çapraz start):
        Text('Güçlü bir şifre seçin', 15.5/w800 ink)
        · 3
        Text('En az 8 karakter, harf ve rakam kullanın; adınız veya doğum tarihiniz gibi kolay tahmin edilen bilgilerden kaçının.', 12.5 muted satır 1.35)
    · 22
    passwordField(yazı 'Mevcut şifre', hidden hideCurrent)
    · 14
    passwordField(yazı 'Yeni şifre', simge lock_reset_rounded, hidden hideNew, helper 'En az 8 karakter, harf ve rakam')
    · 14
    passwordField(yazı 'Yeni şifre tekrar', simge lock_reset_rounded, hidden hideRepeat, action done)
    · 26
    ProfileSubmitButton(yazı 'Şifreyi Güncelle', meşgul busy, basınca → submit)
PrivacyPermissionsScreen:
  settingsIcon:
    Icon(open_in_new_rounded, 19, renk muted)
  profilePage(başlık 'Gizlilik ve İzinler') > ListView(dolgu 20,4,20,24):
    Text('Uygulamanın hangi izinleri neden kullandığını görün, yasal metinlere buradan ulaşın.', introStyle)
    SettingsGroupLabel('Uygulama izinleri')
    SettingsGroup:
      SettingsTile(simge location_on_outlined, başlık 'Konum', alt yazı 'Yakındaki hizmetleri göstermek ve bildirimlere konum eklemek için.', sağda settingsIcon, dokununca → permissionInfo('Konum'))
      SettingsTile(simge camera_alt_outlined, başlık 'Kamera', alt yazı 'Arıza bildirimi ve profil fotoğrafı eklemek için.', sağda settingsIcon, dokununca → permissionInfo('Kamera'))
      SettingsTile(simge notifications_none_rounded, başlık 'Bildirimler', alt yazı 'Talep durumları ve önemli duyurular hakkında bilgilendirme için.', sağda settingsIcon, dokununca → permissionInfo('Bildirim'))
    SettingsGroupLabel('Yasal metinler')
    SettingsGroup:
      SettingsTile(simge privacy_tip_outlined, başlık LegalText.kvkk.title, alt yazı 'Kişisel verilerinizin nasıl işlendiği', dokununca → showLegalTextSheet(LegalText.kvkk))
      SettingsTile(simge description_outlined, başlık LegalText.terms.title, alt yazı 'Uygulamayı kullanırken uyulacak kurallar', dokununca → showLegalTextSheet(LegalText.terms))
    · 14
    SampleNote('Kayıt olurken onayladığınız metinlerin aynısıdır.')
HelpSupportScreen:
  ListenableBuilder:
    page
  questions:
    all = articles verisi
    all yoksa:
      AppPanel(dolgu 0):
        articles hatası değerine göre:
          message var → ErrorRetryView(ileti message, onRetry → articles.retry)
          yok → LoadingView(ileti 'Sorular yükleniyor…')
    query = searchKey(query)
    matching:
      all içindeki her article için:
        searchKey('{article.question} {article.answer}') içinde query varsa:
          article
    matching boşsa:
      AppPanel(dolgu 0):
        all boşsa:
          EmptyStateView(simge help_outline_rounded, başlık 'Henüz soru eklenmedi', ileti 'Sorunuz için aşağıdan bize ulaşabilirsiniz.')
        değilse:
          EmptyStateView(simge search_off_rounded, başlık 'Sonuç bulunamadı', ileti 'Farklı bir kelimeyle aramayı deneyin ya da aşağıdan bize ulaşın.')
    SettingsGroup(dividerIndent 16):
      matching içindeki her article için:
        ExpansionTile(biçim Border, collapsedShape Border, iconColor primaryDark, collapsedIconColor muted, tilePadding 16,2,12,2, childrenPadding 16,0,16,16, expandedCrossAxisAlignment start):
          key: PageStorageKey(article.id)
          başlık: Text(article.question, 14.5/w700 ink)
          Text(article.answer, introStyle)
  page:
    profilePage(başlık 'Yardım ve Destek') > ListView(dolgu 20,4,20,24):
      Text('Size nasıl yardımcı olabiliriz?', introStyle)
      · 14
      TextField(değişince (value) → query: value):
        süs: InputDecoration(örnek yazı 'Yardım konularında ara'):
          ön simge: Icon(search_rounded)
          son simge: query boşsa:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', simge close_rounded, basınca → clearSearch)
      SettingsGroupLabel('Sık Sorulan Sorular')
      questions
      SettingsGroupLabel('Bize ulaşın')
      AppPanel > Column(çapraz stretch):
        Row:
          TintedIcon(support_agent_rounded)
          · 14
          Expanded > Column(çapraz start):
            Text('Belediye Çağrı Merkezi', 15.5/w800 ink)
            · 3
            Text('Sorunuzun yanıtını bulamadıysanız bizi arayın.', 12.5 muted satır 1.3)
        · 16
        FilledButton.icon(stil zemin primary, en az boy 48, simge call_rounded, yazı 'Çağrı Merkezini Ara ({callCenter})', basınca → callPhone(callCenter, name 'Belediye Çağrı Merkezi'))
```
