# Vatandaş Ana Sayfası – Yerleşim ve Ölçüler

Küme: [08-citizen-home.md](../modules/08-citizen-home.md)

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

## P-8.2 · `lib/screens/citizen/home_live_cards.dart`

```text
homeCardDecoration = renk card, yarıçap 16, kenar 1px cardBorder
WeatherBadge:
  ListenableBuilder:
    weather = _weather.value
    failed = weather == null && _weather.error != null
    Semantics(button weather != null || failed, label switch weather { final weather?: 'Hava durumu, ${AppBrand.cityName}, ${weather.temperature} derece, ${weather.kind.label}'; null when failed: 'Hava durumu alınamadı. Yeniden dene'; null: 'Hava durumu yükleniyor' }) > _CardButton(dolgu 8,8,12,8, onTap → weather != null ? () => _showWeatherSheet(context, weather) : failed ? _weather.retry : null) > Row(mainAxisSize min):
      Icon(failed ? refresh_rounded : weather?.kind.icon(isDay: weather.isDay) ?? wb_cloudy_outlined, renk primaryDark, 26)
      · 8
      Column(çapraz start):
        weather != null ise:
          Text('${weather.temperature}°', 17/w800 ink satır 1)
        değilse:
          failed ise:
            Text('Yenile', 13/w700 primaryDark satır 17 / 13)
          değilse:
            _ValuePlaceholder(en 34, boy 17)
        · 4
        Text(cityName, 11 muted)
MarketTicker:
  ListenableBuilder:
    rates = _rates.value
    failed = rates == null && _rates.error != null
    _CardButton(dolgu 14,12,14,12, onTap → failed ? _rates.retry : null) > Column(çapraz start):
      Row:
        Icon(currency_exchange_rounded, renk primaryDark, 18)
        · 6
        Expanded > Text('Döviz & Değerli Madenler', 13/w800 ink)
        rates != null ise:
          Text(shortDate(rates.date), 11 muted)
      · 8
      failed ise:
        _RatesFailed
      değilse:
        _RatesRow(rates)
_RatesFailed:
  ConstrainedBox(constraints minHeight 33) > Row:
    Expanded > Text('Fiyatlar şu an alınamıyor.', 13 muted)
    · 10
    Icon(refresh_rounded, renk primaryDark, 18)
    · 4
    Text('Yenile', 13/w700 primaryDark)
_RatesRow(rates):
  Row:
    her final (index, (label, value)) in [('USD', rates?.usd), ('EUR', rates?.eur), ('Gram Altın', rates?.goldGram), ('Gram Gümüş', rates?.silverGram)].indexed için:
      index > 0 ise:
        Container(en 1, boy 30, dış boşluk yatay 9, renk cardBorder)
      Expanded > MergeSemantics > Column(çapraz start):
        _OneLine(label, 11/w600 muted)
        · 4
        value != null ise:
          _OneLine(shortLiraText(value), 14/w800 ink satır 16 / 14)
        değilse:
          _ValuePlaceholder(en 40, boy 16)
_OneLine(text, style):
  FittedBox(fit scaleDown, hiza centerLeft) > Text(text, maxLines 1, style)
_CardButton(onTap, padding, child):
  Material(renk transparent) > Ink(süs homeCardDecoration) > InkWell(yarıçap 16, onTap → onTap) > Padding(dolgu padding) > child
_ValuePlaceholder(width, height):
  Semantics(label 'Bilgi yükleniyor') > Container(en width, boy height, renk 0xFFDDE7E6, yarıçap height / 2)
_showWeatherSheet alt penceresi (isScrollControlled true, useSafeArea true, showDragHandle true, zemin card):
  _WeatherSheet(weather)
_WeatherSheet(weather):
  SafeArea > SingleChildScrollView(dolgu 22,0,22,12) > Column(mainAxisSize min, çapraz stretch):
    Text('Hava Durumu', 20/w800 ink)
    · 2
    Text('${cityName} · saat ${clockTime(weather.time)}', 13 muted)
    · 14
    _buildNow()
    · 8
    her final (index, day) in weather.days.indexed için:
      index > 0 ise:
        Divider(boy 1, renk cardBorder)
      _DayRow(day, today weather.time)
    · 4
    Align(hiza centerLeft) > TextButton(stil ön renk primaryDark, dolgu EdgeInsets.zero, yazı 12, onPressed → DirectionsService.instance.openPage(WeatherService.source)) > Text('Hava verileri: Open-Meteo.com')
  _buildNow():
    Container(dolgu 16, renk softTint, yarıçap 16) > Row:
      Icon(weather.kind.icon(isDay: weather.isDay), renk primaryDark, 44)
      · 14
      Text('${weather.temperature}°', 38/w800 ink satır 1.1)
      · 14
      Expanded > Column(çapraz start):
        Text(weather.kind.label, 15/w700 ink)
        · 2
        Text('Hissedilen ${weather.feelsLike}°', 13 muted)
_DayRow(forecast, today):
  MergeSemantics > Padding(dolgu dikey 11) > Row:
    Icon(forecast.kind.icon(), renk primaryDark, 22)
    · 12
    Expanded > Column(çapraz start):
      Text(_name, 14/w700 ink)
      Text(forecast.kind.label, 12 muted)
    · 10
    Text('${forecast.high}°', 15/w800 ink)
    · 8
    Text('${forecast.low}°', 15 muted)
```

