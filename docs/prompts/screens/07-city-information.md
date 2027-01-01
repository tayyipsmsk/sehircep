# Şehir Bilgisi ve Durumlar – Yerleşim ve Ölçüler

Küme: [07-city-information.md](../modules/07-city-information.md)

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

## P-7.3 · `lib/screens/citizen/city_stories.dart`

```text
CityStoryViewer(rings, initialRing):
  button(child):
    Listener(onPointerDown → onButton: true) > child
  pageButton(label, page):
    Padding(dolgu üst 14) > button:
      OutlinedButton(stil ön renk primaryDark, kenar 1px cardBorder, en az boy 46, basınca → open(page)) > Text(label)
  story = stories (index. sıradaki)
  Scaffold(zemin background):
    gövde: LayoutBuilder:
      Semantics(okunan ad '{story.channel.label}, {index + 1} / {stories sayısı}. Duraklatmak için basılı tutun.', onIncrease → next, onDecrease → previous) > Listener(anahtar 'story-viewer', onPointerDown → pointerDown, onPointerUp (event) → pointerUp(event, bounds.maxWidth), onPointerCancel → pointerCancel) > Column:
        Expanded(pay 5) > Stack(sığdırma expand):
          ContentImage(story.channel.image):
            fallback: ColoredBox(renk 0xFF174E51)
          DecoratedBox(geçiş LinearGradient(başlangıç topCenter, bitiş center, renkler [0xBF001516, 0x00001516]))
          SafeArea(alt false) > Padding(dolgu 16,10,16,0) > Column(ana boyut min):
            ExcludeSemantics > AnimatedBuilder:
              Row:
                i, 0 ile stories sayısı arasında (stories sayısı hariç), her değer için:
                  Expanded > Padding(dolgu sağ (i = stories sayısı - 1 ise 0, değilse 5)) > ClipRRect(yarıçap 4) > LinearProgressIndicator(anahtar 'story-progress-{i}', değer (i = index ise progress.value, değilse (i < index ise 1, değilse 0)), en az boy 3, zemin white38):
                    valueColor: white
            · 12
            Row:
              CircleAvatar(zemin 0xFFD8F2EA) > Icon(story.channel.icon, renk primaryDark)
              · 10
              Expanded > Column(çapraz start):
                Text(story.channel.label, 16/w800 white)
                story.channel ≠ pharmacy ise:
                  Text(12 white):
                    relativeTime(story.publishedAt):
                      NowBuilder.now
                story.sample ise:
                  · 2
                  Container(dolgu yatay 7 dikey 2, renk white24, yarıçap 6) > Text('Örnek veri', 11/w600 white)
              button:
                IconButton(ipucu 'Kapat', renk white, simge close_rounded, basınca → geri dönülür)
        Expanded(pay 6) > SafeArea(üst false) > SingleChildScrollView(anahtar 'story-details-{ring}-{index}', dolgu 16,14,16,18) > Container(en sonsuz, dolgu 18, renk white, yarıçap 20, gölge [BoxShadow(renk 0x12053132, blurRadius 12, offset (0, 4))]) > Column(çapraz start):
          Text(story.headline, 22/w800 ink satır 1.15)
          story.description doluysa:
            · 9
            Text(story.description, 14 0xFF526365 satır 1.4)
          story.channel = assembly ve story.places doluysa:
            pageButton('Yol Tarifi'):
              CityInfoScreen(channel assembly, başlık 'Acil Toplanma Alanları')
          story.places doluysa:
            · 14
            ContentPlaceList(story.places, pharmacy story.channel = pharmacy)
          story.details doluysa:
            · 14
            ContentDetailList(story.details)
          story.noticeId varsa:
            pageButton('Duyuruyu Aç'):
              DeathNoticeDetailScreen(noticeId)
          · 16
          Row:
            Icon(touch_app_outlined, 16, renk muted)
            · 6
            Expanded > Text('Duraklatmak için basılı tutun, geçmek için dokunun.', 12 muted)
```

## P-7.4 · `lib/screens/citizen/content_widgets.dart`

