# Şehir Bilgisi ve Durumlar – Yerleşim ve Ölçüler

Küme: [07-city-information.md](../modules/07-city-information.md)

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

## P-7.3 · `lib/screens/citizen/city_stories.dart`

```text
CityStoryViewer(rings, initialRing):
  _button(child):
    Listener(onPointerDown → _onButton = true) > child
  _pageButton(label, page):
    Padding(dolgu üst 14) > _button:
      OutlinedButton(stil ön renk primaryDark, kenar 1px cardBorder, en az boy 46, onPressed → _open(page)) > Text(label)
  story = _stories[_index]
  Scaffold(zemin background):
    body: LayoutBuilder:
      Semantics(label '${story.channel.label}, ${_index + 1} / ${_stories.length}. Duraklatmak için basılı tutun.', onIncrease → _next, onDecrease → _previous) > Listener(anahtar 'story-viewer', onPointerDown → _pointerDown, onPointerUp(event) → _pointerUp(event, bounds.maxWidth), onPointerCancel → _pointerCancel) > Column:
        Expanded(flex 5) > Stack(fit expand):
          ContentImage(story.channel.image):
            fallback: ColoredBox(renk 0xFF174E51)
          DecoratedBox(gradient LinearGradient(begin: topCenter, end: center, colors: [0xBF001516, 0x00001516]))
          SafeArea(bottom false) > Padding(dolgu 16,10,16,0) > Column(mainAxisSize min):
            ExcludeSemantics > AnimatedBuilder:
              Row:
                her var i = 0; i < _stories.length; i++ için:
                  Expanded > Padding(dolgu sağ i == _stories.length - 1 ? 0 : 5) > ClipRRect(yarıçap 4) > LinearProgressIndicator(anahtar 'story-progress-$i', value i == _index ? _progress.value : i < _index ? 1 : 0, minHeight 3, zemin white38):
                    valueColor: AlwaysStoppedAnimation<Color>(white)
            · 12
            Row:
              CircleAvatar(zemin 0xFFD8F2EA) > Icon(story.channel.icon, renk primaryDark)
              · 10
              Expanded > Column(çapraz start):
                Text(story.channel.label, 16/w800 white)
                story.channel != StoryChannel.pharmacy ise:
                  Text(12 white):
                    relativeTime(story.publishedAt):
                      NowBuilder.now
                story.sample ise:
                  · 2
                  Container(dolgu yatay 7 dikey 2, renk white24, yarıçap 6) > Text('Örnek veri', 11/w600 white)
              _button:
                IconButton(ipucu 'Kapat', renk white, icon close_rounded, onPressed → Navigator.maybePop())
        Expanded(flex 6) > SafeArea(top false) > SingleChildScrollView(anahtar 'story-details-$_ring-$_index', dolgu 16,14,16,18) > Container(en double.infinity, dolgu 18, renk white, yarıçap 20, boxShadow [BoxShadow(color: 0x12053132, blurRadius: 12, offset: (0, 4))]) > Column(çapraz start):
          Text(story.headline, 22/w800 ink satır 1.15)
          story.description.isNotEmpty ise:
            · 9
            Text(story.description, 14 0xFF526365 satır 1.4)
          story.channel == StoryChannel.assembly && story.places.isNotEmpty ise:
            _pageButton('Yol Tarifi'):
              CityInfoScreen(channel StoryChannel.assembly, title 'Acil Toplanma Alanları')
          story.places.isNotEmpty ise:
            · 14
            ContentPlaceList(story.places, pharmacy story.channel == StoryChannel.pharmacy)
          story.details.isNotEmpty ise:
            · 14
            ContentDetailList(story.details)
          story.noticeId case final noticeId? ise:
            _pageButton('Duyuruyu Aç'):
              DeathNoticeDetailScreen(noticeId noticeId)
          · 16
          Row:
            Icon(touch_app_outlined, 16, renk muted)
            · 6
            Expanded > Text('Duraklatmak için basılı tutun, geçmek için dokunun.', 12 muted)
```

## P-7.4 · `lib/screens/citizen/content_widgets.dart`

