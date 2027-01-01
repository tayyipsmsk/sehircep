# Ulaşım & Akıllı Durak – Yerleşim ve Ölçüler

Küme: [15-transportation.md](../modules/15-transportation.md)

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

## P-15.2 · `lib/screens/transport/transport_screen.dart`

```text
TransportScreen(onMap, onReport, onRequests, onProfile):
  Scaffold(zemin background, appBar transportAppBar('Ulaşım & Akıllı Durak')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      userId = SessionStore.user.id
      ListView(dolgu 20,4,20,24):
        Hero
        · 22
        Text('Hizmetler', 18/w800 ink)
        · 12
        ServiceCard(simge route_rounded, başlık 'Hatlar', alt yazı 'Güzergâhları, durakları ve sefer saatlerini inceleyin.', dokununca → push(TransportLinesScreen))
        ServiceCard(simge directions_bus_outlined, başlık 'Duraklar', alt yazı 'Durağınızı seçin, gelen otobüsleri ve varış sürelerini görün.', dokununca → push(TransportStopsScreen))
        CardService(ownerId userId)
    alt çubuk: SafeArea(üst false) > Container(renk white, dolgu 4,4,4,6) > Row:
      NavItem(simge home_outlined, yazı 'Ana sayfa', dokununca → kapanır)
      NavItem(simge map_outlined, yazı 'Harita', dokununca → navigate(onMap))
      Expanded > Column(ana boyut min):
        Material(renk primaryDark, biçim CircleBorder) > InkWell(dokununca → navigate(onReport)) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      NavItem(simge format_list_bulleted_rounded, yazı 'İşlemlerim', dokununca → navigate(onRequests))
      NavItem(simge person_outline_rounded, yazı 'Profil', dokununca → navigate(onProfile))
Hero:
  ClipRRect(yarıçap 18) > SizedBox(boy 140) > Stack(sığdırma expand):
    Image.asset('assets/images/transport_hero.png', sığdırma cover):
      errorBuilder: EmptyImageBox:
        hiza: Alignment(.6, 0)
    Align(hiza topLeft) > Padding(dolgu 16,18,0,0) > FractionallySizedBox(widthFactor .55) > Text('Şehir içi ulaşım için ihtiyacınız olan her şey', 19/w800 ink satır 1.15)
CardService(ownerId):
  ListenableBuilder:
    ServiceCard(simge credit_card_rounded, başlık 'Ulaşım Kartım', alt yazı 'Kartınızı ekleyin, bakiye yükleyin ve son işlemlerinizi görün.', badge (ownerId yoksa 'Giriş gerekir', değilse yok), dokununca → requireSignIn(reason transitCard, action TransitCardScreen(ownerId) açılır)):
      footer: card yoksa:
        yok
      değilse:
        CardSummary(card)
CardSummary(card):
  Container(dolgu yatay 14 dikey 10, renk softTint, yarıçap 14) > Row:
    Icon(directions_bus_filled_rounded, renk primaryDark, 20)
    · 8
    Expanded > Text('Kart {card.maskedNumber}', en çok satır 1, taşma ellipsis, 13 muted)
    · 8
    Column(çapraz end):
      Text('Bakiye', 11 muted)
      Text(liraText(card.balance), 16/w800 ink)
NavItem(icon, label, onTap):
  Expanded > InkWell(dokununca → onTap) > Padding(dolgu dikey 5) > Column(ana boyut min):
    Icon(icon, 25, renk muted)
    · 3
    FittedBox(sığdırma scaleDown) > Text(label, 10)
```

## P-15.2 · `lib/screens/transport/transport_widgets.dart`