```text
images = ('park': ('assets/images/city_park.png', center), 'transport': ('assets/images/transport_hero.png', Alignment(.55, 0)), 'water': ('assets/images/story_water.png', center), 'power': ('assets/images/story_power.png', center), 'roadwork': ('assets/images/story_roadwork.png', center), 'pharmacy': ('assets/images/story_pharmacy.png', center), 'assembly': ('assets/images/story_meeting.png', center), 'memorial': ('assets/images/story_memorial.png', center), 'bridge': ('assets/images/news_bridge.png', center), 'hospital': ('assets/images/news_hospital.png', center), 'concert': ('assets/images/news_concert.png', center), 'monument': ('assets/images/place_monument.png', center), 'castle': ('assets/images/place_castle.png', center), 'museum': ('assets/images/place_museum.png', center), 'streets': ('assets/images/place_streets.png', center), 'mosque': ('assets/images/place_mosque.png', center), 'swans': ('assets/images/place_swans.png', center))
ContentImage(name, fallback):
  image = images içinden name
  image yoksa:
    fallback
  (asset, alignment) = image
  Image.asset(asset, sığdırma cover, hiza alignment, excludeFromSemantics true):
    errorBuilder: EmptyImageBox
ChannelBanner(channel):
  ClipRRect(yarıçap 18) > SizedBox(boy 150) > ContentImage(channel.image):
    fallback: ColoredBox(renk softTint) > Icon(channel.icon, 54, renk primaryDark)
ContentHeading(title, description (varsayılan '')):
  Column(çapraz start):
    Text(title, 18/w800 ink)
    description doluysa:
      · 4
      Text(description, 13 muted satır 1.4)
NewsImage(news, iconSize (varsayılan 54)):
  color = news.category.color
  ContentImage(news.image):
    fallback: ColoredBox(renk color) > Stack(sığdırma expand):
      CustomPaint:
        painter: CityIllustrationPainter(color)
      Align:
        hiza: Alignment(.62, -.2)
        Icon(news.category.icon, iconSize, renk white %80)
CityIllustrationPainter:
  Sırayla üst üste çizilir (en ve boy çizim alanınındır):
  1. Güneş: merkezi enin .18'i, boyun .27'si; yarıçapı 24, beyaz %28.
  2. Zemin: boyun .70'inden aşağısı tam en dikdörtgen, 0xFF6B8F88 %65.
  3. Yedi bina (0–6): tabanı boyun .70'inde, solu sırası × en / 7, genişliği en / 10; yükseklik 20 + (sıranın 3'e bölümünden
     kalan) × 12. Renk 0xFF456D70 %52.
ContentTag(label):
  Container(dolgu yatay 8 dikey 3, renk softTint, yarıçap 8) > Text(label, 11/w700 primaryDark)
ContentParagraphs(text):
  Column(çapraz start):
    text, '\n\n' ile bölünmüş içindeki her paragraph için:
      paragraph (kırpılmış) doluysa:
        Padding(dolgu üst 14) > Text(paragraph (kırpılmış), 14.5 ink satır 1.5)
ContentDetailList(items, onCard (varsayılan true)):
  Container(renk (onCard ise background, değilse card), yarıçap (onCard ise 14, değilse 18), kenar (onCard ise yok, değilse 1px cardBorder)) > Column:
    items içindeki her item için (sırası index):
      index > 0 ise:
        Divider(boy 1, indent 48, renk 0xFFDCE7E5)
      Padding(dolgu yatay 12 dikey 11) > Row:
        Icon(iconFor(item.label), 20, renk primary)
        · 14
        Expanded > Column(çapraz start):
          Text(item.label, 11 muted)
          · 2
          Text(item.value, 14/w700 ink)
ContentPlaceList(places, pharmacy):
  Column:
    places içindeki her place için (sırası index):
      Container(dış boşluk üst (index = 0 ise 0, değilse 8), dolgu 12, renk background, yarıçap 14) > Row(çapraz start):
        Container(dolgu 7, renk white, yarıçap 10) > Icon((pharmacy ise local_pharmacy_outlined, değilse place_outlined), 20, renk primary)
        · 12
        Expanded > Column(çapraz start):
          Text(place.name, 14/w700 ink)
          · 3
          Text(place.address, 12 muted satır 1.35)
```

## P-7.4 · `lib/screens/citizen/news_screen.dart`

