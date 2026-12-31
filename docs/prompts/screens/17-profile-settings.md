# Profil ve Ayarlar – Yerleşim ve Ölçüler

Küme: [17-profile-settings.md](../modules/17-profile-settings.md)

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

## P-17.2 · `lib/screens/profile/profile_screen.dart`

```text
ProfileScreen(name, roleLabel, initials):
  Scaffold(zemin background, appBar screenAppBar('Profil ve Ayarlar')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      details = ProfileStore.instance.detailsOf(_userId)
      ListView(dolgu 20,4,20,16):
        ProfileHeaderCard(userId _userId, name _name, email _email, roleLabel roleLabel, initials _name.trim().isEmpty ? initials : initialsOf(_name), role UserRole.citizen)
        SettingsGroupLabel('Hesap')
        SettingsGroup:
          SettingsTile(icon person_outline_rounded, title 'Kişisel Bilgiler', subtitle 'Ad, e-posta, telefon ve mahalle', onTap → _openPersonalInformation)
          SettingsTile(icon lock_outline_rounded, title 'Şifre Değiştir', subtitle 'Hesabınızın güvenliği için', onTap → _open(ChangePasswordScreen()))
        SettingsGroupLabel('Tercihler')
        SettingsGroup:
          SettingsTile(icon notifications_none_rounded, title 'Bildirim Tercihleri', subtitle _notificationSummary(details), onTap → _open(_NotificationPreferencesScreen(userId: _userId)))
          SettingsTile(icon shield_outlined, title 'Gizlilik ve İzinler', subtitle 'Uygulama izinleri ve yasal metinler', onTap → _open(PrivacyPermissionsScreen()))
        SettingsGroupLabel('Destek')
        SettingsGroup:
          SettingsTile(icon help_outline_rounded, title 'Yardım ve Destek', subtitle 'Sık sorulan sorular ve iletişim', onTap → _open(HelpSupportScreen()))
        · 16
        LogoutButton(onPressed → returnToLogin(context))
    bottomNavigationBar: _isCitizen ise:
      _ProfileBottomBar
    değilse:
      yok
_PersonalInformationScreen(initial):
  Scaffold(zemin background, appBar screenAppBar('Kişisel Bilgiler')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > Form(anahtar _formKey) > ListView(dolgu 20,4,20,24):
      Text('Bilgilerinizin güncel olması, talepleriniz hakkında size doğru şekilde ulaşmamızı sağlar.', muted satır 1.4)
      · 20
      TextFormField(textCapitalization words, etiket 'Ad ve soyad', ön simge person_outline_rounded, denetim(value) → value == null || value.trim().isEmpty ? 'Ad ve soyad girin.' : null)
      · 14
      TextFormField(readOnly true, enableInteractiveSelection false, muted, etiket 'E-posta adresi', yardım 'Giriş için kullandığınız adres değiştirilemez.', ön simge mail_outline_rounded, son simge lock_outline_rounded 18)
      · 14
      TextFormField(keyboardType phone, etiket 'Telefon numarası', örnek yazı '0 5XX XXX XX XX', ön simge phone_outlined, denetim(value) → final input = value?.trim() ?? ''; return input.isEmpty || isTurkishMobile(input) ? null : '0 5XX XXX XX XX biçiminde bir cep telefonu girin.';):
        inputFormatters: 
          TurkishPhoneFormatter
      · 14
      TextFormField(textCapitalization words, etiket 'Mahalle', örnek yazı 'Örn. Cumhuriyet Mahallesi', ön simge home_work_outlined, onFieldSubmitted → _save())
      · 22
      ProfileSubmitButton(label 'Değişiklikleri Kaydet', busy _busy, onPressed → _save)
_NotificationPreferencesScreen(userId):
  _icons = <NotificationTopic, IconData>{NotificationTopic.requestStatus : assignment_turned_in_outlined, NotificationTopic.announcements : campaign_outlined, NotificationTopic.events : event_outlined, NotificationTopic.nearby : location_on_outlined}
  Scaffold(zemin background, appBar screenAppBar('Bildirim Tercihleri')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      details = ProfileStore.instance.detailsOf(userId)
      ListView(dolgu 20,4,20,24):
        Text('Hangi konularda bildirim almak istediğinizi seçin.', muted satır 1.4)
        · 16
        SettingsGroup:
          her final topic in NotificationTopic.values için:
            SwitchListTile(dolgu 14,6,10,6, value details.isOn(topic), activeThumbColor white, activeTrackColor primary, onChanged(value) → try {await ProfileStore.instance.setNotification(userId, topic, value);} on AppFailure catch (failure) {if (context.mounted) {showProfileInfo(context, failure.message);}}):
              secondary: TintedIcon(_icons[topic]!, size: 40)
              title: Text(topic.title, 15/w700 ink)
              subtitle: Text(topic.description, 12.5 muted satır 1.3)
        · 14
        SampleNote('Kapattığınız konuların bildirimleri, Bildirimler ekranında gösterilmez.')
_ProfileBottomBar:
  SafeArea(top false) > Container(renk white, dolgu 4,4,4,6) > Row:
    _NavItem(icon home_outlined, label 'Ana sayfa', onTap → Navigator.pushAndRemoveUntil(sayfa(CitizenHomeScreen()), (route) => false))
    _NavItem(icon map_outlined, label 'Harita', onTap → push(CitizenMapScreen()))
    Expanded > Column(mainAxisSize min):
      Semantics(button true, label 'Arıza Bildir') > Material(renk primaryDark, biçim CircleBorder) > InkWell(onTap → requireSignIn(context, reason: SignInReason.report, permission: Permission.createRequests, action: () => push(InfrastructureReportScreen()))) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
      · 3
      Text('Arıza Bildir', 10)
    _NavItem(icon format_list_bulleted_rounded, label 'İşlemlerim', onTap → push(MyRequestsScreen()))
    _NavItem(icon person_rounded, label 'Profil', selected true)
_NavItem(icon, label, onTap, selected = false):
  Expanded > InkWell(yarıçap 14, onTap → onTap) > Container(dolgu yatay 2 dikey 7, renk selected ? primaryDark : transparent, yarıçap 14) > Column(mainAxisSize min):
    Icon(icon, renk selected ? white : black87, 24)
    · 3
    Text(label, maxLines 1, overflow ellipsis, 10 selected ? white : black87)
```