```text
transportAppBar(title):
  AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
    başlık: Text(title, w800 ink)
transportButtonStyle = zemin primaryDark, dolgu dikey 15, yazı 15/w800, biçim yarıçap 14
TransitNetworkView(builder):
  FutureBuilder(future network):
    snapshot.connectionState ≠ ConnectionState.done ise:
      Center > LoadingView
    snapshot.error varsa:
      Center > SingleChildScrollView > ErrorRetryView(ileti (error AppFailure türünde ise error.message, değilse 'Lütfen tekrar deneyin.'), onRetry → retry)
    network = snapshot.requireData
    network.stops boş ya da network.lines boşsa:
      Center > EmptyStateView(simge directions_bus_outlined, başlık 'Henüz hat bilgisi yok', ileti 'Hatlar ve duraklar eklendiğinde burada görünür.')
    builder(network)
WaitTime(times, now):
  Column(çapraz end):
    Text(waitLabel(ilk times, now), 18/w900 primaryDark)
    Text(waitDetail(times, now), 11.5 muted)
transportSearchDecoration(hint):
  InputDecoration(örnek yazı hint, isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
    ön simge: Icon(search_rounded)
TransportLineBadge(number, size (varsayılan 48)):
  Container(en size, boy size, hiza center, renk primaryDark, yarıçap size × .28) > FittedBox(sığdırma scaleDown) > Padding(dolgu yatay 4) > Text(number, size × .36/w900 white)
TransportSegmented(first, second, secondSelected, onChanged):
  Container(dolgu 4, renk card, yarıçap 16, kenar 1px cardBorder) > Row:
    segment(first, secondSelected değil, onChanged(false))
    segment(second, secondSelected, onChanged(true))
  segment(text, selected, onTap):
    Expanded > Semantics(seçili selected, button true) > Material(renk (selected ise primaryDark, değilse transparent), yarıçap 12) > InkWell(yarıçap 12, dokununca → onTap) > Padding(dolgu yatay 4 dikey 10) > Text(text, yazı hizası center, en çok satır 1, taşma ellipsis, 13.5/w700 (selected ise white, değilse ink))
TransportInfoChip(icon, text):
  Container(dolgu yatay 9 dikey 4, renk softTint, yarıçap 20) > Row(ana boyut min):
    Icon(icon, 14, renk primaryDark)
    · 4
    Flexible > Text(text, 12/w700 primaryDark)
```

## P-15.3 · `lib/screens/transport/transport_lines_screen.dart`

```text
TransportLinesScreen:
  Scaffold(zemin background, appBar transportAppBar('Hatlar')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > TransitNetworkView:
      lineList(network.linesMatching(query))
  lineList(matching):
    ListView(dolgu 20,4,20,24):
      TextField(süs transportSearchDecoration('Hat numarası, güzergâh veya durak'), değişince (value) → query: value)
      · 10
      SampleNote('Örnek hatlar ve sefer saatleri gösterilmektedir.')
      · 12
      matching boşsa:
        EmptyStateView(simge search_off_rounded, başlık 'Hat bulunamadı', ileti 'Hat numarasını ya da durak adını kontrol edip yeniden deneyin.')
      değilse:
        matching içindeki her line için:
          LineCard(line, dokununca → TransportLineDetailScreen(line) açılır)
LineCard(line, onTap):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, dokununca → onTap) > Padding(dolgu 14) > Row:
    TransportLineBadge(line.number)
    · 14
    Expanded > Column(çapraz start):
      Text(line.name, 15.5/w800 ink)
      · 3
      Text('{ilk line.route.stop.name} → {son line.route.stop.name}', en çok satır 1, taşma ellipsis, 12.5 muted)
      · 8
      Wrap(aralık 6, satır aralığı 6):
        TransportInfoChip(simge place_outlined, yazı '{line.route sayısı} durak')
        TransportInfoChip(simge schedule_rounded, yazı 'Her {line.headwayMinutes} dk')
    · 4
    Icon(chevron_right_rounded, renk muted)
```

## P-15.3 · `lib/screens/transport/transport_line_detail.dart`

