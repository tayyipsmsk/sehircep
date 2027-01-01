# Vatandaş Ana Sayfası – Yerleşim ve Ölçüler

Küme: [08-citizen-home.md](../modules/08-citizen-home.md)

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

## P-8.2 · `lib/screens/citizen/home_live_cards.dart`

```text
homeCardDecoration = renk card, yarıçap 16, kenar 1px cardBorder
WeatherBadge:
  ListenableBuilder:
    failed = weather yok ve weather hatası var
    Semantics(button weather var ya da failed, okunan ad (weather: weather var → 'Hava durumu, {cityName}, {weather.temperature} derece, {weather.kind.label}'; yok ve failed → 'Hava durumu alınamadı. Yeniden dene'; yok → 'Hava durumu yükleniyor')) > CardButton(dolgu 8,8,12,8, dokununca → weather varsa showWeatherSheet(weather), değilse (failed ise weather.retry, değilse yok)) > Row(ana boyut min):
      Icon((failed ise refresh_rounded, değilse (weather.kind.icon(isDay weather.isDay), yoksa wb_cloudy_outlined)), renk primaryDark, 26)
      · 8
      Column(çapraz start):
        weather varsa:
          Text('{weather.temperature}°', 17/w800 ink satır 1)
        değilse:
          failed ise:
            Text('Yenile', 13/w700 primaryDark satır 17 / 13)
          değilse:
            ValuePlaceholder(en 34, boy 17)
        · 4
        Text(cityName, 11 muted)
MarketTicker:
  ListenableBuilder:
    failed = rates yok ve rates hatası var
    CardButton(dolgu 14,12,14,12, dokununca → failed ise rates.retry, değilse yok) > Column(çapraz start):
      Row:
        Icon(currency_exchange_rounded, renk primaryDark, 18)
        · 6
        Expanded > Text('Döviz & Değerli Madenler', 13/w800 ink)
        rates varsa:
          Text(shortDate(rates.date), 11 muted)
      · 8
      failed ise:
        RatesFailed
      değilse:
        RatesRow(rates)
RatesFailed:
  ConstrainedBox(sınır minHeight 33) > Row:
    Expanded > Text('Fiyatlar şu an alınamıyor.', 13 muted)
    · 10
    Icon(refresh_rounded, renk primaryDark, 18)
    · 4
    Text('Yenile', 13/w700 primaryDark)
RatesRow(rates):
  Row:
    [('USD', rates.usd), ('EUR', rates.eur), ('Gram Altın', rates.goldGram), ('Gram Gümüş', rates.silverGram)] içindeki her (label, value) için (sırası index):
      index > 0 ise:
        Container(en 1, boy 30, dış boşluk yatay 9, renk cardBorder)
      Expanded > MergeSemantics > Column(çapraz start):
        OneLine(label, 11/w600 muted)
        · 4
        value varsa:
          OneLine(shortLiraText(value), 14/w800 ink satır 16 / 14)
        değilse:
          ValuePlaceholder(en 40, boy 16)
OneLine(text, style):
  FittedBox(sığdırma scaleDown, hiza centerLeft) > Text(text, en çok satır 1, style)
CardButton(onTap, padding, child):
  Material(renk transparent) > Ink(süs homeCardDecoration) > InkWell(yarıçap 16, dokununca → onTap) > Padding(dolgu padding) > child
ValuePlaceholder(width, height):
  Semantics(okunan ad 'Bilgi yükleniyor') > Container(en width, boy height, renk 0xFFDDE7E6, yarıçap height / 2)
showWeatherSheet alt penceresi (tam boy açılabilir true, güvenli alan true, tutamaç true, zemin card):
  WeatherSheet(weather)
WeatherSheet(weather):
  SafeArea > SingleChildScrollView(dolgu 22,0,22,12) > Column(ana boyut min, çapraz stretch):
    Text('Hava Durumu', 20/w800 ink)
    · 2
    Text('{cityName} · saat {clockTime(weather.time)}', 13 muted)
    · 14
    buildNow
    · 8
    weather.days içindeki her day için (sırası index):
      index > 0 ise:
        Divider(boy 1, renk cardBorder)
      DayRow(day, today weather.time)
    · 4
    Align(hiza centerLeft) > TextButton(stil ön renk primaryDark, dolgu 0, yazı 12, basınca → DirectionsService.openPage(WeatherService.source)) > Text('Hava verileri: Open-Meteo.com')
  buildNow:
    Container(dolgu 16, renk softTint, yarıçap 16) > Row:
      Icon(weather.kind.icon(isDay weather.isDay), renk primaryDark, 44)
      · 14
      Text('{weather.temperature}°', 38/w800 ink satır 1.1)
      · 14
      Expanded > Column(çapraz start):
        Text(weather.kind.label, 15/w700 ink)
        · 2
        Text('Hissedilen {weather.feelsLike}°', 13 muted)
DayRow(forecast, today):
  MergeSemantics > Padding(dolgu dikey 11) > Row:
    Icon(forecast.kind.icon, renk primaryDark, 22)
    · 12
    Expanded > Column(çapraz start):
      Text(name, 14/w700 ink)
      Text(forecast.kind.label, 12 muted)
    · 10
    Text('{forecast.high}°', 15/w800 ink)
    · 8
    Text('{forecast.low}°', 15 muted)
```