```text
newsTitle = 'Şehirdeki Gelişmeler'
NewsScreen:
  Scaffold(zemin background, appBar screenAppBar(newsTitle)):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24, children content)
  content:
    all = news verisi
    all yoksa:
      news hatası var (message) ise:
        ErrorRetryView(ileti message, onRetry → news.retry)
      değilse:
        LoadingView(ileti 'Haberler yükleniyor…')
    all boşsa:
      EmptyStateView(simge newspaper_outlined, başlık 'Henüz haber yok', ileti 'Şehrin gelişmeleri ve etkinlikleri burada yayımlanacak.')
    categories:
      bütün NewsCategory değerleri içindeki her category için:
        all içinde aynı category olan varsa:
          category
    selected = categories içinde category varsa category, değilse yok
    news hatası var (message) ise:
      ErrorBanner(ileti message, onRetry → news.retry)
    Wrap(aralık 8, satır aralığı 8):
      [yok, categories] içindeki her category için:
        AppChoiceChip(yazı (category.label, yoksa 'Tümü'), seçili selected = category, seçilince → category: category)
    · 14
    all içindeki her news için:
      selected yok ya da news.category = selected ise:
        NewsCard(news)
    all içinde sample olan varsa:
      · 4
      SampleNote('Örnek haberler gösterilmektedir.')
NewsCard(news):
  Padding(dolgu alt 10) > Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(dokununca → openNews(news)) > Padding(dolgu 12) > Row(çapraz start):
    ClipRRect(yarıçap 12) > SizedBox.square(dimension 84) > NewsImage(news, iconSize 30)
    · 12
    Expanded > Column(çapraz start):
      Wrap(aralık 8, satır aralığı 4, çapraz center):
        ContentTag(news.category.label)
        Text(nearDay(news.publishedAt, şu an), 12 muted)
      · 6
      Text(news.title, 14.5/w800 ink satır 1.25)
      news.summary doluysa:
        · 4
        Text(news.summary, en çok satır 2, taşma ellipsis, 12.5 muted satır 1.3)
```

## P-7.4 · `lib/screens/citizen/news_detail_screen.dart`

```text
NewsDetailScreen(news):
  Scaffold(zemin background, appBar screenAppBar('Haber Detayı')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListView(dolgu 20,4,20,24):
      ClipRRect(yarıçap 18) > SizedBox(boy 200) > NewsImage(news)
      · 14
      Row:
        ContentTag(news.category.label)
        · 8
        Expanded > Text(fullDate(news.publishedAt), 12.5 muted)
      · 10
      Text(news.title, 22/w800 ink satır 1.2)
      news.summary doluysa:
        · 8
        Text(news.summary, 14.5 muted satır 1.4)
      news.details doluysa:
        · 16
        ContentDetailList(news.details, onCard false)
      ContentParagraphs(news.body)
      news.sample ise:
        · 18
        SampleNote('Örnek haberdir; yer ve tarihler kurgudur.')
```

## P-7.5 · `lib/screens/citizen/city_guide_screen.dart`