```text
TransportLineDetailScreen(line, initialReturnTrip (varsayılan false)):
  stops = line.stopsFor(returnTrip)
  Scaffold(zemin background, appBar transportAppBar('Hat Detayı')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > MapScrollPage:
      above: 
        AppPanel > Column(çapraz start):
          Row:
            TransportLineBadge(line.number, boyut 54)
            · 14
            Expanded > Column(çapraz start):
              Text(line.name, 17/w800 ink)
              · 3
              Text('{ilk stops.name} → {son stops.name}', 13 muted)
          · 12
          Wrap(aralık 6, satır aralığı 6):
            TransportInfoChip(simge place_outlined, yazı '{stops sayısı} durak')
            TransportInfoChip(simge schedule_rounded, yazı 'Her {line.headwayMinutes} dk')
            TransportInfoChip(simge wb_twilight_rounded, yazı '{clockLabel(line.firstDeparture)} – {clockLabel(line.lastDeparture)}')
        · 12
        TransportSegmented(first 'Gidiş', second 'Dönüş', secondSelected returnTrip, değişince (value) → returnTrip: value)
        · 12
      map: RouteMap(stops, sığdırma wholeLine, busesAt buses)
      below: 
        · 10
        BusStatus(busesAt buses, countLabel 'otobüs yolda', emptyLabel 'Şu anda yolda otobüs yok')
        · 10
        NextDeparture(line, returnTrip)
        · 12
        AppPanel(dolgu 14,14,14,10) > Column(çapraz stretch):
          TransportSegmented(first 'Duraklar', second 'Sefer Saatleri', secondSelected showTimes, değişince (value) → showTimes: value)
          · 12
          showTimes ise:
            Timetable(line, from ilk stops.name)
          değilse:
            StopTimeline(line, returnTrip)
NextDeparture(line, returnTrip):
  NowBuilder:
    from = ilk line.stopsFor(returnTrip)
    times = line.nextArrivals(from, returnTrip, now)
    Container(dolgu 14, renk softTint, yarıçap 14) > Row:
      Icon(departure_board_rounded, renk primaryDark, 24)
      · 12
      Expanded > Column(çapraz start):
        Text('Sıradaki kalkış', 13.5/w800 ink)
        · 2
        Text('{from.name} durağından', 12.5 muted)
      · 8
      WaitTime(times, now)
StopTimeline(line, returnTrip):
  NowBuilder(every NowBuilder.live):
    buses = line.busesAt(now, returnTrip)
    stops = line.stopsFor(returnTrip)
    Column:
      stops içindeki her stop için (sırası i):
        StopRow(name stop.name, time ilk line.nextArrivals(stop, returnTrip, now, count 1, includeLastStop true), now, first i = 0, last i = stops sayısı - 1)
        buses (tersten) içindeki her bus için:
          bus.nextIndex = i + 1 ise:
            BusRow(bus, now)
      · 6
      SampleNote('Süreler, durağa gelecek ilk otobüse göredir. Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır.')
BusRow(bus, now):
  TimelineRow:
    dot: BusIcon(boyut 26)
    Container(dış boşluk dikey 4, dolgu yatay 10 dikey 9, renk busColor %9, yarıçap 10) > Text(approachLabel(bus, now), 13/w700 ink)
TimelineRow(dot, child, first (varsayılan false), last (varsayılan false)):
  IntrinsicHeight > Row(çapraz stretch):
    SizedBox(en 26) > Stack(hiza center):
      Column:
        [first, last] içindeki her hidden için:
          Expanded > Container(en 3, renk (hidden ise transparent, değilse primaryDark %30))
      dot
    · 12
    Expanded > child
StopRow(name, time, now, first, last):
  end = first ya da last
  wait = waitLabel(time, now)
  clock = clockTime(time)
  TimelineRow(first, last):
    dot: Container(en (end ise 16, değilse 12), boy (end ise 16, değilse 12), renk (end ise primaryDark, değilse card), biçim circle, kenar 3px primaryDark)
    ConstrainedBox(sınır minHeight 54) > Row:
      Expanded > Column(ana center, çapraz start):
        Text(name, 14.5/(end ise w800, değilse w600) ink)
        end ise:
          Text((first ise 'Kalkış durağı', değilse 'Son durak'), 12 muted)
      · 8
      Column(ana center, çapraz end):
        Text(wait, 14/w800 primaryDark)
        wait ≠ clock ise:
          Text(clock, 11.5 muted)
Timetable(line, from):
  hours = line.departuresByHour
  Column(çapraz stretch):
    Row:
      TimeSummary(yazı 'İlk sefer', değer clockLabel(line.firstDeparture))
      TimeSummary(yazı 'Son sefer', değer clockLabel(line.lastDeparture))
      TimeSummary(yazı 'Sıklık', değer '{line.headwayMinutes} dk')
    · 12
    Text('Kalkış: {from} · Her gün', 12.5 muted)
    · 6
    hours içindeki her entry için:
      Container(dolgu dikey 7, kenar Border(üst 1px cardBorder)) > Row:
        SizedBox(en 44) > Text(entry.key.padLeft(2, '0'), 15/w800 ink)
        Expanded > Wrap(aralık 14):
          entry.value içindeki her minute için:
            Text(minute.padLeft(2, '0'), 14 ink)
    · 6
    SampleNote('Örnek sefer saatleri gösterilmektedir.')
TimeSummary(label, value):
  Expanded > Container(dış boşluk yatay 3, dolgu dikey 10, renk background, yarıçap 12) > Column:
    Text(label, 11.5 muted)
    · 3
    Text(value, 16/w800 ink)
RouteMap(stops, fit, controller, busesAt):
  Semantics(okunan ad 'Güzergâh haritası: {ilk stops.name} ile {son stops.name} arası, {stops sayısı} durak') > SizedBox(boy 280) > Stack:
    CityMap(center ilk stops.location, sığdırma fit):
      layers: 
        routeLayer(stops)
        MarkerLayer:
          markers: 
            stops içindeki her stop için (sırası i):
              routeDot(stop, bitiş i = 0 ya da i = stops sayısı - 1)
            stopLabel(ilk stops)
            stopLabel(son stops)
        BusLayer(busesAt)
    Positioned(sağ 10, alt 10) > MapRoundButton(simge zoom_out_map_rounded, ipucu 'Hattın tamamını göster', basınca → controller.fitCamera(fit))
```