```text
_images = <String, (String, Alignment)>{'park' : ('assets/images/city_park.png', center), 'transport' : ('assets/images/transport_hero.png', Alignment(.55, 0)), 'water' : ('assets/images/story_water.png', center), 'power' : ('assets/images/story_power.png', center), 'roadwork' : ('assets/images/story_roadwork.png', center), 'pharmacy' : ('assets/images/story_pharmacy.png', center), 'assembly' : ('assets/images/story_meeting.png', center), 'memorial' : ('assets/images/story_memorial.png', center), 'bridge' : ('assets/images/news_bridge.png', center), 'hospital' : ('assets/images/news_hospital.png', center), 'concert' : ('assets/images/news_concert.png', center), 'monument' : ('assets/images/place_monument.png', center), 'castle' : ('assets/images/place_castle.png', center), 'museum' : ('assets/images/place_museum.png', center), 'streets' : ('assets/images/place_streets.png', center), 'mosque' : ('assets/images/place_mosque.png', center), 'swans' : ('assets/images/place_swans.png', center)}
ContentImage(name, fallback):
  image = _images[name]
  image == null ise:
    fallback
  final (asset, alignment) = image;
  Image.asset(asset, fit cover, hiza alignment, excludeFromSemantics true):
    errorBuilder: EmptyImageBox
ChannelBanner(channel):
  ClipRRect(yarıçap 18) > SizedBox(boy 150) > ContentImage(channel.image):
    fallback: ColoredBox(renk softTint) > Icon(channel.icon, 54, renk primaryDark)
ContentHeading(title, description = ''):
  Column(çapraz start):
    Text(title, 18/w800 ink)
    description.isNotEmpty ise:
      · 4
      Text(description, 13 muted satır 1.4)
NewsImage(news, iconSize = 54):
  color = news.category.color
  ContentImage(news.image):
    fallback: ColoredBox(renk color) > Stack(fit expand):
      CustomPaint:
        painter: _CityIllustrationPainter(color)
      Align:
        alignment: Alignment(.62, -.2)
        Icon(news.category.icon, iconSize, renk white.withValues(alpha: .8))
_CityIllustrationPainter (CustomPainter); çizim aynen:
  {
    final paint = Paint()..color = Colors.white.withValues(alpha: .28);
    canvas.drawCircle(Offset(size.width * .18, size.height * .27), 24, paint);
    paint.color = const Color(0xFF6B8F88).withValues(alpha: .65);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .70, size.width, size.height * .3),
      paint,
    );
    paint.color = const Color(0xFF456D70).withValues(alpha: .52);
    for (var i = 0; i < 7; i++) {
      final height = 20.0 + (i % 3) * 12;
      canvas.drawRect(
        Rect.fromLTWH(
          i * size.width / 7,
          size.height * .70 - height,
          size.width / 10,
          height,
        ),
        paint,
      );
    }
  }
ContentTag(label):
  Container(dolgu yatay 8 dikey 3, renk softTint, yarıçap 8) > Text(label, 11/w700 primaryDark)
ContentParagraphs(text):
  Column(çapraz start):
    her final paragraph in text.split('\n\n') için:
      paragraph.trim().isNotEmpty ise:
        Padding(dolgu üst 14) > Text(paragraph.trim(), 14.5 ink satır 1.5)
ContentDetailList(items, onCard = true):
  Container(renk onCard ? background : card, yarıçap onCard ? 14 : 18, kenar onCard ? yok : 1px cardBorder) > Column:
    her final (index, item) in items.indexed için:
      index > 0 ise:
        Divider(boy 1, indent 48, renk 0xFFDCE7E5)
      Padding(dolgu yatay 12 dikey 11) > Row:
        Icon(_iconFor(item.label), 20, renk primary)
        · 14
        Expanded > Column(çapraz start):
          Text(item.label, 11 muted)
          · 2
          Text(item.value, 14/w700 ink)
ContentPlaceList(places, pharmacy):
  Column:
    her final (index, place) in places.indexed için:
      Container(dış boşluk üst index == 0 ? 0 : 8, dolgu 12, renk background, yarıçap 14) > Row(çapraz start):
        Container(dolgu 7, renk white, yarıçap 10) > Icon(pharmacy ? local_pharmacy_outlined : place_outlined, 20, renk primary)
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
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24, children _content())
  _content():
    all = _news.value
    all == null ise:
      _news.error case final message? ise:
        ErrorRetryView(message message, onRetry → _news.retry)
      değilse:
        LoadingView(message 'Haberler yükleniyor…')
    all.isEmpty ise:
      EmptyStateView(icon newspaper_outlined, title 'Henüz haber yok', message 'Şehrin gelişmeleri ve etkinlikleri burada yayımlanacak.')
    categories =
      her final category in NewsCategory.values için:
        all.any((news) => news.category == category) ise:
          category
    selected = categories.contains(_category) ? _category : yok
    _news.error case final message? ise:
      ErrorBanner(message message, onRetry → _news.retry)
    Wrap(aralık 8, satır aralığı 8):
      her final category in [null, ...categories] için:
        AppChoiceChip(label category?.label ?? 'Tümü', selected selected == category, onSelected → setState(() => _category = category))
    · 14
    her final news in all için:
      selected == null || news.category == selected ise:
        _NewsCard(news)
    all.any((news) => news.sample) ise:
      · 4
      SampleNote('Örnek haberler gösterilmektedir.')
_NewsCard(news):
  Padding(dolgu alt 10) > Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(onTap → openNews(context, news)) > Padding(dolgu 12) > Row(çapraz start):
    ClipRRect(yarıçap 12) > SizedBox.square(dimension 84) > NewsImage(news, iconSize 30)
    · 12
    Expanded > Column(çapraz start):
      Wrap(aralık 8, satır aralığı 4, çapraz center):
        ContentTag(news.category.label)
        Text(nearDay(news.publishedAt, DateTime.now()), 12 muted)
      · 6
      Text(news.title, 14.5/w800 ink satır 1.25)
      news.summary.isNotEmpty ise:
        · 4
        Text(news.summary, maxLines 2, overflow ellipsis, 12.5 muted satır 1.3)
```