```text
guideTitle = 'Kent Rehberi'
CityGuideScreen(group):
  Scaffold(zemin background, appBar screenAppBar(guideTitle)):
    gövde: SafeArea(üst false) > ListenableBuilder:
      Column(çapraz stretch):
        buildFilters
        places.loading ise:
          LinearProgressIndicator(en az boy 3, renk primary, zemin softTint)
        places hatası var (message) ise:
          ErrorBanner(ileti message, onRetry → places.retry)
        Expanded > buildMap
  buildFilters:
    Column(çapraz start):
      Padding(dolgu yatay 16) > TextField(değişince (value) → search: value; selectedId boşalır, klavyeden onaylanınca → searchDone):
        süs: InputDecoration(örnek yazı 'Yer, tesis veya mahalle ara', hintStyle 14 muted, isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          ön simge: Icon(search_rounded, renk muted)
      SingleChildScrollView(scrollDirection horizontal, dolgu 16,6,16,8) > Row(aralık 8):
        [yok, bütün PlaceGroup değerleri] içindeki her group için:
          AppChoiceChip(yazı (group.label, yoksa 'Tümü'), simge group.icon, iconColor group.color, seçili group seçili, seçilince → showGroup(group))
  buildMap:
    Stack:
      Positioned.fill > CityMap(center mapCenter, zoom 12.5, onReady → mapReady: true; WidgetsBinding.addPostFrameCallback(mounted ise positionMap), dokununca → selectedId boşalır, onMoved → positioned: true):
        layers: 
          MarkerLayer:
            markers: 
              userPoint var (point) ise:
                userMarker(point)
              visible içindeki her place için:
                place ≠ selected ise:
                  marker(place, seçili false)
              selected varsa:
                marker(selected, seçili true)
      places verisi boşsa:
        Align:
          hiza: Alignment(0, -.6)
          MapMessage('Haritaya henüz yer eklenmedi.')
      selected var (place) ise:
        Positioned(sol 0, sağ 0, alt 0) > PlaceSheet(place, onClose → selectedId boşalır)
      değilse:
        Positioned(sağ 12, alt 12) > Column(aralık 10):
          MapRoundButton(simge zoom_out_map_rounded, ipucu 'Tüm yerleri göster', basınca → showAll)
          MapRoundButton(simge my_location_rounded, ipucu 'Konumuma git', meşgul locating, basınca → goToUser)
  marker(place, selected):
    Marker(anahtar 'place-{place.id}', point place.location, en 44, boy 44) > Semantics(button true, okunan ad '{place.type.label}: {place.name}') > GestureDetector(dokununca → select(place)) > Center > Container(en (selected ise 42, değilse 32), boy (selected ise 42, değilse 32), renk place.group.color, biçim circle, kenar 2.5px white, gölge [BoxShadow(renk black38, blurRadius 5, offset (0, 2))]) > Icon(place.type.icon, (selected ise 22, değilse 16), renk white)
MapMessage(text):
  Material(renk card, yükselti 3, shadowColor black38, yarıçap 14) > Padding(dolgu yatay 16 dikey 12) > Text(text, ink)
PlaceSheet(place, onClose):
  Material(renk card, yükselti 10, shadowColor black26, yarıçap top 24) > Padding(dolgu 16,16,16,14) > Column(ana boyut min):
    Row(çapraz start):
      ClipRRect(yarıçap 14) > SizedBox.square(dimension 84) > PlaceImage(place)
      · 14
      Expanded > Column(çapraz start):
        ContentTag(place.type.label)
        · 6
        Text(place.name, 16.5/w800 ink satır 1.2)
        PlaceDistrict(place)
      IconButton(ipucu 'Kartı kapat', visualDensity VisualDensity.compact, simge close 20, basınca → onClose)
    · 14
    Row(aralık 10):
      Expanded > OutlinedButton.icon(stil en az 0×44, ön renk primaryDark, kenar 1px cardBorder, simge directions_outlined 18, basınca → openDirections(place.location)):
        yazı: FittedBox > Text('Yol Tarifi')
      Expanded > FilledButton(stil en az 0×44, zemin primaryDark, basınca → openPlace(place)) > Text('Ayrıntılar')
```

## P-7.5 · `lib/screens/citizen/city_places_screen.dart`