## P-15.3 · `lib/screens/transport/transport_map.dart`

```text
mapPadding(right):
  EdgeInsets.fromLTRB(34, 52, right, 26)
MapScrollPage(above, map, below):
  Align(hiza topCenter) > SingleChildScrollView(dolgu 20,4,20,24):
    physics: touchingMap ise:
      NeverScrollableScrollPhysics
    değilse:
      yok
    Column(çapraz stretch):
      …above
      Listener(onPointerDown → touch(true), onPointerUp → touch(false), onPointerCancel → touch(false)) > ClipRRect(yarıçap 18) > map
      …below
routeDot(stop, end):
  Marker(point stop.location, en (end ise 18, değilse 13), boy (end ise 18, değilse 13)) > Container(renk (end ise primaryDark, değilse white), biçim circle, kenar 3px (end ise white, değilse primaryDark))
stopLabel(stop):
  Marker(point stop.location, en 150, boy 44, hiza topCenter) > IgnorePointer > Align(hiza topCenter) > Container(dolgu yatay 7 dikey 3, renk white, yarıçap 8, gölge [BoxShadow(renk 0x30000000, blurRadius 4)]) > Text(stop.name, en çok satır 1, taşma ellipsis, textScaler TextScaler.noScaling, 11.5/w800 ink)
busColor = 0xFFB85C00
busMarker(bus):
  Marker(anahtar 'bus-{bus.id}', point bus.location, en 62, boy 26) > Semantics(okunan ad '{bus.line.number} numaralı otobüs, sıradaki durak {bus.nextStop.name}') > Container(renk busColor, yarıçap 13, kenar 2px white, gölge [BoxShadow(renk 0x55000000, blurRadius 5)]) > FittedBox(sığdırma scaleDown) > Row(ana boyut min):
    Icon(directions_bus_rounded, renk white, 14.5)
    · 3
    Text(bus.line.number, textScaler TextScaler.noScaling, 12/w900 white)
stopPin(stop, selected, isDestination, onTap):
  size = selected ise 36.0, değilse 28.0
  Marker(anahtar 'stop-{stop.id}', point stop.location, en size, boy size) > Tooltip(ileti stop.name) > Semantics(button true, okunan ad '{stop.name} durağını seç') > GestureDetector(dokununca → onTap) > Container(renk (selected ise primaryDark, değilse white), biçim circle, kenar 2px (selected ise white, değilse primaryDark), gölge [BoxShadow(renk 0x40000000, blurRadius 4)]) > Icon((isDestination ise flag_rounded, değilse directions_bus_rounded), renk (selected ise white, değilse primaryDark), size × .54)
```

## P-15.3 · `lib/screens/transport/live_buses.dart`