## P-7.4 · `lib/screens/citizen/news_detail_screen.dart`

```text
NewsDetailScreen(news):
  Scaffold(zemin background, appBar screenAppBar('Haber Detayı')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListView(dolgu 20,4,20,24):
      ClipRRect(yarıçap 18) > SizedBox(boy 200) > NewsImage(news)
      · 14
      Row:
        ContentTag(news.category.label)
        · 8
        Expanded > Text(fullDate(news.publishedAt), 12.5 muted)
      · 10
      Text(news.title, 22/w800 ink satır 1.2)
      news.summary.isNotEmpty ise:
        · 8
        Text(news.summary, 14.5 muted satır 1.4)
      news.details.isNotEmpty ise:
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
    body: SafeArea(top false) > ListenableBuilder:
      Column(çapraz stretch):
        _buildFilters()
        _places.loading ise:
          LinearProgressIndicator(minHeight 3, renk primary, zemin softTint)
        _places.error case final message? ise:
          ErrorBanner(message message, onRetry → _places.retry)
        Expanded > _buildMap()
  _buildFilters():
    Column(çapraz start):
      Padding(dolgu yatay 16) > TextField(onChanged(value) → setState(() {_search = value; _selectedId = null;}), onSubmitted → _searchDone()):
        decoration: InputDecoration(örnek yazı 'Yer, tesis veya mahalle ara', hintStyle 14 muted, isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          prefixIcon: Icon(search_rounded, renk muted)
      SingleChildScrollView(scrollDirection horizontal, dolgu 16,6,16,8) > Row(aralık 8):
        her final group in [null, ...PlaceGroup.values] için:
          AppChoiceChip(label group?.label ?? 'Tümü', icon group?.icon, iconColor group?.color, selected _group == group, onSelected → _showGroup(group))
  _buildMap():
    visible = _visible
    Stack:
      Positioned.fill > CityMap(center mapCenter, zoom 12.5, onReady → _mapReady = true; WidgetsBinding.instance.addPostFrameCallback((_) {if (mounted) _positionMap();});, onTap → setState(() => _selectedId = null), onMoved → _positioned = true):
        layers: 
          MarkerLayer:
            markers: 
              _userPoint case final point? ise:
                userMarker(point)
              her final place in visible için:
                place != selected ise:
                  _marker(place, selected false)
              selected != null ise:
                _marker(selected, selected true)
      _places.value?.isEmpty ?? false ise:
        Align:
          alignment: Alignment(0, -.6)
          _MapMessage('Haritaya henüz yer eklenmedi.')
      selected case final place? ise:
        Positioned(left 0, right 0, bottom 0) > _PlaceSheet(place place, onClose → setState(() => _selectedId = null))
      değilse:
        Positioned(right 12, bottom 12) > Column(aralık 10):
          MapRoundButton(icon zoom_out_map_rounded, ipucu 'Tüm yerleri göster', onPressed → _showAll)
          MapRoundButton(icon my_location_rounded, ipucu 'Konumuma git', busy _locating, onPressed → _goToUser)
  _marker(place, selected):
    Marker(anahtar 'place-${place.id}', point place.location, en 44, boy 44) > Semantics(button true, label '${place.type.label}: ${place.name}') > GestureDetector(onTap → _select(place)) > Center > Container(en selected ? 42 : 32, boy selected ? 42 : 32, renk place.group.color, biçim circle, kenar 2.5px white, boxShadow [BoxShadow(color: black38, blurRadius: 5, offset: (0, 2))]) > Icon(place.type.icon, selected ? 22 : 16, renk white)
_MapMessage(text):
  Material(renk card, yükselti 3, shadowColor black38, yarıçap 14) > Padding(dolgu yatay 16 dikey 12) > Text(text, ink)
_PlaceSheet(place, onClose):
  Material(renk card, yükselti 10, shadowColor black26, yarıçap top 24) > Padding(dolgu 16,16,16,14) > Column(mainAxisSize min):
    Row(çapraz start):
      ClipRRect(yarıçap 14) > SizedBox.square(dimension 84) > PlaceImage(place)
      · 14
      Expanded > Column(çapraz start):
        ContentTag(place.type.label)
        · 6
        Text(place.name, 16.5/w800 ink satır 1.2)
        PlaceDistrict(place)
      IconButton(ipucu 'Kartı kapat', visualDensity VisualDensity.compact, icon close 20, onPressed → onClose)
    · 14
    Row(aralık 10):
      Expanded > OutlinedButton.icon(stil en az 0×44, ön renk primaryDark, kenar 1px cardBorder, icon directions_outlined 18, onPressed → openDirections(context, place.location)):
        label: FittedBox > Text('Yol Tarifi')
      Expanded > FilledButton(stil en az 0×44, zemin primaryDark, onPressed → openPlace(context, place)) > Text('Ayrıntılar')
```