## P-8.3 · `lib/screens/citizen/citizen_home.dart`

```text
_teal = primaryDark
_background = background
_homeNewsCount = 5
CitizenHomeScreen:
  _ringWidth = 78.0
  _storyRow(now):
    rings =
      her final channel in StoryChannel.values için:
        _status.storiesOf(channel, now) case final stories when stories == null || stories.isNotEmpty ise:
          _StoryRing(channel channel, stories stories, failed _status.errorOf(channel) != null, onTap → _openRing(channel))
    rings.isEmpty ise:
      SizedBox.shrink
    Padding(dolgu alt 12) > SingleChildScrollView(scrollDirection horizontal, clipBehavior none) > Row(çapraz start):
      her final ring in rings için:
        SizedBox(en _ringWidth) > ring
  _newsArea():
    news = _news.value
    news == null ise:
      error = _news.error
      _NewsNotice(icon error == null ? yok : cloud_off_rounded, text error ?? 'Haberler yükleniyor…', onRetry → error == null ? null : _retryContent)
    news.isEmpty ise:
      _NewsNotice(icon newspaper_outlined, text 'Henüz haber yok. Belediyenin duyuruları burada görünecek.')
    PageView.builder(itemCount news.length, onPageChanged(index) → setState(() => _newsIndex = index)):
      itemBuilder: Padding(dolgu sağ 9) > _CityNewsCard(news[index], onTap → openNews(context, news[index]))
  _newsDots():
    count = _news.value?.length ?? 0
    selected = _newsIndex < count ? _newsIndex : count - 1
    SizedBox(boy 8) > Row(ana center):
      her var index = 0; index < count; index++ için:
        AnimatedContainer(duration 180 ms, dış boşluk yatay 3, en selected == index ? 22 : 8, boy 8, renk selected == index ? _teal : 0xFFB3C0C0, yarıçap 8)
  user = _user
  now = DateTime.now()
  Scaffold(zemin _background):
    drawer: _CitizenDrawer(user user, onFeature → _openFeature)
    body: SafeArea > Builder:
      CustomScrollView(primary false):
        SliverFillRemaining(hasScrollBody false) > Padding(dolgu 20,4,20,14) > Column(çapraz stretch):
          Row:
            IconButton(ipucu 'Menüyü aç', icon menu_rounded 28, onPressed → Scaffold.of(context).openDrawer())
            SmartCityLogo(size: 32)
            · 8
            Expanded > Text(AppBrand.appName, maxLines 1, overflow ellipsis, 20/w800 SmartCityLogo.ink)
            ListenableBuilder:
              unread = CitizenFeedStore.instance.unreadCount
              IconButton(ipucu unread == 0 ? 'Bildirimler' : 'Bildirimler, $unread okunmamış', onPressed → _openNotifications):
                icon: Badge.count(count unread, isLabelVisible unread > 0) > Icon(notifications_none_rounded)
            IconButton(ipucu 'Profil', onPressed → _profile):
              icon: user == null ise:
                CircleAvatar(radius 18, zemin 0xFFD9E5E5, ön renk 0xFF18282A) > Icon(person_outline_rounded, 20)
              değilse:
                UserAvatar(initials initialsOf(user.name), role user.role, userId user.id)
          · 4
          Row(çapraz start):
            Expanded > Column(çapraz start):
              FittedBox(fit scaleDown, hiza centerLeft) > Text(user == null ? 'Hoş geldiniz' : '${greetingFor(now)}, ${user.name.split(' ').first}', maxLines 1, headlineMedium w800 ink)
              · 2
              Text(longDate(now), 14 muted)
            · 12
            WeatherBadge
          · 18
          ListenableBuilder:
            NowBuilder:
              _storyRow(now)
          _SectionHeading(newsTitle, onAll → _openAllNews)
          · 4
          Expanded > _MinIntrinsicHeight(boy _newsMinHeight) > ListenableBuilder:
            _newsArea()
          · 10
          ListenableBuilder:
            _newsDots()
          · 18
          MarketTicker
    bottomNavigationBar: SafeArea(top false) > Container(renk white, dolgu 4,4,4,6) > Row:
      _BottomItem(icon home_rounded, label 'Ana sayfa', selected true)
      _BottomItem(icon map_outlined, label 'Harita', onTap → Navigator.push(sayfa(CitizenMapScreen())))
      Expanded > Column(mainAxisSize min):
        Semantics(button true, label 'Arıza Bildir') > Material(renk _teal, biçim CircleBorder) > InkWell(onTap → _openInfrastructureReport) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      _BottomItem(icon format_list_bulleted_rounded, label 'İşlemlerim', onTap → _openMyRequests)
      _BottomItem(icon person_outline_rounded, label 'Profil', onTap → _profile)
_funeralTitle = 'Cenaze Hizmetleri'
_CitizenDrawer(user, onFeature):
  _groups = [('Hizmetler', [(directions_bus_outlined, 'Ulaşım & Akıllı Durak'), (medication_outlined, pharmaciesTitle), (location_on_outlined, 'Acil Toplanma Alanları'), (spa_outlined, _funeralTitle)]), ('Şehir Yaşamı', [(campaign_outlined, newsTitle), (map_outlined, guideTitle), (photo_camera_outlined, discoverTitle), (apartment_rounded, facilitiesTitle)])]
  Drawer(zemin white) > SafeArea > Column:
    ListTile(dolgu 20,14,12,10):
      leading: user == null ise:
        CircleAvatar(radius 25, zemin _teal, ön renk white) > Icon(person_outline_rounded)
      değilse:
        UserAvatar(initials initialsOf(user!.name), role user!.role, userId user!.id, radius 25)
      title: Text(user?.name ?? 'Misafir', maxLines 1, overflow ellipsis, 17/w800 ink)
      subtitle: Text(user == null ? 'Tüm hizmetler için giriş yapın' : 'Vatandaş Hesabı', 13 muted)
    _DrawerDivider
    Expanded > ListView(dolgu alt 8):
      her final (index, (title, items)) in _groups.indexed için:
        index > 0 ise:
          · 6
        _DrawerGroupLabel(title)
        her final (icon, label) in items için:
          _DrawerItem(icon icon, label label, onTap → Navigator.pop(context); onFeature(label);)
    _DrawerDivider
    Padding(dolgu dikey 6) > _DrawerItem(icon user == null ? login_rounded : logout_rounded, label user == null ? 'Giriş Yap / Kayıt Ol' : 'Çıkış Yap', onTap → returnToLogin(context))
_DrawerDivider:
  Divider(boy 1, thickness 1, indent 20, endIndent 20, renk cardBorder)
_DrawerGroupLabel(title):
  Semantics(header true) > Padding(dolgu 20,14,20,4) > Text(title, 13/w700 muted harf aralığı .2)
_DrawerItem(icon, label, onTap):
  ListTile(dolgu yatay 20, minTileHeight 50, minVerticalPadding 5, horizontalTitleGap 14, onTap → onTap):
    leading: TintedIcon(icon, size: 38)
    title: Text(label, 15/w600 ink harf aralığı 0)
_SectionHeading(title, onAll):
  Row:
    Expanded > Text(title, 19/w800 ink)
    TextButton(stil ön renk _teal, en az 48×40, dolgu yatay 8, tapTargetSize shrinkWrap, yazı 14/w700, onPressed → onAll) > Text('Tümü')
_NewsNotice(text, icon, onRetry):
  Container(hiza center, dolgu yatay 24, süs homeCardDecoration) > SingleChildScrollView > Column(mainAxisSize min):
    icon == null ise:
      SizedBox.square(dimension 26) > CircularProgressIndicator(strokeWidth 3, renk _teal)
    değilse:
      Icon(icon, 32, renk _teal)
    · 10
    Text(text, textAlign center, muted satır 1.35)
    onRetry != null ise:
      TextButton.icon(icon refresh_rounded 19, label 'Tekrar dene', onPressed → onRetry)
_StoryRing(channel, stories, failed, onTap):
  _new = LinearGradient(begin: topRight, end: bottomLeft, colors: [0xFF095A62, 0xFF18A48F, 0xFFE8B773])
  ListenableBuilder:
    stories = this.stories
    final (state, description) = switch (stories) {null when failed => ('failed', 'yüklenemedi, yeniden denemek için dokunun'), null => ('pending', 'yükleniyor'), _ when stories.every(CityStoryStore.instance.isSeen) => ('seen', '${stories.length} durum, görüldü'), _ => ('unseen', '${stories.length} durum, yenisi var')};
    filled = state == 'seen' || state == 'unseen'
    Semantics(label '${channel.label}, $description', button state != 'pending', onTap → state == 'pending' ? null : onTap) > InkWell(yarıçap 40, onTap → state == 'pending' ? null : onTap) > Column:
      Container(anahtar 'story_ring_${channel.name}_$state', en 66, boy 66, dolgu 3, biçim circle, renk state == 'seen' ? 0xFFB6C2BF : yok, gradient state == 'unseen' ? _new : yok, kenar filled ? yok : 1.5px 0xFFCBD8D5) > Container(dolgu 3, renk _background, biçim circle) > DecoratedBox(renk filled ? 0xFFE4EAE7 : yok, biçim circle) > Center > Icon(switch state { 'failed': refresh_rounded; 'pending': yok; _: channel.icon }, renk filled ? _teal : 0xFF9DB0AE, 29)
      · 7
      Text(state == 'pending' ? '' : channel.label, textAlign center, maxLines 2, overflow ellipsis, 11 filled ? yok : muted satır 1.15)
_newsMinHeight = 190.0
_CityNewsCard(news, onTap):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(onTap → onTap) > Column(çapraz stretch):
    Expanded > NewsImage(news)
    Padding(dolgu 14,10,14,12) > Column(çapraz start):
      Row:
        Flexible > ContentTag(news.category.label)
        · 8
        Text(nearDay(news.publishedAt, DateTime.now()), 11.5 muted)
      · 6
      Text(news.title, maxLines 2, overflow ellipsis, 14/w700 ink satır 1.3)
_BottomItem(icon, label, onTap, selected = false):
  Expanded > InkWell(yarıçap 14, onTap → onTap) > Container(dolgu yatay 2 dikey 7, renk selected ? _teal : transparent, yarıçap 14) > Column(mainAxisSize min):
    Icon(icon, renk selected ? white : black87, 24)
    · 3
    Text(label, maxLines 1, overflow ellipsis, 10 selected ? white : black87)
```