```text
BusLayer(busesAt):
  IgnorePointer > NowBuilder(every NowBuilder.live):
    MarkerLayer:
      markers: 
        busesAt(now) içindeki her bus için:
          busMarker(bus)
BusStatus(busesAt, countLabel, emptyLabel):
  NowBuilder(every NowBuilder.live):
    count = busesAt(now) sayısı
    Container(dolgu yatay 12 dikey 10, renk card, yarıçap 14, kenar 1px cardBorder) > Row:
      BusIcon(active count > 0)
      · 12
      Expanded > Text((count = 0 ise emptyLabel, değilse '{count} {countLabel}'), 14/w800 ink)
BusIcon(size (varsayılan 30), active (varsayılan true)):
  CircleAvatar(yarıçap size / 2, zemin (active ise busColor, değilse muted)) > Icon(directions_bus_rounded, renk white, size × .6)
```

## P-15.4 · `lib/screens/transport/transport_stops_screen.dart`

```text
TransportStopsScreen:
  Scaffold(zemin background, appBar transportAppBar('Duraklar')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > TransitNetworkView:
      StopPlanner(network)
StopPlanner(network):
  MapScrollPage(map stopsMap):
    above: 
      StopField(başlık 'Biniş durağı', değer boarding.name, simge directions_bus_rounded, seçili selectDestination değil, dokununca → openList(asDestination false), onClear → boarding yoksa yok, değilse clear(destination false))
      · 10
      StopField(başlık 'İniş durağı (isteğe bağlı)', değer destination.name, simge flag_rounded, seçili selectDestination, dokununca → openList(asDestination true), onClear → destination yoksa yok, değilse clear(destination true))
      · 10
      Text((boarding var ve destination varsa 'Durakları listeden veya haritadan değiştirebilirsiniz.', değilse (selectDestination ise 'Listeden veya haritadan iniş durağını seçin.', değilse 'Listeden veya haritadan biniş durağını seçin.')), 13 muted)
      · 10
    below: 
      · 10
      boarding var (stop) ise:
        BusStatus(busesAt buses, countLabel 'otobüs yaklaşıyor', emptyLabel 'Şu anda yaklaşan otobüs yok')
        · 12
        NowBuilder(every NowBuilder.live):
          ArrivalsPanel(stop, arrivals arrivals(now), buses buses(now), now)
      değilse:
        SampleNote('Biniş durağını seçince o durağa gelen otobüsler burada listelenir ve haritada görünür. İniş durağı da seçerseniz yalnızca o yöne gidenler listelenir.')
  stopsMap:
    chosen:
      boarding (varsa)
      destination (varsa)
    SizedBox(boy 300) > Stack:
      CityMap(center mapCenter, zoom 12.7):
        layers: 
          route doluysa:
            routeLayer(route)
          MarkerLayer:
            markers: 
              userPoint var (point) ise:
                userMarker(point)
              network.stops içindeki her stop için:
                chosen içinde stop yoksa:
                  pin(stop)
              chosen içindeki her stop için:
                pin(stop)
                stopLabel(stop)
          BusLayer(buses)
      Positioned(sağ 10, alt 10) > MapRoundButton(simge near_me_rounded, ipucu 'En yakın durağı seç', meşgul locating, basınca → selectNearest)
  pin(stop):
    stopPin(stop, seçili stop = boarding ya da stop = destination, isDestination stop = destination)
ArrivalsPanel(stop, arrivals, buses, now):
  AppPanel > Column(çapraz start):
    Row:
      Expanded > Column(çapraz start):
        Text('Gelen Otobüsler', 17/w800 ink)
        · 2
        Text('{stop.name} durağı', 13 muted)
      TextButton.icon(stil ön renk primaryDark, simge directions_outlined 19, yazı 'Yol Tarifi', basınca → openDirections(stop.location))
    arrivals boşsa:
      EmptyStateView(simge alt_route_rounded, başlık 'Bu duraklar arasında hat yok', ileti 'Başka bir iniş durağı seçin ya da yalnızca biniş durağıyla arayın.')
    değilse:
      · 10
      arrivals içindeki her arrival için:
        ArrivalRow(arrival, now):
          approaching: 
            buses içindeki her bus için:
              bus.line = arrival.line ve bus.returnTrip = arrival.returnTrip ise:
                ApproachingBus(bus, wait waitLabel(bus.arrivalAt(stop), now))
      · 8
      SampleNote('Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır; trafiğe göre değişebilir.')
ApproachingBus(bus, wait):
  Container(dış boşluk sol 54 üst 8, dolgu 8, renk busColor %9, yarıçap 10) > Row:
    BusIcon(boyut 24)
    · 8
    Expanded > Text('Sıradaki durak: {bus.nextStop.name}', 12.5 ink)
    · 8
    Text(wait, 13/w800 ink)
ArrivalRow(arrival, now, approaching):
  line = arrival.line
  InkWell(yarıçap 12, dokununca → TransportLineDetailScreen(line, initialReturnTrip arrival.returnTrip) açılır) > Container(dolgu dikey 10, kenar Border(üst 1px cardBorder)) > Column:
    Row:
      TransportLineBadge(line.number, boyut 42)
      · 12
      Expanded > Column(çapraz start):
        Text(line.name, 14.5/w800 ink)
        · 2
        Text(line.directionLabel(returnTrip arrival.returnTrip), 12.5 muted)
      · 8
      WaitTime(times arrival.times, now)
    …approaching
StopField(title, value, icon, selected, onTap, onClear):
  Material(renk card, biçim yarıçap 16 kenar (selected ise 1.6, değilse 1)px (selected ise primaryDark, değilse cardBorder)) > InkWell(yarıçap 16, dokununca → onTap) > Padding(dolgu yatay 12 dikey 10) > Row:
    TintedIcon(icon, boyut 40)
    · 12
    Expanded > Column(çapraz start):
      Text(title, 12 muted)
      · 2
      Text((value, yoksa 'Durak seçin'), 15/w700 (value yoksa muted, değilse ink))
    onClear varsa:
      IconButton(ipucu '{title} temizle', simge close_rounded muted, basınca → onClear)
    Icon(keyboard_arrow_down_rounded, renk primaryDark, 28)
```