## P-7.5 · `lib/screens/citizen/city_places_screen.dart`

```text
discoverTitle = 'Şehrimizi Keşfet'
facilitiesTitle = 'Tesisler'
CityPlacesScreen(group):
  Scaffold(zemin background):
    appBar: screenAppBar(_sights ? discoverTitle : facilitiesTitle):
      actions: 
        Padding(dolgu sağ 12) > TextButton.icon(icon map_outlined 19, label 'Haritada Gör', onPressed → _openMap)
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24, children _content())
  _content():
    places = _places.value?.where((place) => place.group == group).toList()
    places == null ise:
      _places.error case final message? ise:
        ErrorRetryView(message message, onRetry → _places.retry)
      değilse:
        LoadingView(message 'Yerler yükleniyor…')
    places.isEmpty ise:
      EmptyStateView(icon group.icon, title _sights ? 'Henüz yer eklenmedi' : 'Henüz tesis eklenmedi', message _sights ? 'Şehrin görülecek yerleri burada tanıtılacak.' : 'Belediyenin tesisleri burada listelenecek.')
    types =
      her final type in PlaceType.values için:
        places.any((place) => place.type == type) ise:
          type
    selected = types.contains(_type) ? _type : yok
    _places.error case final message? ise:
      ErrorBanner(message message, onRetry → _places.retry)
    types.length > 1 ise:
      Wrap(aralık 8, satır aralığı 8):
        her final type in [null, ...types] için:
          AppChoiceChip(label type?.label ?? 'Tümü', selected selected == type, onSelected → setState(() => _type = type))
      · 14
    her final place in places için:
      selected == null || place.type == selected ise:
        _sights ise:
          _SightCard(place)
        değilse:
          _FacilityCard(place)
    places.any((place) => place.sample) ise:
      · 4
      SampleNote('Örnek kayıtlar gösterilmektedir.')
_PlaceCard(place, child):
  Padding(dolgu alt 12) > Material(renk card, clipBehavior antiAlias, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(onTap → openPlace(context, place)) > child
_SightCard(place):
  _PlaceCard(place place) > Column(çapraz stretch):
    SizedBox(boy 180) > PlaceImage(place, iconSize 48)
    Padding(dolgu 14,12,14,14) > Column(çapraz start):
      ContentTag(place.type.label)
      · 7
      _PlaceName(place, size: 17)
      PlaceDistrict(place)
      place.summary.isNotEmpty ise:
        · 6
        Text(place.summary, 13 muted satır 1.35)
_FacilityCard(place):
  _PlaceCard(place place) > Padding(dolgu 14) > Row:
    TintedIcon(place.type.icon, size: 48)
    · 14
    Expanded > Column(çapraz start):
      _PlaceName(place, size: 15)
      PlaceDistrict(place)
      her final detail in place.details için:
        detail.label == 'Saat' ise:
          Padding(dolgu üst 4) > Row:
            Icon(schedule_rounded, 15, renk primary)
            · 3
            Expanded > Text(detail.value, 12.5/w700 primaryDark)
    Icon(chevron_right_rounded, renk muted)
_PlaceName(place, size):
  Text(place.name, size/w800 ink satır 1.25)
```

