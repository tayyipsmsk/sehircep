# Tasarım Sistemi – Yerleşim ve Ölçüler

Küme: [02-design-system.md](../setup/02-design-system.md)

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

## P-2.2 · `lib/widgets/smart_city_logo.dart`

```text
SmartCityLogo(size):
  ink = 0xFF0F3D5C
  bounds = Rect.fromLTRB(108, 66, 404, 462)
  SizedBox(en size × bounds.width / bounds.height, boy size) > CustomPaint:
    painter: SmartCityLogoPainter
```

## P-2.3 · `lib/widgets/app_surfaces.dart`

```text
screenAppBar(title, actions):
  AppBar(zemin background, surfaceTintColor transparent, centerTitle false, düğmeler actions):
    başlık: Text(title, w800 ink)
AppPanel(child, padding (varsayılan 16), margin (varsayılan 0)):
  Container(en sonsuz, dış boşluk margin, dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
TintedIcon(icon, size (varsayılan 44)):
  Container(en size, boy size, renk softTint, yarıçap size × .3) > Icon(icon, renk primaryDark, size × .52)
InfoRow(icon, label, value, labelWidth (varsayılan 104)):
  Padding(dolgu dikey 6) > Row(çapraz start):
    Icon(icon, 19, renk primaryDark)
    · 10
    SizedBox(en labelWidth × yazı ölçeği) > Text(label, 13 muted)
    · 8
    Expanded > Text(value, 13.5/w700 ink)
SampleNote(text):
  Row:
    Icon(info_outline_rounded, 15, renk muted)
    · 5
    Expanded > Text(text, 12 muted)
AppChoiceChip(label, selected, onSelected, icon, iconColor):
  ChoiceChip(yazı label, seçili selected, showCheckmark false, selectedColor primaryDark, zemin card, kenar 1px (selected ise primaryDark, değilse cardBorder), labelStyle 13/w600 (selected ise white, değilse ink), biçim StadiumBorder, seçilince → onSelected):
    avatar: icon yoksa:
      yok
    değilse:
      Icon(icon, 18, renk (selected ise white, değilse (iconColor, yoksa primaryDark)))
ServiceCard(icon, title, subtitle, onTap, badge, status, footer):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, dokununca → onTap) > Padding(dolgu 16) > Column(çapraz stretch):
    Row:
      TintedIcon(icon, boyut 48)
      · 14
      Expanded > Column(çapraz start):
        Text(title, 15.5/w800 ink)
        · 3
        Text(subtitle, 12.5 muted satır 1.3)
        status varsa:
          · 8
          status
        badge varsa:
          · 8
          Row:
            Icon(lock_outline_rounded, 14, renk primaryDark)
            · 4
            Flexible > Text(badge, 12/w700 primaryDark)
      · 4
      Icon(chevron_right_rounded, renk muted)
    footer varsa:
      · 14
      footer
```

## P-2.4 · `lib/widgets/empty_state_view.dart`

```text
EmptyStateView(icon, title, message, action):
  Padding(dolgu yatay 32 dikey 40) > Column(ana boyut min):
    Container(dolgu 16, renk softTint, biçim circle) > Icon(icon, 32, renk primaryDark)
    · 14
    Text(title, yazı hizası center, 16/w800 ink)
    · 6
    Text(message, yazı hizası center, muted satır 1.4)
    action varsa:
      · 12
      action
```

## P-2.4 · `lib/widgets/state_views.dart`

```text
LoadingView(message (varsayılan 'Yükleniyor…')):
  Padding(dolgu yatay 32 dikey 48) > Column(ana boyut min):
    SizedBox.square(dimension 28) > CircularProgressIndicator(çizgi kalınlığı 3, renk primary)
    · 14
    Text(message, yazı hizası center, 14 muted)
ErrorRetryView(message, onRetry, title (varsayılan 'Bilgiler yüklenemedi')):
  EmptyStateView(simge cloud_off_rounded, başlık title, ileti message):
    action: FilledButton.tonalIcon(simge refresh_rounded 19, yazı 'Tekrar dene', basınca → onRetry)
ErrorBanner(message, onRetry):
  Container(dış boşluk 16,6,16,6, dolgu 12,4,4,4, renk 0xFFFBEAE9, yarıçap 14) > Row:
    Icon(cloud_off_rounded, 19, renk 0xFFB3261E)
    · 8
    Expanded > Text(message, 12.5 ink satır 1.3)
    TextButton(basınca → onRetry) > Text('Tekrar dene')
```

## P-2.5 · `lib/widgets/now_builder.dart`

```text
NowBuilder(every (varsayılan 15 seconds), builder):
  builder(NowBuilder.now)
```

## P-2.6 · `lib/widgets/city_map.dart`

```text
CityMap(center, zoom (varsayılan 14.5), fit, controller, interactive (varsayılan true), layers (varsayılan boş), onTap, onMoved, onReady):
  tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
  userAgent = 'SehirCep/1.0 (com.sehircep.app)'
  tilesEnabled = true
  FlutterMap(mapController controller, options MapOptions(initialCenter center, initialZoom zoom, initialCameraFit fit, minZoom 4, maxZoom 19, zemin 0xFFE9EFEC, interactionOptions InteractionOptions(flags (interactive ise InteractiveFlag.all & ~InteractiveFlag.rotate, değilse InteractiveFlag.none)))):
    tilesEnabled ise:
      TileLayer(urlTemplate tileUrl):
        tileProvider: NetworkTileProvider(headers (kIsWeb değilse 'User-Agent': userAgent))
    …layers
    Attribution
Attribution:
  Align(hiza topLeft) > Padding(dolgu 8) > Material(renk 0xDDFFFFFF, yarıçap 10) > InkWell(yarıçap 10, dokununca → DirectionsService.openPage(Uri.parse('https://www.openstreetmap.org/copyright'))) > Padding(dolgu yatay 7 dikey 3) > Text('© OpenStreetMap katkıda bulunanlar', 10 ink)
pinMarker(point, color):
  Marker(point, en 40, boy 40, hiza topCenter) > MapPin(renk color)
userMarker(point):
  Marker(point, en 22, boy 22) > Semantics(okunan ad 'Konumunuz') > Container(renk 0xFF2F6FB0, biçim circle, kenar 3px white, gölge [BoxShadow(renk black26, blurRadius 6)])
MapPin(color, size (varsayılan 38)):
  FittedBox(sığdırma none, hiza bottomCenter) > Stack(hiza center):
    Icon(location_on, size + 5, renk white)
    Positioned(üst size × .27) > CircleAvatar(yarıçap size × .16, zemin white)
    Icon(location_on, size, renk color)
MapPreview(point, height (varsayılan 150)):
  ClipRRect(yarıçap 14) > SizedBox(boy height) > CityMap(center point, zoom 16, interactive false):
    layers: 
      MarkerLayer(markers [pinMarker(point)])
MapRoundButton(icon, tooltip, onPressed, busy (varsayılan false)):
  Material(renk card, yükselti 3, shadowColor black38, biçim CircleBorder) > IconButton(ipucu tooltip, basınca → busy ise yok, değilse onPressed):
    simge: busy ise:
      SizedBox.square(dimension 20) > CircularProgressIndicator(çizgi kalınlığı 2.4)
    değilse:
      Icon(icon, renk primaryDark)
```

## P-2.7 · `lib/widgets/empty_image_box.dart`

```text
EmptyImageBox(color (varsayılan softTint), iconColor (varsayılan muted), alignment (varsayılan center)):
  ExcludeSemantics > ColoredBox(renk color) > Align(hiza alignment) > Icon(image_outlined, 36, renk iconColor)
```