## P-15.4 · `lib/screens/transport/stop_list_sheet.dart`

```text
showStopListSheet alt penceresi (tam boy açılabilir true, güvenli alan true, tutamaç true, zemin card):
  StopListSheet(başlık title, network, seçili selected, excluded)
StopListSheet(title, network, selected, excluded):
  stops:
    network.stopsMatching(query) içindeki her stop için:
      stop ≠ excluded ise:
        stop
  keyboard = klavye yüksekliği
  FractionallySizedBox(heightFactor (keyboard > 0 ise 1, değilse .72)) > Padding(dolgu alt keyboard) > Column(çapraz stretch):
    Padding(dolgu 22,0,22,12) > Text(title, 20/w800 ink)
    Padding(dolgu 20,0,20,8) > TextField(süs transportSearchDecoration('Durak ara'), değişince (value) → query: value)
    Expanded:
      stops boşsa:
        Padding(dolgu 24) > Text('Bu adla bir durak bulunamadı.', yazı hizası center, muted)
      değilse:
        Scrollbar(thumbVisibility true) > ListView.separated(dolgu 8,0,8,16, itemCount stops sayısı):
          öğelerin arası: Divider(boy 1, indent 60, endIndent 14, renk cardBorder)
          her öğe: StopTile(stop stops (index. sıradaki), lines network.linesAt(stops (index. sıradaki)), seçili stops (index. sıradaki) = selected)
StopTile(stop, lines, selected):
  ListTile(seçili selected, selectedColor primaryDark, biçim yarıçap 14, alt yazı (lines boşsa yok, değilse Text('{lines sayısı > 1 ise 'Hatlar', değilse 'Hat'}: {[lines içindeki her line için: line.number], arası ', '}', stil 12.5 muted)), dokununca → kapanır (sonuç stop)):
    solda: Icon(directions_bus_rounded, renk primaryDark)
    başlık: Text(stop.name, 15/w700 ink)
    sağda: selected ise:
      Icon(check_rounded, renk primaryDark)
    değilse:
      yok
```

## P-15.5 · `lib/screens/transport/transit_card_screen.dart`