## P-7.5 · `lib/screens/citizen/place_detail_screen.dart`

```text
PlaceDetailScreen(place):
  Scaffold(zemin background, appBar screenAppBar(place.type.label)):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListView(dolgu 20,4,20,24):
      ClipRRect(yarıçap 18) > SizedBox(boy place.image == null ? 120 : 200) > PlaceImage(place, iconSize 54)
      · 16
      Text(place.name, 22/w800 ink satır 1.2)
      PlaceDistrict(place)
      place.summary.isNotEmpty ise:
        · 10
        Text(place.summary, 14.5 muted satır 1.4)
      place.details.isNotEmpty ise:
        · 16
        ContentDetailList(place.details, onCard false)
      ContentParagraphs(place.body)
      · 18
      MapPreview(point place.location, boy 160)
      · 12
      FilledButton.icon(stil en az boy 48, zemin primaryDark, icon directions_outlined 20, label 'Yol Tarifi Al', onPressed → openDirections(context, place.location))
      place.sample ise:
        · 14
        SampleNote('Örnek kayıttır; gitmeden önce çalışma saatlerini kontrol edin.')
      değilse:
        place.image != null ise:
          · 14
          SampleNote('Görsel temsilîdir.')
```

## P-7.5 · `lib/screens/citizen/place_widgets.dart`

```text
PlaceImage(place, iconSize = 30):
  ContentImage(place.image):
    fallback: ColoredBox(renk softTint) > Icon(place.type.icon, iconSize, renk primaryDark)
PlaceDistrict(place):
  place.district.isEmpty ise:
    SizedBox.shrink
  değilse:
    Padding(dolgu üst 4) > Row:
      Icon(location_on_outlined, 15, renk muted)
      · 3
      Expanded > Text(place.district, 12.5 muted)
```

## P-7.6 · `lib/screens/citizen/nearby_place_list.dart`