## P-17.2 · `lib/screens/profile/profile_widgets.dart`

```text
SettingsGroupLabel(title):
  Padding(dolgu 4,14,4,8) > Text(title, 13/w700 muted harf aralığı .2)
SettingsGroup(children, dividerIndent = 68):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > Column:
    her var i = 0; i < children.length; i++ için:
      i > 0 ise:
        Divider(boy 1, thickness 1, indent dividerIndent, renk cardBorder)
      children[i]
SettingsTile(icon, title, subtitle, onTap, trailing):
  InkWell(onTap → onTap) > Padding(dolgu 14,11,10,11) > Row:
    TintedIcon(icon, size: 40)
    · 14
    Expanded > Column(çapraz start):
      Text(title, 15/w700 ink)
      · 2
      Text(subtitle, 12.5 muted satır 1.3)
    · 6
    trailing ?? Icon(chevron_right_rounded, color: muted)
ProfileSubmitButton(label, onPressed, busy = false):
  SizedBox(boy 54) > FilledButton(stil zemin primary, biçim yarıçap 22, yazı 16/w700, onPressed → busy ? null : onPressed):
    busy ise:
      SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.5, renk white)
    değilse:
      Text(label)
ProfileHeaderCard(userId, name, email, roleLabel, initials, role):
  AppPanel(dolgu 14) > Row:
    ProfilePhotoButton(userId userId, initials initials, role role)
    · 14
    Expanded > Column(çapraz start):
      Text(name, maxLines 1, overflow ellipsis, 18/w800 ink)
      email.isNotEmpty ise:
        · 2
        Text(email, maxLines 1, overflow ellipsis, 13 muted)
      · 8
      Container(dolgu yatay 10 dikey 4, renk roleColor(role).withValues(alpha: .1), yarıçap 99) > Row(mainAxisSize min):
        Icon(roleIcon(role), 14, renk roleColor(role))
        · 5
        Flexible > Text(roleLabel, overflow ellipsis, 12/w700 roleColor(role))
LogoutButton(onPressed):
  _red = 0xFFB3261E
  SizedBox(boy 52) > OutlinedButton.icon(stil ön renk _red, zemin card, kenar 1px cardBorder, biçim yarıçap 18, yazı 15/w700, icon logout_rounded, label 'Çıkış Yap', onPressed → onPressed)
```

## P-17.3 · `lib/screens/profile/profile_photo.dart`