```text
TransitCardScreen(ownerId):
  removeCard penceresi:
    AlertDialog(başlık 'Kartı kaldır', içerik '{card.maskedNumber} numaralı kart hesabınızdan kaldırılacak. Bakiyesi kartta kalır; aynı numarayla yeniden eklerseniz geri gelir.'):
      düğmeler: 
        TextButton(basınca → kapanır (sonuç false)) > Text('Vazgeç')
        TextButton(basınca → kapanır (sonuç true)) > Text('Kartı Kaldır')
  Scaffold(zemin background, appBar transportAppBar('Ulaşım Kartım')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      card hatası var (message) ise:
        SingleChildScrollView > ErrorRetryView(ileti message, onRetry → card.retry)
      card.loading ise:
        LoadingView
      card yoksa:
        EmptyCard(onAdd → addCard)
      AddedCard(card, onTopUp → topUp(card), onRemove → removeCard(card))
EmptyCard(onAdd):
  LayoutBuilder:
    SingleChildScrollView(dolgu 24,12,24,28) > ConstrainedBox(sınır minHeight constraints.maxHeight - 40) > Column(ana center):
      Image.asset('assets/images/transit_card_empty.png', boy 180, sığdırma contain):
        errorBuilder: ClipRRect(yarıçap 18) > SizedBox(en 270, boy 180) > EmptyImageBox
      · 24
      Text('Henüz kart eklenmedi', yazı hizası center, 22/w800 ink)
      · 10
      Text('Ulaşım kartınızı ekleyerek bakiyenizi ve son işlemlerinizi görüntüleyin.', yazı hizası center, 14.5 muted satır 1.4)
      · 24
      SizedBox(en sonsuz) > FilledButton.icon(stil transportButtonStyle, simge add_card_rounded, yazı 'Kart Ekle', basınca → onAdd)
      · 10
      Text('Kart sistemi deneme amaçlıdır; yeni kartın bakiyesi sıfırdır.', yazı hizası center, 12 muted)
AddedCard(card, onTopUp, onRemove):
  ListView(dolgu 20,8,20,26):
    TransitCardVisual(number card.maskedNumber, balanceLabel liraText(card.balance))
    · 14
    Row:
      Expanded > ActionButton(simge add_card_rounded, başlık 'Bakiye Yükle', dokununca → onTopUp)
      · 10
      Expanded > ActionButton(simge credit_card_off_outlined, başlık 'Kartı Kaldır', dokununca → onRemove)
    · 22
    Text('Son İşlemler', 18/w800 ink)
    · 10
    ListenableBuilder:
      history
    · 10
    SampleNote('Kart sistemi deneme amaçlıdır; yüklemelerde gerçek ödeme alınmaz.')
  history:
    transactions hatası var (message) ise:
      ErrorBanner(ileti message, onRetry → transactions.retry)
    transactions yoksa:
      LoadingView(ileti 'İşlemler yükleniyor…')
    transactions boşsa:
      AppPanel(dolgu 0) > EmptyStateView(simge receipt_long_outlined, başlık 'Henüz işlem yok', ileti 'Bakiye yüklediğinizde işlemleriniz burada listelenir.')
    now = şu an
    AppPanel(dolgu 14,4,14,4) > Column:
      transactions içindeki her item için (sırası i):
        TransactionRow(transaction item, now, divider i > 0)
TransactionRow(transaction, now, divider):
  topUp = transaction.type = topUp
  Container(dolgu dikey 11, kenar (divider ise Border(üst 1px cardBorder), değilse yok)) > Row:
    TintedIcon((topUp ise account_balance_wallet_outlined, değilse directions_bus_outlined), boyut 38)
    · 12
    Expanded > Column(çapraz start):
      Text((topUp ise 'Bakiye yükleme', değilse 'Biniş'), 14/w800 ink)
      · 1
      Text((topUp ise 'Mobil uygulama', değilse transaction.line), en çok satır 1, taşma ellipsis, 12 muted)
    · 8
    Column(çapraz end):
      Text('{topUp ise '+', değilse '−'}{liraText(transaction.amount)}', 14/w800 (topUp ise 0xFF398B61, değilse ink))
      · 1
      Text(relativeTime(transaction.createdAt, now), 11.5 muted)
ActionButton(icon, title, onTap):
  Material(renk card, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(yarıçap 16, dokununca → onTap) > Padding(dolgu yatay 6 dikey 14) > Row(ana center):
    Icon(icon, renk primaryDark, 22)
    · 8
    Flexible > Text(title, 14/w800 ink)
```

## P-15.5 · `lib/screens/transport/transit_card_sheets.dart`