```text
discoverTitle = 'Şehrimizi Keşfet'
facilitiesTitle = 'Tesisler'
CityPlacesScreen(group):
  Scaffold(zemin background):
    üst çubuk: screenAppBar((sights ise discoverTitle, değilse facilitiesTitle)):
      düğmeler: 
        Padding(dolgu sağ 12) > TextButton.icon(simge map_outlined 19, yazı 'Haritada Gör', basınca → openMap)
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24, children content)
  content:
    places = places verisi içinde aynı group olanlar
    places yoksa:
      places hatası var (message) ise:
        ErrorRetryView(ileti message, onRetry → places.retry)
      değilse:
        LoadingView(ileti 'Yerler yükleniyor…')
    places boşsa:
      EmptyStateView(simge group.icon, başlık (sights ise 'Henüz yer eklenmedi', değilse 'Henüz tesis eklenmedi'), ileti (sights ise 'Şehrin görülecek yerleri burada tanıtılacak.', değilse 'Belediyenin tesisleri burada listelenecek.'))
    types:
      bütün PlaceType değerleri içindeki her type için:
        places içinde aynı type olan varsa:
          type
    selected = types içinde type varsa type, değilse yok
    places hatası var (message) ise:
      ErrorBanner(ileti message, onRetry → places.retry)
    types sayısı > 1 ise:
      Wrap(aralık 8, satır aralığı 8):
        [yok, types] içindeki her type için:
          AppChoiceChip(yazı (type.label, yoksa 'Tümü'), seçili selected = type, seçilince → type: type)
      · 14
    places içindeki her place için:
      selected yok ya da place.type = selected ise:
        sights ise:
          SightCard(place)
        değilse:
          FacilityCard(place)
    places içinde sample olan varsa:
      · 4
      SampleNote('Örnek kayıtlar gösterilmektedir.')
PlaceCard(place, child):
  Padding(dolgu alt 12) > Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(dokununca → openPlace(place)) > child
SightCard(place):
  PlaceCard(place) > Column(çapraz stretch):
    SizedBox(boy 180) > PlaceImage(place, iconSize 48)
    Padding(dolgu 14,12,14,14) > Column(çapraz start):
      ContentTag(place.type.label)
      · 7
      PlaceName(place, boyut 17)
      PlaceDistrict(place)
      place.summary doluysa:
        · 6
        Text(place.summary, 13 muted satır 1.35)
FacilityCard(place):
  PlaceCard(place) > Padding(dolgu 14) > Row:
    TintedIcon(place.type.icon, boyut 48)
    · 14
    Expanded > Column(çapraz start):
      PlaceName(place, boyut 15)
      PlaceDistrict(place)
      place.details içindeki her detail için:
        detail.label = 'Saat' ise:
          Padding(dolgu üst 4) > Row:
            Icon(schedule_rounded, 15, renk primary)
            · 3
            Expanded > Text(detail.value, 12.5/w700 primaryDark)
    Icon(chevron_right_rounded, renk muted)
PlaceName(place, size):
  Text(place.name, size/w800 ink satır 1.25)
```

## P-7.5 · `lib/screens/citizen/place_detail_screen.dart`

```text
PlaceDetailScreen(place):
  Scaffold(zemin background, appBar screenAppBar(place.type.label)):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListView(dolgu 20,4,20,24):
      ClipRRect(yarıçap 18) > SizedBox(boy (place.image yoksa 120, değilse 200)) > PlaceImage(place, iconSize 54)
      · 16
      Text(place.name, 22/w800 ink satır 1.2)
      PlaceDistrict(place)
      place.summary doluysa:
        · 10
        Text(place.summary, 14.5 muted satır 1.4)
      place.details doluysa:
        · 16
        ContentDetailList(place.details, onCard false)
      ContentParagraphs(place.body)
      · 18
      MapPreview(point place.location, boy 160)
      · 12
      FilledButton.icon(stil en az boy 48, zemin primaryDark, simge directions_outlined 20, yazı 'Yol Tarifi Al', basınca → openDirections(place.location))
      place.sample ise:
        · 14
        SampleNote('Örnek kayıttır; gitmeden önce çalışma saatlerini kontrol edin.')
      değilse:
        place.image varsa:
          · 14
          SampleNote('Görsel temsilîdir.')
```

## P-7.5 · `lib/screens/citizen/place_widgets.dart`

```text
PlaceImage(place, iconSize (varsayılan 30)):
  ContentImage(place.image):
    fallback: ColoredBox(renk softTint) > Icon(place.type.icon, iconSize, renk primaryDark)
PlaceDistrict(place):
  place.district boşsa:
    boş (yer kaplamaz)
  değilse:
    Padding(dolgu üst 4) > Row:
      Icon(location_on_outlined, 15, renk muted)
      · 3
      Expanded > Text(place.district, 12.5 muted)
```

## P-7.6 · `lib/screens/citizen/nearby_place_list.dart`