```text
ProfilePhotoButton(userId, initials, role):
  _size = 68.0
  ListenableBuilder:
    hasPhoto = ProfileStore.instance.photoOf(userId) != null
    Semantics(button true, enabled !_busy, label _busy ? 'Profil fotoğrafı kaydediliyor' : hasPhoto ? 'Profil fotoğrafını değiştir' : 'Profil fotoğrafı ekle', onTap → _busy ? null : _change) > SizedBox.square(dimension _size) > Stack:
      UserAvatar(initials initials, role role, userId userId, radius _size / 2)
      Positioned.fill > Material(renk _busy ? black38 : transparent, biçim CircleBorder, clipBehavior antiAlias) > InkWell(onTap → _busy ? null : _change):
        _busy ise:
          Center > SizedBox.square(dimension 24) > CircularProgressIndicator(strokeWidth 3, renk white)
        değilse:
          yok
      !_busy ise:
        Positioned(right 0, bottom 0) > IgnorePointer > _CameraBadge
_CameraBadge:
  Container(en 24, boy 24, renk primaryDark, biçim circle, kenar 2px card) > Icon(photo_camera_rounded, 12, renk white)
PhotoCropScreen(photo):
  _frame = 320.0
  Scaffold(zemin black):
    appBar: AppBar(zemin black, surfaceTintColor transparent, ön renk white, title 'Fotoğrafı yerleştir'):
      leading: IconButton(ipucu 'Vazgeç', icon close_rounded, onPressed → Navigator.pop())
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 480) > Column:
      Expanded > Container(en double.infinity, dolgu yatay 12) > FittedBox > SizedBox.square(dimension _frame) > Stack(fit expand):
        InteractiveViewer(constrained false, minScale 1, maxScale 4, transformationController _position) > Image.memory(photo, en _fitted.width, boy _fitted.height, fit fill, semanticLabel 'Seçtiğiniz fotoğraf')
        IgnorePointer > CustomPaint:
          painter: _CircleFrame
      Padding(dolgu 20,16,20,20) > Column(çapraz stretch):
        Text('Fotoğrafı sürükleyin, iki parmağınızla yakınlaştırın.\nProfil fotoğrafınızı yalnızca siz görürsünüz.', textAlign center, white70 satır 1.45)
        · 18
        SizedBox(boy 54) > FilledButton(stil zemin primary, ön renk white, biçim yarıçap 22, yazı 16/w700, onPressed → _save) > Text('Kaydet')
_CircleFrame (CustomPainter); çizim aynen:
  {
    final frame = Offset.zero & size;
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(frame)
          ..addOval(frame),
        Paint()..color = const Color(0xA6000000),
      )
      ..drawOval(
        frame.deflate(1),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }
```

## P-17.3 · `lib/widgets/user_avatar.dart`

```text
UserAvatar(initials, role, userId, radius = 18):
  ListenableBuilder:
    color = roleColor(role)
    photo = userId == null ? yok : ProfileStore.instance.photoOf(userId!)
    CircleAvatar(radius radius, zemin color.withValues(alpha: .1), ön renk color):
      foregroundImage: photo == null ise:
        yok
      değilse:
        MemoryImage(photo)
      Text(initials, radius * .85/w800)
```

## P-17.4 · `lib/screens/profile/profile_support_screens.dart`