```text
show alt penceresi (tam boy açılabilir true, tutamaç true, zemin card):
  sheet
SheetFrame(title, children, error, saving, action, onAction):
  SafeArea > SingleChildScrollView(dolgu 22,0,22,18 + klavye yüksekliği) > Column(ana boyut min, çapraz stretch):
    Text(title, 20/w800 ink)
    · 8
    …children
    error var (message) ise:
      · 12
      Semantics(liveRegion true) > Text(message, 13/w600 0xFFB3261E)
    · 18
    FilledButton(stil transportButtonStyle, basınca → saving ise yok, değilse onAction):
      saving ise:
        SizedBox.square(dimension 20) > CircularProgressIndicator(çizgi kalınlığı 2.4)
      değilse:
        Text(action)
hintStyle = 13.5 muted satır 1.4
AddCardSheet(ownerId):
  SheetFrame(başlık 'Kart Ekle', error, saving, action 'Kartı Ekle', onAction → save):
    Text('Ulaşım kartınızın üzerindeki {TransitCard.numberLength} haneli numarayı yazın.', hintStyle)
    · 14
    TextField(autofocus true, açık saving değil, klavye number, 19/w700 ink harf aralığı 2, değişince → error boşalır, klavyeden onaylanınca → save):
      inputFormatters: 
        FilteringTextInputFormatter.digitsOnly
        LengthLimitingTextInputFormatter(TransitCard.numberLength)
      süs: InputDecoration(etiket 'Kart numarası', counterText '{number yazısı sayısı}/{TransitCard.numberLength}', kenar kenarlık yarıçap 14):
        ön simge: Icon(credit_card_rounded)
    · 6
    SampleNote('Banka kartı numaranızı yazmayın; istenmez.')
TopUpSheet(card):
  amounts = [5000, 10000, 20000, 50000]
  SheetFrame(başlık 'Bakiye Yükle', error, saving, action (amount yoksa 'Tutar Seçin', değilse '{liraText(amount)} Yükle'), onAction → amount yoksa yok, değilse save):
    Text('Şu anki bakiyeniz {liraText(card.balance)}.', hintStyle)
    · 14
    Wrap(aralık 8, satır aralığı 8):
      amounts içindeki her value için:
        AppChoiceChip(yazı '{value ~/ 100} ₺', seçili amount = value ve custom yazısı boş, seçilince → saving değilse pick(value))
    · 14
    TextField(açık saving değil, klavye number, etiket 'Başka tutar', örnek yazı '10 – 1000', suffixText '₺', kenar kenarlık yarıçap 14, değişince → onCustomChanged):
      inputFormatters: 
        FilteringTextInputFormatter.digitsOnly
        LengthLimitingTextInputFormatter(4)
    · 14
    Container(dolgu 12, renk softTint, yarıçap 14) > Row(çapraz start):
      Icon(info_outline_rounded, 19, renk primaryDark)
      · 9
      Expanded > Text('Bu bir deneme yüklemesidir. Gerçek ödeme alınmaz, banka kartı bilgisi istenmez.', 13 ink satır 1.35)
```

## P-15.5 · `lib/widgets/transit_card_visual.dart`

```text
TransitCardVisual(number, balanceLabel):
  ConstrainedBox(sınır minHeight 170 × 1.0 × yazı ölçeği) > AspectRatio(aspectRatio 1.7 / 1.0 × yazı ölçeği) > ClipRRect(yarıçap 18) > Stack(sığdırma expand):
    Image.asset('assets/images/transit_card_bg.png', sığdırma cover):
      errorBuilder: EmptyImageBox(renk primaryDark, iconColor white38)
    Padding(dolgu yatay 16 dikey 9) > Column(çapraz start):
      Row(çapraz start):
        Icon(directions_bus_filled_rounded, renk white, 28)
        · 9
        Expanded > Column(çapraz start):
          Text('Ulaşım Kartım', en çok satır 1, taşma ellipsis, 17/w800 white)
          · 4
          TrialBadge
        Icon(contactless_rounded, renk white, 28)
      Spacer
      Text(number, 17/w800 white harf aralığı 1)
      · 4
      Container(boy 1, en 175, renk white38)
      · 4
      Text('Bakiye', 12 white)
      Text(balanceLabel, en çok satır 1, 19/w800 white)
TrialBadge:
  Container(dolgu yatay 9 dikey 3, renk 0xFFADE5D5, yarıçap 14) > Text('Deneme kartı', 10/w700 0xFF07554C)
```