```text
NearbyPlaceList(places, query = ''):
  query = searchKey(query)
  cards =
    her final (index, item) in placesByDistance(places, _userPoint).indexed için:
      searchKey('${item.place.name} ${item.place.address}').contains(query) ise:
        _PlaceCard(place item.place, meters item.meters, nearest index == 0 && item.meters != null)
  Column(çapraz stretch):
    _hasLocations ise:
      _buildLocation()
    …cards
    cards.isEmpty ise:
      Padding(dolgu dikey 24) > Text('Aramanıza uyan sonuç bulunamadı.', textAlign center, 13.5 muted)
  _buildLocation():
    _locating ise:
      _LocationLine(text 'Konumunuz bulunuyor…'):
        leading: SizedBox.square(dimension 18) > CircularProgressIndicator(strokeWidth 2.4, renk primary)
    _userPoint != null ise:
      _LocationLine(text _failure == null ? 'Size en yakından uzağa sıralandı. Uzaklıklar kuş uçuşudur.' : 'Konumunuz yenilenemedi. Son bulunan konuma göre sıralı.'):
        leading: Icon(near_me_rounded, 18, renk primaryDark)
        trailing: IconButton(ipucu 'Konumumu yenile', icon refresh_rounded primaryDark, onPressed → _locate(ask: true))
    needsSettings = _failure?.needsSettings ?? false
    Container(dolgu 14, renk softTint, yarıçap 14) > Column(çapraz stretch):
      Text(_failure == null ? 'Size en yakın olanı üstte görmek için konumunuzu kullanın. Konumunuz kaydedilmez.' : needsSettings ? 'Konum izni kapalı. Ayarlardan izin verirseniz liste size yakınlığa göre sıralanır.' : 'Konumunuz alınamadı. Telefonunuzun konumunu açıp izin verdikten sonra tekrar deneyin.', 13 ink satır 1.4)
      · 10
      FilledButton.icon(stil en az boy 44, zemin primaryDark, icon needsSettings ? settings_outlined : near_me_rounded 19, label needsSettings ? 'Ayarları Aç' : _failure == null ? 'Konumumu Kullan' : 'Tekrar Dene', onPressed → needsSettings ? LocationService.instance.openSettings : () => _locate(ask: true))
_LocationLine(leading, text, trailing):
  ConstrainedBox(constraints minHeight 48) > Row:
    leading
    · 10
    Expanded > Text(text, 12.5 muted satır 1.35)
    ?trailing
_PlaceCard(place, meters, nearest):
  Container(dış boşluk üst 10, dolgu 14,10,6,10, renk background, yarıçap 14, kenar nearest ? 1.4px primary : yok) > Row:
    Expanded > Column(çapraz start):
      nearest ise:
        ContentTag('Size en yakın')
        · 5
      Text(place.name, 14.5/w700 ink)
      · 3
      Text(place.address.replaceAll('No: ', 'No:\u00A0'), 12 muted satır 1.35)
      meters case final meters? ise:
        · 4
        Text('${distanceLabel(meters)} uzağınızda', 13.5/w800 primaryDark)
    place.phone case final phone? ise:
      _RoundAction(icon call_rounded, label 'Ara', onPressed → callPhone(context, phone, name: place.name))
    place.location case final location? ise:
      _RoundAction(icon directions_rounded, label 'Yol Tarifi', onPressed → openDirections(context, location))
_RoundAction(icon, label, onPressed):
  TextButton(stil ön renk primaryDark, en az 48×48, dolgu yatay 2 dikey 6, biçim yarıçap 12, onPressed → onPressed) > Column(mainAxisSize min):
    CircleAvatar(radius 17, zemin primaryDark) > Icon(icon, 20, renk white)
    · 4
    ConstrainedBox(constraints maxWidth 58) > Text(label, textAlign center, 11.5/w700)
```

## P-7.6 · `lib/screens/citizen/city_info_screen.dart`

```text
CityInfoScreen(channel, title):
  Scaffold(zemin background, appBar screenAppBar(title)):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      NowBuilder:
        ListView(dolgu 20,4,20,24, children _content(now))
  _content(now):
    channel = channel
    stories = _status.storiesOf(channel, now)
    stories == null ise:
      _status.errorOf(channel) case final message? ise:
        ErrorRetryView(message message, onRetry → _status.retry(channel))
      değilse:
        LoadingView
    stories.isEmpty ise:
      EmptyStateView(icon channel.icon, title 'Şu an yeni durum yok', message _status.emptyText(channel, now))
    ChannelBanner(channel)
    her final story in stories için:
      · 12
      AppPanel > Column(çapraz start):
        ContentHeading(story.headline, description story.description)
        story.places.isNotEmpty ise:
          · 10
          NearbyPlaceList(story.places)
        story.details.isNotEmpty ise:
          · 14
          ContentDetailList(story.details)
    stories.any((story) => story.sample) ise:
      · 14
      SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.')
```