```text
NearbyPlaceList(places, query (varsayılan '')):
  query = searchKey(query)
  cards:
    placesByDistance(places, userPoint) içindeki her item için (sırası index):
      searchKey('{item.place.name} {item.place.address}') içinde query varsa:
        PlaceCard(place item.place, meters item.meters, nearest index = 0 ve item.meters var)
  Column(çapraz stretch):
    hasLocations ise:
      buildLocation
    …cards
    cards boşsa:
      Padding(dolgu dikey 24) > Text('Aramanıza uyan sonuç bulunamadı.', yazı hizası center, 13.5 muted)
  buildLocation:
    locating ise:
      LocationLine(yazı 'Konumunuz bulunuyor…'):
        solda: SizedBox.square(dimension 18) > CircularProgressIndicator(çizgi kalınlığı 2.4, renk primary)
    userPoint varsa:
      LocationLine(yazı (failure yoksa 'Size en yakından uzağa sıralandı. Uzaklıklar kuş uçuşudur.', değilse 'Konumunuz yenilenemedi. Son bulunan konuma göre sıralı.')):
        solda: Icon(near_me_rounded, 18, renk primaryDark)
        sağda: IconButton(ipucu 'Konumumu yenile', simge refresh_rounded primaryDark, basınca → locate(ask true))
    needsSettings = failure.needsSettings
    Container(dolgu 14, renk softTint, yarıçap 14) > Column(çapraz stretch):
      Text((failure yoksa 'Size en yakın olanı üstte görmek için konumunuzu kullanın. Konumunuz kaydedilmez.', değilse (needsSettings ise 'Konum izni kapalı. Ayarlardan izin verirseniz liste size yakınlığa göre sıralanır.', değilse 'Konumunuz alınamadı. Telefonunuzun konumunu açıp izin verdikten sonra tekrar deneyin.')), 13 ink satır 1.4)
      · 10
      FilledButton.icon(stil en az boy 44, zemin primaryDark, simge (needsSettings ise settings_outlined, değilse near_me_rounded) 19, yazı (needsSettings ise 'Ayarları Aç', değilse (failure yoksa 'Konumumu Kullan', değilse 'Tekrar Dene')), basınca → needsSettings ise LocationService.openSettings, değilse locate(ask true))
LocationLine(leading, text, trailing):
  ConstrainedBox(sınır minHeight 48) > Row:
    leading
    · 10
    Expanded > Text(text, 12.5 muted satır 1.35)
    trailing (varsa)
PlaceCard(place, meters, nearest):
  Container(dış boşluk üst 10, dolgu 14,10,6,10, renk background, yarıçap 14, kenar (nearest ise 1.4px primary, değilse yok)) > Row:
    Expanded > Column(çapraz start):
      nearest ise:
        ContentTag('Size en yakın')
        · 5
      Text(place.name, 14.5/w700 ink)
      · 3
      Text(place.address içinde 'No: ' yerine 'No:\u00A0', 12 muted satır 1.35)
      meters varsa:
        · 4
        Text('{distanceLabel(meters)} uzağınızda', 13.5/w800 primaryDark)
    place.phone varsa:
      RoundAction(simge call_rounded, yazı 'Ara', basınca → callPhone(phone, name place.name))
    place.location varsa:
      RoundAction(simge directions_rounded, yazı 'Yol Tarifi', basınca → openDirections(location))
RoundAction(icon, label, onPressed):
  TextButton(stil ön renk primaryDark, en az 48×48, dolgu yatay 2 dikey 6, biçim yarıçap 12, basınca → onPressed) > Column(ana boyut min):
    CircleAvatar(yarıçap 17, zemin primaryDark) > Icon(icon, 20, renk white)
    · 4
    ConstrainedBox(sınır maxWidth 58) > Text(label, yazı hizası center, 11.5/w700)
```

## P-7.6 · `lib/screens/citizen/city_info_screen.dart`

```text
CityInfoScreen(channel, title):
  Scaffold(zemin background, appBar screenAppBar(title)):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      NowBuilder:
        ListView(dolgu 20,4,20,24, children content(now))
  content(now):
    stories = status.storiesOf(channel, now)
    stories yoksa:
      status.errorOf(channel) var (message) ise:
        ErrorRetryView(ileti message, onRetry → status.retry(channel))
      değilse:
        LoadingView
    stories boşsa:
      EmptyStateView(simge channel.icon, başlık 'Şu an yeni durum yok', ileti status.emptyText(channel, now))
    ChannelBanner(channel)
    stories içindeki her story için:
      · 12
      AppPanel > Column(çapraz start):
        ContentHeading(story.headline, description story.description)
        story.places doluysa:
          · 10
          NearbyPlaceList(story.places)
        story.details doluysa:
          · 14
          ContentDetailList(story.details)
    stories içinde sample olan varsa:
      · 14
      SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.')
```