```text
_profilePage(title, child):
  Scaffold(zemin background, appBar screenAppBar(title)):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > child
_introStyle = muted satır 1.4
ChangePasswordScreen:
  _passwordField(controller, label, hidden, onToggle, validator, icon, helper, action):
    TextFormField(obscureText hidden, onFieldSubmitted → action == done ? (_) => _submit() : null, denetim() → validator):
      decoration: InputDecoration(etiket label, yardım helper):
        prefixIcon: Icon(icon)
        suffixIcon: IconButton(ipucu hidden ? '$label göster' : '$label gizle', icon hidden ? visibility_off_outlined : visibility_outlined, onPressed → onToggle)
  _profilePage(title 'Şifre Değiştir') > Form(anahtar _formKey) > ListView(dolgu 20,4,20,24):
    AppPanel > Row:
      TintedIcon(shield_outlined)
      · 14
      Expanded > Column(çapraz start):
        Text('Güçlü bir şifre seçin', 15.5/w800 ink)
        · 3
        Text('En az 8 karakter, harf ve rakam kullanın; adınız veya doğum tarihiniz gibi kolay tahmin edilen bilgilerden kaçının.', 12.5 muted satır 1.35)
    · 22
    _passwordField(label 'Mevcut şifre', hidden _hideCurrent)
    · 14
    _passwordField(label 'Yeni şifre', icon lock_reset_rounded, hidden _hideNew, helper 'En az 8 karakter, harf ve rakam')
    · 14
    _passwordField(label 'Yeni şifre tekrar', icon lock_reset_rounded, hidden _hideRepeat, action done)
    · 26
    ProfileSubmitButton(label 'Şifreyi Güncelle', busy _busy, onPressed → _submit)
PrivacyPermissionsScreen:
  settingsIcon =
    Icon(open_in_new_rounded, 19, renk muted)
  _profilePage(title 'Gizlilik ve İzinler') > ListView(dolgu 20,4,20,24):
    Text('Uygulamanın hangi izinleri neden kullandığını görün, yasal metinlere buradan ulaşın.', _introStyle)
    SettingsGroupLabel('Uygulama izinleri')
    SettingsGroup:
      SettingsTile(icon location_on_outlined, title 'Konum', subtitle 'Yakındaki hizmetleri göstermek ve bildirimlere konum eklemek için.', trailing settingsIcon, onTap → _permissionInfo(context, 'Konum'))
      SettingsTile(icon camera_alt_outlined, title 'Kamera', subtitle 'Arıza bildirimi ve profil fotoğrafı eklemek için.', trailing settingsIcon, onTap → _permissionInfo(context, 'Kamera'))
      SettingsTile(icon notifications_none_rounded, title 'Bildirimler', subtitle 'Talep durumları ve önemli duyurular hakkında bilgilendirme için.', trailing settingsIcon, onTap → _permissionInfo(context, 'Bildirim'))
    SettingsGroupLabel('Yasal metinler')
    SettingsGroup:
      SettingsTile(icon privacy_tip_outlined, title LegalText.kvkk.title, subtitle 'Kişisel verilerinizin nasıl işlendiği', onTap → showLegalTextSheet(context, LegalText.kvkk))
      SettingsTile(icon description_outlined, title LegalText.terms.title, subtitle 'Uygulamayı kullanırken uyulacak kurallar', onTap → showLegalTextSheet(context, LegalText.terms))
    · 14
    SampleNote('Kayıt olurken onayladığınız metinlerin aynısıdır.')
HelpSupportScreen:
  ListenableBuilder:
    _page(context)
  _questions():
    all = _articles.value
    all == null ise:
      AppPanel(dolgu EdgeInsets.zero):
        switch _articles.error:
          final message? → ErrorRetryView(message message, onRetry → _articles.retry)
          null → LoadingView(message 'Sorular yükleniyor…')
    query = searchKey(_query)
    matching =
      her final article in all için:
        searchKey('${article.question} ${article.answer}').contains(query) ise:
          article
    matching.isEmpty ise:
      AppPanel(dolgu EdgeInsets.zero):
        all.isEmpty ise:
          EmptyStateView(icon help_outline_rounded, title 'Henüz soru eklenmedi', message 'Sorunuz için aşağıdan bize ulaşabilirsiniz.')
        değilse:
          EmptyStateView(icon search_off_rounded, title 'Sonuç bulunamadı', message 'Farklı bir kelimeyle aramayı deneyin ya da aşağıdan bize ulaşın.')
    SettingsGroup(dividerIndent 16):
      her final article in matching için:
        ExpansionTile(biçim Border(), collapsedShape Border(), iconColor primaryDark, collapsedIconColor muted, tilePadding 16,2,12,2, childrenPadding 16,0,16,16, expandedCrossAxisAlignment start):
          key: PageStorageKey(article.id)
          title: Text(article.question, 14.5/w700 ink)
          Text(article.answer, _introStyle)
  _page():
    _profilePage(title 'Yardım ve Destek') > ListView(dolgu 20,4,20,24):
      Text('Size nasıl yardımcı olabiliriz?', _introStyle)
      · 14
      TextField(onChanged(value) → setState(() => _query = value)):
        decoration: InputDecoration(örnek yazı 'Yardım konularında ara'):
          prefixIcon: Icon(search_rounded)
          suffixIcon: _query.isEmpty ise:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', icon close_rounded, onPressed → _clearSearch)
      SettingsGroupLabel('Sık Sorulan Sorular')
      _questions()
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
        FilledButton.icon(stil zemin primary, en az boy 48, icon call_rounded, label 'Çağrı Merkezini Ara (${callCenter})', onPressed → callPhone(context, callCenter, name: 'Belediye Çağrı Merkezi'))
```