## P-8.3 · `lib/screens/citizen/citizen_home.dart`

```text
teal = primaryDark
background = background
homeNewsCount = 5
CitizenHomeScreen:
  ringWidth = 78.0
  storyRow(now):
    rings:
      bütün StoryChannel değerleri içindeki her channel için:
        stories: status.storiesOf(channel, now); stories yok ya da stories doluysa:
          StoryRing(channel, stories, failed status.errorOf(channel) var, dokununca → openRing(channel))
    rings boşsa:
      boş (yer kaplamaz)
    Padding(dolgu alt 12) > SingleChildScrollView(scrollDirection horizontal, clipBehavior none) > Row(çapraz start):
      rings içindeki her ring için:
        SizedBox(en ringWidth) > ring
  newsArea:
    news yoksa:
      error = news hatası
      NewsNotice(simge (error yoksa yok, değilse cloud_off_rounded), yazı (error, yoksa 'Haberler yükleniyor…'), onRetry → error yoksa yok, değilse retryContent)
    news boşsa:
      NewsNotice(simge newspaper_outlined, yazı 'Henüz haber yok. Belediyenin duyuruları burada görünecek.')
    PageView.builder(itemCount news sayısı, sayfa değişince (index) → newsIndex: index):
      her öğe: Padding(dolgu sağ 9) > CityNewsCard(news (index. sıradaki), dokununca → openNews(news (index. sıradaki)))
  newsDots:
    count = news verisi sayısı, yoksa 0
    selected = newsIndex < count ise newsIndex, değilse count - 1
    SizedBox(boy 8) > Row(ana center):
      index, 0 ile count arasında (count hariç), her değer için:
        AnimatedContainer(süre 180 ms, dış boşluk yatay 3, en (selected = index ise 22, değilse 8), boy 8, renk (selected = index ise teal, değilse 0xFFB3C0C0), yarıçap 8)
  now = şu an
  Scaffold(zemin background):
    yan menü: CitizenDrawer(user, onFeature → openFeature)
    gövde: SafeArea > Builder:
      CustomScrollView(primary false):
        SliverFillRemaining(hasScrollBody false) > Padding(dolgu 20,4,20,14) > Column(çapraz stretch):
          Row:
            IconButton(ipucu 'Menüyü aç', simge menu_rounded 28, basınca → yan menü açılır)
            SmartCityLogo(boyut 32)
            · 8
            Expanded > Text(appName, en çok satır 1, taşma ellipsis, 20/w800 SmartCityLogo.ink)
            ListenableBuilder:
              unread = CitizenFeedStore.unreadCount
              IconButton(ipucu (unread = 0 ise 'Bildirimler', değilse 'Bildirimler, {unread} okunmamış'), basınca → openNotifications):
                simge: Badge.count(sayı unread, isLabelVisible unread > 0) > Icon(notifications_none_rounded)
            IconButton(ipucu 'Profil', basınca → profile):
              simge: user yoksa:
                CircleAvatar(yarıçap 18, zemin 0xFFD9E5E5, ön renk 0xFF18282A) > Icon(person_outline_rounded, 20)
              değilse:
                UserAvatar(initials initialsOf(user.name), role user.role, userId user.id)
          · 4
          Row(çapraz start):
            Expanded > Column(çapraz start):
              FittedBox(sığdırma scaleDown, hiza centerLeft) > Text((user yoksa 'Hoş geldiniz', değilse '{greetingFor(now)}, {user.name (ilk sözcüğü)}'), en çok satır 1, headlineMedium w800 ink)
              · 2
              Text(longDate(now), 14 muted)
            · 12
            WeatherBadge
          · 18
          ListenableBuilder:
            NowBuilder:
              storyRow(now)
          SectionHeading(newsTitle, onAll → openAllNews)
          · 4
          Expanded > MinIntrinsicHeight(boy newsMinHeight) > ListenableBuilder:
            newsArea
          · 10
          ListenableBuilder:
            newsDots
          · 18
          MarketTicker
    alt çubuk: SafeArea(üst false) > Container(renk white, dolgu 4,4,4,6) > Row:
      BottomItem(simge home_rounded, yazı 'Ana sayfa', seçili true)
      BottomItem(simge map_outlined, yazı 'Harita', dokununca → CitizenMapScreen açılır)
      Expanded > Column(ana boyut min):
        Semantics(button true, okunan ad 'Arıza Bildir') > Material(renk teal, biçim CircleBorder) > InkWell(dokununca → openInfrastructureReport) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      BottomItem(simge format_list_bulleted_rounded, yazı 'İşlemlerim', dokununca → openMyRequests)
      BottomItem(simge person_outline_rounded, yazı 'Profil', dokununca → profile)
funeralTitle = 'Cenaze Hizmetleri'
CitizenDrawer(user, onFeature):
  groups = [('Hizmetler', [(directions_bus_outlined, 'Ulaşım & Akıllı Durak'), (medication_outlined, pharmaciesTitle), (location_on_outlined, 'Acil Toplanma Alanları'), (spa_outlined, funeralTitle)]), ('Şehir Yaşamı', [(campaign_outlined, newsTitle), (map_outlined, guideTitle), (photo_camera_outlined, discoverTitle), (apartment_rounded, facilitiesTitle)])]
  Drawer(zemin white) > SafeArea > Column:
    ListTile(dolgu 20,14,12,10):
      solda: user yoksa:
        CircleAvatar(yarıçap 25, zemin teal, ön renk white) > Icon(person_outline_rounded)
      değilse:
        UserAvatar(initials initialsOf(user.name), role user.role, userId user.id, yarıçap 25)
      başlık: Text((user.name, yoksa 'Misafir'), en çok satır 1, taşma ellipsis, 17/w800 ink)
      alt yazı: Text((user yoksa 'Tüm hizmetler için giriş yapın', değilse 'Vatandaş Hesabı'), 13 muted)
    DrawerDivider
    Expanded > ListView(dolgu alt 8):
      groups içindeki her (title, items) için (sırası index):
        index > 0 ise:
          · 6
        DrawerGroupLabel(title)
        items içindeki her (icon, label) için:
          DrawerItem(simge icon, yazı label, dokununca → kapanır; onFeature(label))
    DrawerDivider
    Padding(dolgu dikey 6) > DrawerItem(simge (user yoksa login_rounded, değilse logout_rounded), yazı (user yoksa 'Giriş Yap / Kayıt Ol', değilse 'Çıkış Yap'), dokununca → returnToLogin)
DrawerDivider:
  Divider(boy 1, thickness 1, indent 20, endIndent 20, renk cardBorder)
DrawerGroupLabel(title):
  Semantics(header true) > Padding(dolgu 20,14,20,4) > Text(title, 13/w700 muted harf aralığı .2)
DrawerItem(icon, label, onTap):
  ListTile(dolgu yatay 20, minTileHeight 50, minVerticalPadding 5, horizontalTitleGap 14, dokununca → onTap):
    solda: TintedIcon(icon, boyut 38)
    başlık: Text(label, 15/w600 ink harf aralığı 0)
SectionHeading(title, onAll):
  Row:
    Expanded > Text(title, 19/w800 ink)
    TextButton(stil ön renk teal, en az 48×40, dolgu yatay 8, tapTargetSize shrinkWrap, yazı 14/w700, basınca → onAll) > Text('Tümü')
NewsNotice(text, icon, onRetry):
  Container(hiza center, dolgu yatay 24, süs homeCardDecoration) > SingleChildScrollView > Column(ana boyut min):
    icon yoksa:
      SizedBox.square(dimension 26) > CircularProgressIndicator(çizgi kalınlığı 3, renk teal)
    değilse:
      Icon(icon, 32, renk teal)
    · 10
    Text(text, yazı hizası center, muted satır 1.35)
    onRetry varsa:
      TextButton.icon(simge refresh_rounded 19, yazı 'Tekrar dene', basınca → onRetry)
StoryRing(channel, stories, failed, onTap):
  new = LinearGradient(başlangıç topRight, bitiş bottomLeft, renkler [0xFF095A62, 0xFF18A48F, 0xFFE8B773])
  ListenableBuilder:
    (state, description) = stories: yok ve failed → ('failed', 'yüklenemedi, yeniden denemek için dokunun'); yok → ('pending', 'yükleniyor'); stories hepsi CityStoryStore.isSeen → ('seen', '{stories sayısı} durum, görüldü'); diğer → ('unseen', '{stories sayısı} durum, yenisi var')
    filled = state = 'seen' ya da state = 'unseen'
    Semantics(okunan ad '{channel.label}, {description}', button state ≠ 'pending', dokununca → state = 'pending' ise yok, değilse onTap) > InkWell(yarıçap 40, dokununca → state = 'pending' ise yok, değilse onTap) > Column:
      Container(anahtar 'story_ring_{channel.name}_{state}', en 66, boy 66, dolgu 3, biçim circle, renk (state = 'seen' ise 0xFFB6C2BF, değilse yok), geçiş (state = 'unseen' ise new, değilse yok), kenar (filled ise yok, değilse 1.5px 0xFFCBD8D5)) > Container(dolgu 3, renk background, biçim circle) > DecoratedBox(renk (filled ise 0xFFE4EAE7, değilse yok), biçim circle) > Center > Icon((state: 'failed' → refresh_rounded; 'pending' → yok; diğer → channel.icon), renk (filled ise teal, değilse 0xFF9DB0AE), 29)
      · 7
      Text((state = 'pending' ise '', değilse channel.label), yazı hizası center, en çok satır 2, taşma ellipsis, 11 (filled ise yok, değilse muted) satır 1.15)
newsMinHeight = 190.0
CityNewsCard(news, onTap):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(dokununca → onTap) > Column(çapraz stretch):
    Expanded > NewsImage(news)
    Padding(dolgu 14,10,14,12) > Column(çapraz start):
      Row:
        Flexible > ContentTag(news.category.label)
        · 8
        Text(nearDay(news.publishedAt, şu an), 11.5 muted)
      · 6
      Text(news.title, en çok satır 2, taşma ellipsis, 14/w700 ink satır 1.3)
BottomItem(icon, label, onTap, selected (varsayılan false)):
  Expanded > InkWell(yarıçap 14, dokununca → onTap) > Container(dolgu yatay 2 dikey 7, renk (selected ise teal, değilse transparent), yarıçap 14) > Column(ana boyut min):
    Icon(icon, renk (selected ise white, değilse black87), 24)
    · 3
    Text(label, en çok satır 1, taşma ellipsis, 10 (selected ise white, değilse black87))
```
