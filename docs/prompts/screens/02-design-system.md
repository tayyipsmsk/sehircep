# Tasarım Sistemi – Yerleşim ve Ölçüler

Küme: [02-design-system.md](../setup/02-design-system.md)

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

## P-2.2 · `lib/widgets/smart_city_logo.dart`

```text
SmartCityLogo(size):
  ink = 0xFF0F3D5C
  _bounds = Rect.fromLTRB(108, 66, 404, 462)
  SizedBox(en size * _bounds.width / _bounds.height, boy size) > CustomPaint:
    painter: _SmartCityLogoPainter
```

## P-2.3 · `lib/widgets/app_surfaces.dart`

```text
screenAppBar(title, actions):
  AppBar(zemin background, surfaceTintColor transparent, centerTitle false, actions actions):
    title: Text(title, w800 ink)
AppPanel(child, padding = 16, margin = EdgeInsets.zero):
  Container(en double.infinity, dış boşluk margin, dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
TintedIcon(icon, size = 44):
  Container(en size, boy size, renk softTint, yarıçap size * .3) > Icon(icon, renk primaryDark, size * .52)
InfoRow(icon, label, value, labelWidth = 104):
  Padding(dolgu dikey 6) > Row(çapraz start):
    Icon(icon, 19, renk primaryDark)
    · 10
    SizedBox(en MediaQuery.textScalerOf(context).scale(labelWidth)) > Text(label, 13 muted)
    · 8
    Expanded > Text(value, 13.5/w700 ink)
SampleNote(text):
  Row:
    Icon(info_outline_rounded, 15, renk muted)
    · 5
    Expanded > Text(text, 12 muted)
AppChoiceChip(label, selected, onSelected, icon, iconColor):
  ChoiceChip(label label, selected selected, showCheckmark false, selectedColor primaryDark, zemin card, kenar 1px selected ? primaryDark : cardBorder, labelStyle 13/w600 selected ? white : ink, biçim StadiumBorder, onSelected → onSelected()):
    avatar: icon == null ise:
      yok
    değilse:
      Icon(icon, 18, renk selected ? white : iconColor ?? primaryDark)
ServiceCard(icon, title, subtitle, onTap, badge, status, footer):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, onTap → onTap) > Padding(dolgu 16) > Column(çapraz stretch):
    Row:
      TintedIcon(icon, size: 48)
      · 14
      Expanded > Column(çapraz start):
        Text(title, 15.5/w800 ink)
        · 3
        Text(subtitle, 12.5 muted satır 1.3)
        status != null ise:
          · 8
          status!
        badge != null ise:
          · 8
          Row:
            Icon(lock_outline_rounded, 14, renk primaryDark)
            · 4
            Flexible > Text(badge!, 12/w700 primaryDark)
      · 4
      Icon(chevron_right_rounded, renk muted)
    footer != null ise:
      · 14
      footer!
```

## P-2.4 · `lib/widgets/empty_state_view.dart`

```text
EmptyStateView(icon, title, message, action):
  Padding(dolgu yatay 32 dikey 40) > Column(mainAxisSize min):
    Container(dolgu 16, renk softTint, biçim circle) > Icon(icon, 32, renk primaryDark)
    · 14
    Text(title, textAlign center, 16/w800 ink)
    · 6
    Text(message, textAlign center, muted satır 1.4)
    action != null ise:
      · 12
      action!
```

## P-2.4 · `lib/widgets/state_views.dart`

```text
LoadingView(message = 'Yükleniyor…'):
  Padding(dolgu yatay 32 dikey 48) > Column(mainAxisSize min):
    SizedBox.square(dimension 28) > CircularProgressIndicator(strokeWidth 3, renk primary)
    · 14
    Text(message, textAlign center, 14 muted)
ErrorRetryView(message, onRetry, title = 'Bilgiler yüklenemedi'):
  EmptyStateView(icon cloud_off_rounded, title title, message message):
    action: FilledButton.tonalIcon(icon refresh_rounded 19, label 'Tekrar dene', onPressed → onRetry)
ErrorBanner(message, onRetry):
  Container(dış boşluk 16,6,16,6, dolgu 12,4,4,4, renk 0xFFFBEAE9, yarıçap 14) > Row:
    Icon(cloud_off_rounded, 19, renk 0xFFB3261E)
    · 8
    Expanded > Text(message, 12.5 ink satır 1.3)
    TextButton(onPressed → onRetry) > Text('Tekrar dene')
```

## P-2.5 · `lib/widgets/now_builder.dart`

```text
NowBuilder(every = 15 seconds, builder):
  builder(context, NowBuilder.now())
```

## P-2.6 · `lib/widgets/city_map.dart`

```text
CityMap(center, zoom = 14.5, fit, controller, interactive = true, layers = [], onTap, onMoved, onReady):
  _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
  _userAgent = 'SehirCep/1.0 (com.sehircep.app)'
  tilesEnabled = true
  FlutterMap(mapController controller, options MapOptions(initialCenter: center, initialZoom: zoom, initialCameraFit: fit, minZoom: 4, maxZoom: 19, backgroundColor: 0xFFE9EFEC, interactionOptions: InteractionOptions(flags: interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none))):
    tilesEnabled ise:
      TileLayer(urlTemplate _tileUrl):
        tileProvider: NetworkTileProvider(headers {if (!kIsWeb) 'User-Agent' : _userAgent})
    …layers
    _Attribution
_Attribution:
  Align(hiza topLeft) > Padding(dolgu 8) > Material(renk 0xDDFFFFFF, yarıçap 10) > InkWell(yarıçap 10, onTap → DirectionsService.instance.openPage(Uri.parse('https://www.openstreetmap.org/copyright'))) > Padding(dolgu yatay 7 dikey 3) > Text('© OpenStreetMap katkıda bulunanlar', 10 ink)
pinMarker(point, color):
  Marker(point point, en 40, boy 40, hiza topCenter) > MapPin(renk color)
userMarker(point):
  Marker(point point, en 22, boy 22) > Semantics(label 'Konumunuz') > Container(renk 0xFF2F6FB0, biçim circle, kenar 3px white, boxShadow [BoxShadow(color: black26, blurRadius: 6)])
MapPin(color, size = 38):
  FittedBox(fit none, hiza bottomCenter) > Stack(hiza center):
    Icon(location_on, size + 5, renk white)
    Positioned(top size * .27) > CircleAvatar(radius size * .16, zemin white)
    Icon(location_on, size, renk color)
MapPreview(point, height = 150):
  ClipRRect(yarıçap 14) > SizedBox(boy height) > CityMap(center point, zoom 16, interactive false):
    layers: 
      MarkerLayer(markers [pinMarker(point)])
MapRoundButton(icon, tooltip, onPressed, busy = false):
  Material(renk card, yükselti 3, shadowColor black38, biçim CircleBorder) > IconButton(ipucu tooltip, onPressed → busy ? null : onPressed):
    icon: busy ise:
      SizedBox.square(dimension 20) > CircularProgressIndicator(strokeWidth 2.4)
    değilse:
      Icon(icon, renk primaryDark)
```

## P-2.7 · `lib/widgets/empty_image_box.dart`

```text
EmptyImageBox(color = softTint, iconColor = muted, alignment = center):
  ExcludeSemantics > ColoredBox(renk color) > Align(hiza alignment) > Icon(image_outlined, 36, renk iconColor)
```
