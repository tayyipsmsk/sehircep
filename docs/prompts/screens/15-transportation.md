# Ulaşım & Akıllı Durak – Yerleşim ve Ölçüler

Küme: [15-transportation.md](../modules/15-transportation.md)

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

## P-15.2 · `lib/screens/transport/transport_screen.dart`

```text
TransportScreen(onMap, onReport, onRequests, onProfile):
  Scaffold(zemin background, appBar transportAppBar('Ulaşım & Akıllı Durak')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      userId = SessionStore.instance.user?.id
      ListView(dolgu 20,4,20,24):
        _Hero
        · 22
        Text('Hizmetler', 18/w800 ink)
        · 12
        ServiceCard(icon route_rounded, title 'Hatlar', subtitle 'Güzergâhları, durakları ve sefer saatlerini inceleyin.', onTap → _push(context, TransportLinesScreen()))
        ServiceCard(icon directions_bus_outlined, title 'Duraklar', subtitle 'Durağınızı seçin, gelen otobüsleri ve varış sürelerini görün.', onTap → _push(context, TransportStopsScreen()))
        _CardService(ownerId userId)
    bottomNavigationBar: SafeArea(top false) > Container(renk white, dolgu 4,4,4,6) > Row:
      _NavItem(icon home_outlined, label 'Ana sayfa', onTap → Navigator.pop())
      _NavItem(icon map_outlined, label 'Harita', onTap → _navigate(context, onMap))
      Expanded > Column(mainAxisSize min):
        Material(renk primaryDark, biçim CircleBorder) > InkWell(onTap → _navigate(context, onReport)) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      _NavItem(icon format_list_bulleted_rounded, label 'İşlemlerim', onTap → _navigate(context, onRequests))
      _NavItem(icon person_outline_rounded, label 'Profil', onTap → _navigate(context, onProfile))
_Hero:
  ClipRRect(yarıçap 18) > SizedBox(boy 140) > Stack(fit expand):
    Image.asset('assets/images/transport_hero.png', fit cover):
      errorBuilder: EmptyImageBox:
        alignment: Alignment(.6, 0)
    Align(hiza topLeft) > Padding(dolgu 16,18,0,0) > FractionallySizedBox(widthFactor .55) > Text('Şehir içi ulaşım için ihtiyacınız olan her şey', 19/w800 ink satır 1.15)
_CardService(ownerId):
  ListenableBuilder:
    card = _card?.value
    ServiceCard(icon credit_card_rounded, title 'Ulaşım Kartım', subtitle 'Kartınızı ekleyin, bakiye yükleyin ve son işlemlerinizi görün.', badge ownerId == null ? 'Giriş gerekir' : yok, onTap → requireSignIn(context, reason: SignInReason.transitCard, action: () => Navigator.push(sayfa(TransitCardScreen(ownerId: ownerId!))))):
      footer: card == null ise:
        yok
      değilse:
        _CardSummary(card card)
_CardSummary(card):
  Container(dolgu yatay 14 dikey 10, renk softTint, yarıçap 14) > Row:
    Icon(directions_bus_filled_rounded, renk primaryDark, 20)
    · 8
    Expanded > Text('Kart ${card.maskedNumber}', maxLines 1, overflow ellipsis, 13 muted)
    · 8
    Column(çapraz end):
      Text('Bakiye', 11 muted)
      Text(liraText(card.balance), 16/w800 ink)
_NavItem(icon, label, onTap):
  Expanded > InkWell(onTap → onTap) > Padding(dolgu dikey 5) > Column(mainAxisSize min):
    Icon(icon, 25, renk muted)
    · 3
    FittedBox(fit scaleDown) > Text(label, 10)
```

## P-15.2 · `lib/screens/transport/transport_widgets.dart`

```text
transportAppBar(title):
  AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
    title: Text(title, w800 ink)
transportButtonStyle = zemin primaryDark, dolgu dikey 15, yazı 15/w800, biçim yarıçap 14
TransitNetworkView(builder):
  FutureBuilder(future _network):
    snapshot.connectionState != ConnectionState.done ise:
      Center > LoadingView
    snapshot.error case final error? ise:
      Center > SingleChildScrollView > ErrorRetryView(message error is AppFailure ? error.message : 'Lütfen tekrar deneyin.', onRetry → _retry)
    network = snapshot.requireData
    network.stops.isEmpty || network.lines.isEmpty ise:
      Center > EmptyStateView(icon directions_bus_outlined, title 'Henüz hat bilgisi yok', message 'Hatlar ve duraklar eklendiğinde burada görünür.')
    builder(context, network)
WaitTime(times, now):
  Column(çapraz end):
    Text(waitLabel(times.first, now), 18/w900 primaryDark)
    Text(waitDetail(times, now), 11.5 muted)
transportSearchDecoration(hint):
  InputDecoration(örnek yazı hint, isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
    prefixIcon: Icon(search_rounded)
TransportLineBadge(number, size = 48):
  Container(en size, boy size, hiza center, renk primaryDark, yarıçap size * .28) > FittedBox(fit scaleDown) > Padding(dolgu yatay 4) > Text(number, size * .36/w900 white)
TransportSegmented(first, second, secondSelected, onChanged):
  Container(dolgu 4, renk card, yarıçap 16, kenar 1px cardBorder) > Row:
    _segment(first, !secondSelected, () => onChanged(false))
    _segment(second, secondSelected, () => onChanged(true))
  _segment(text, selected, onTap):
    Expanded > Semantics(selected selected, button true) > Material(renk selected ? primaryDark : transparent, yarıçap 12) > InkWell(yarıçap 12, onTap → onTap) > Padding(dolgu yatay 4 dikey 10) > Text(text, textAlign center, maxLines 1, overflow ellipsis, 13.5/w700 selected ? white : ink)
TransportInfoChip(icon, text):
  Container(dolgu yatay 9 dikey 4, renk softTint, yarıçap 20) > Row(mainAxisSize min):
    Icon(icon, 14, renk primaryDark)
    · 4
    Flexible > Text(text, 12/w700 primaryDark)
```

## P-15.3 · `lib/screens/transport/transport_lines_screen.dart`

```text
TransportLinesScreen:
  Scaffold(zemin background, appBar transportAppBar('Hatlar')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > TransitNetworkView:
      _lineList(network.linesMatching(_query))
  _lineList(matching):
    ListView(dolgu 20,4,20,24):
      TextField(süs transportSearchDecoration('Hat numarası, güzergâh veya durak'), onChanged(value) → setState(() => _query = value))
      · 10
      SampleNote('Örnek hatlar ve sefer saatleri gösterilmektedir.')
      · 12
      matching.isEmpty ise:
        EmptyStateView(icon search_off_rounded, title 'Hat bulunamadı', message 'Hat numarasını ya da durak adını kontrol edip yeniden deneyin.')
      değilse:
        her final line in matching için:
          _LineCard(line line, onTap → Navigator.push(sayfa(TransportLineDetailScreen(line: line))))
_LineCard(line, onTap):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, onTap → onTap) > Padding(dolgu 14) > Row:
    TransportLineBadge(line.number)
    · 14
    Expanded > Column(çapraz start):
      Text(line.name, 15.5/w800 ink)
      · 3
      Text('${line.route.first.stop.name} → ${line.route.last.stop.name}', maxLines 1, overflow ellipsis, 12.5 muted)
      · 8
      Wrap(aralık 6, satır aralığı 6):
        TransportInfoChip(icon place_outlined, text '${line.route.length} durak')
        TransportInfoChip(icon schedule_rounded, text 'Her ${line.headwayMinutes} dk')
    · 4
    Icon(chevron_right_rounded, renk muted)
```

## P-15.3 · `lib/screens/transport/transport_line_detail.dart`

```text
TransportLineDetailScreen(line, initialReturnTrip = false):
  line = line
  stops = line.stopsFor(returnTrip: _returnTrip)
  Scaffold(zemin background, appBar transportAppBar('Hat Detayı')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > MapScrollPage:
      above: 
        AppPanel > Column(çapraz start):
          Row:
            TransportLineBadge(line.number, size: 54)
            · 14
            Expanded > Column(çapraz start):
              Text(line.name, 17/w800 ink)
              · 3
              Text('${stops.first.name} → ${stops.last.name}', 13 muted)
          · 12
          Wrap(aralık 6, satır aralığı 6):
            TransportInfoChip(icon place_outlined, text '${stops.length} durak')
            TransportInfoChip(icon schedule_rounded, text 'Her ${line.headwayMinutes} dk')
            TransportInfoChip(icon wb_twilight_rounded, text '${clockLabel(line.firstDeparture)} – ${clockLabel(line.lastDeparture)}')
        · 12
        TransportSegmented(first 'Gidiş', second 'Dönüş', secondSelected _returnTrip, onChanged(value) → setState(() => _returnTrip = value))
        · 12
      map: _RouteMap(stops stops, fit _wholeLine, busesAt _buses)
      below: 
        · 10
        BusStatus(busesAt _buses, countLabel 'otobüs yolda', emptyLabel 'Şu anda yolda otobüs yok')
        · 10
        _NextDeparture(line line, returnTrip _returnTrip)
        · 12
        AppPanel(dolgu 14,14,14,10) > Column(çapraz stretch):
          TransportSegmented(first 'Duraklar', second 'Sefer Saatleri', secondSelected _showTimes, onChanged(value) → setState(() => _showTimes = value))
          · 12
          _showTimes ise:
            _Timetable(line line, from stops.first.name)
          değilse:
            _StopTimeline(line line, returnTrip _returnTrip)
_NextDeparture(line, returnTrip):
  NowBuilder:
    from = line.stopsFor(returnTrip: returnTrip).first
    times = line.nextArrivals(from, returnTrip: returnTrip, now: now)
    Container(dolgu 14, renk softTint, yarıçap 14) > Row:
      Icon(departure_board_rounded, renk primaryDark, 24)
      · 12
      Expanded > Column(çapraz start):
        Text('Sıradaki kalkış', 13.5/w800 ink)
        · 2
        Text('${from.name} durağından', 12.5 muted)
      · 8
      WaitTime(times times, now now)
_StopTimeline(line, returnTrip):
  NowBuilder(every NowBuilder.live):
    buses = line.busesAt(now, returnTrip: returnTrip)
    stops = line.stopsFor(returnTrip: returnTrip)
    Column:
      her final (i, stop) in stops.indexed için:
        _StopRow(name stop.name, time line.nextArrivals(stop, returnTrip: returnTrip, now: now, count: 1, includeLastStop: true).first, now now, first i == 0, last i == stops.length - 1)
        her final bus in buses.reversed için:
          bus.nextIndex == i + 1 ise:
            _BusRow(bus bus, now now)
      · 6
      SampleNote('Süreler, durağa gelecek ilk otobüse göredir. Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır.')
_BusRow(bus, now):
  _TimelineRow:
    dot: BusIcon(size: 26)
    Container(dış boşluk dikey 4, dolgu yatay 10 dikey 9, renk busColor.withValues(alpha: .09), yarıçap 10) > Text(approachLabel(bus, now), 13/w700 ink)
_TimelineRow(dot, child, first = false, last = false):
  IntrinsicHeight > Row(çapraz stretch):
    SizedBox(en 26) > Stack(hiza center):
      Column:
        her final hidden in [first, last] için:
          Expanded > Container(en 3, renk hidden ? transparent : primaryDark.withValues(alpha: .3))
      dot
    · 12
    Expanded > child
_StopRow(name, time, now, first, last):
  end = first || last
  wait = waitLabel(time, now)
  clock = clockTime(time)
  _TimelineRow(first first, last last):
    dot: Container(en end ? 16 : 12, boy end ? 16 : 12, renk end ? primaryDark : card, biçim circle, kenar 3px primaryDark)
    ConstrainedBox(constraints minHeight 54) > Row:
      Expanded > Column(ana center, çapraz start):
        Text(name, 14.5/end ? w800 : w600 ink)
        end ise:
          Text(first ? 'Kalkış durağı' : 'Son durak', 12 muted)
      · 8
      Column(ana center, çapraz end):
        Text(wait, 14/w800 primaryDark)
        wait != clock ise:
          Text(clock, 11.5 muted)
_Timetable(line, from):
  hours = line.departuresByHour
  Column(çapraz stretch):
    Row:
      _TimeSummary(label 'İlk sefer', value clockLabel(line.firstDeparture))
      _TimeSummary(label 'Son sefer', value clockLabel(line.lastDeparture))
      _TimeSummary(label 'Sıklık', value '${line.headwayMinutes} dk')
    · 12
    Text('Kalkış: $from · Her gün', 12.5 muted)
    · 6
    her final entry in hours.entries için:
      Container(dolgu dikey 7, kenar Border(top: 1px cardBorder)) > Row:
        SizedBox(en 44) > Text(entry.key.toString().padLeft(2, '0'), 15/w800 ink)
        Expanded > Wrap(aralık 14):
          her final minute in entry.value için:
            Text(minute.toString().padLeft(2, '0'), 14 ink)
    · 6
    SampleNote('Örnek sefer saatleri gösterilmektedir.')
_TimeSummary(label, value):
  Expanded > Container(dış boşluk yatay 3, dolgu dikey 10, renk background, yarıçap 12) > Column:
    Text(label, 11.5 muted)
    · 3
    Text(value, 16/w800 ink)
_RouteMap(stops, fit, controller, busesAt):
  Semantics(label 'Güzergâh haritası: ${stops.first.name} ile ${stops.last.name} arası, ${stops.length} durak') > SizedBox(boy 280) > Stack:
    CityMap(center stops.first.location, fit fit):
      layers: 
        routeLayer(stops)
        MarkerLayer:
          markers: 
            her final (i, stop) in stops.indexed için:
              routeDot(stop, end i == 0 || i == stops.length - 1)
            stopLabel(stops.first)
            stopLabel(stops.last)
        BusLayer(busesAt)
    Positioned(right 10, bottom 10) > MapRoundButton(icon zoom_out_map_rounded, ipucu 'Hattın tamamını göster', onPressed → controller.fitCamera(fit))
```

## P-15.3 · `lib/screens/transport/transport_map.dart`

```text
_mapPadding(right):
  EdgeInsets.fromLTRB(34, 52, right, 26)
MapScrollPage(above, map, below):
  Align(hiza topCenter) > SingleChildScrollView(dolgu 20,4,20,24):
    physics: _touchingMap ise:
      NeverScrollableScrollPhysics
    değilse:
      yok
    Column(çapraz stretch):
      …above
      Listener(onPointerDown → _touch(true), onPointerUp → _touch(false), onPointerCancel → _touch(false)) > ClipRRect(yarıçap 18) > map
      …below
routeDot(stop, end):
  Marker(point stop.location, en end ? 18 : 13, boy end ? 18 : 13) > Container(renk end ? primaryDark : white, biçim circle, kenar 3px end ? white : primaryDark)
stopLabel(stop):
  Marker(point stop.location, en 150, boy 44, hiza topCenter) > IgnorePointer > Align(hiza topCenter) > Container(dolgu yatay 7 dikey 3, renk white, yarıçap 8, boxShadow [BoxShadow(color: 0x30000000, blurRadius: 4)]) > Text(stop.name, maxLines 1, overflow ellipsis, textScaler TextScaler.noScaling, 11.5/w800 ink)
busColor = 0xFFB85C00
busMarker(bus):
  Marker(anahtar 'bus-${bus.id}', point bus.location, en 62, boy 26) > Semantics(label '${bus.line.number} numaralı otobüs, sıradaki durak ${bus.nextStop.name}') > Container(renk busColor, yarıçap 13, kenar 2px white, boxShadow [BoxShadow(color: 0x55000000, blurRadius: 5)]) > FittedBox(fit scaleDown) > Row(mainAxisSize min):
    Icon(directions_bus_rounded, renk white, 14.5)
    · 3
    Text(bus.line.number, textScaler TextScaler.noScaling, 12/w900 white)
stopPin(stop, selected, isDestination, onTap):
  size = selected ? 36.0 : 28.0
  Marker(anahtar 'stop-${stop.id}', point stop.location, en size, boy size) > Tooltip(message stop.name) > Semantics(button true, label '${stop.name} durağını seç') > GestureDetector(onTap → onTap) > Container(renk selected ? primaryDark : white, biçim circle, kenar 2px selected ? white : primaryDark, boxShadow [BoxShadow(color: 0x40000000, blurRadius: 4)]) > Icon(isDestination ? flag_rounded : directions_bus_rounded, renk selected ? white : primaryDark, size * .54)
```

## P-15.3 · `lib/screens/transport/live_buses.dart`

```text
BusLayer(busesAt):
  IgnorePointer > NowBuilder(every NowBuilder.live):
    MarkerLayer:
      markers: 
        her final bus in busesAt(now) için:
          busMarker(bus)
BusStatus(busesAt, countLabel, emptyLabel):
  NowBuilder(every NowBuilder.live):
    count = busesAt(now).length
    Container(dolgu yatay 12 dikey 10, renk card, yarıçap 14, kenar 1px cardBorder) > Row:
      BusIcon(active count > 0)
      · 12
      Expanded > Text(count == 0 ? emptyLabel : '$count $countLabel', 14/w800 ink)
BusIcon(size = 30, active = true):
  CircleAvatar(radius size / 2, zemin active ? busColor : muted) > Icon(directions_bus_rounded, renk white, size * .6)
```

## P-15.4 · `lib/screens/transport/transport_stops_screen.dart`

```text
TransportStopsScreen:
  Scaffold(zemin background, appBar transportAppBar('Duraklar')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > TransitNetworkView:
      _StopPlanner(network)
_StopPlanner(network):
  MapScrollPage(map _stopsMap()):
    above: 
      _StopField(title 'Biniş durağı', value _boarding?.name, icon directions_bus_rounded, selected !_selectDestination, onTap → _openList(asDestination: false), onClear → _boarding == null ? null : () => _clear(destination: false))
      · 10
      _StopField(title 'İniş durağı (isteğe bağlı)', value _destination?.name, icon flag_rounded, selected _selectDestination, onTap → _openList(asDestination: true), onClear → _destination == null ? null : () => _clear(destination: true))
      · 10
      Text(_boarding != null && _destination != null ? 'Durakları listeden veya haritadan değiştirebilirsiniz.' : _selectDestination ? 'Listeden veya haritadan iniş durağını seçin.' : 'Listeden veya haritadan biniş durağını seçin.', 13 muted)
      · 10
    below: 
      · 10
      _boarding case final stop? ise:
        BusStatus(busesAt _buses, countLabel 'otobüs yaklaşıyor', emptyLabel 'Şu anda yaklaşan otobüs yok')
        · 12
        NowBuilder(every NowBuilder.live):
          _ArrivalsPanel(stop stop, arrivals _arrivals(now), buses _buses(now), now now)
      değilse:
        SampleNote('Biniş durağını seçince o durağa gelen otobüsler burada listelenir ve haritada görünür. İniş durağı da seçerseniz yalnızca o yöne gidenler listelenir.')
  _stopsMap():
    route = _route
    chosen =
      ?_boarding
      ?_destination
    SizedBox(boy 300) > Stack:
      CityMap(center mapCenter, zoom 12.7):
        layers: 
          route.isNotEmpty ise:
            routeLayer(route)
          MarkerLayer:
            markers: 
              _userPoint case final point? ise:
                userMarker(point)
              her final stop in _network.stops için:
                !chosen.contains(stop) ise:
                  _pin(stop)
              her final stop in chosen için:
                _pin(stop)
                stopLabel(stop)
          BusLayer(_buses)
      Positioned(right 10, bottom 10) > MapRoundButton(icon near_me_rounded, ipucu 'En yakın durağı seç', busy _locating, onPressed → _selectNearest)
  _pin(stop):
    stopPin(stop, selected stop == _boarding || stop == _destination, isDestination stop == _destination)
_ArrivalsPanel(stop, arrivals, buses, now):
  AppPanel > Column(çapraz start):
    Row:
      Expanded > Column(çapraz start):
        Text('Gelen Otobüsler', 17/w800 ink)
        · 2
        Text('${stop.name} durağı', 13 muted)
      TextButton.icon(stil ön renk primaryDark, icon directions_outlined 19, label 'Yol Tarifi', onPressed → openDirections(context, stop.location))
    arrivals.isEmpty ise:
      EmptyStateView(icon alt_route_rounded, title 'Bu duraklar arasında hat yok', message 'Başka bir iniş durağı seçin ya da yalnızca biniş durağıyla arayın.')
    değilse:
      · 10
      her final arrival in arrivals için:
        _ArrivalRow(arrival arrival, now now):
          approaching: 
            her final bus in buses için:
              bus.line == arrival.line && bus.returnTrip == arrival.returnTrip ise:
                _ApproachingBus(bus bus, wait waitLabel(bus.arrivalAt(stop), now))
      · 8
      SampleNote('Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır; trafiğe göre değişebilir.')
_ApproachingBus(bus, wait):
  Container(dış boşluk sol 54 üst 8, dolgu 8, renk busColor.withValues(alpha: .09), yarıçap 10) > Row:
    BusIcon(size: 24)
    · 8
    Expanded > Text('Sıradaki durak: ${bus.nextStop.name}', 12.5 ink)
    · 8
    Text(wait, 13/w800 ink)
_ArrivalRow(arrival, now, approaching):
  line = arrival.line
  InkWell(yarıçap 12, onTap → Navigator.push(sayfa(TransportLineDetailScreen(line: line, initialReturnTrip: arrival.returnTrip)))) > Container(dolgu dikey 10, kenar Border(top: 1px cardBorder)) > Column:
    Row:
      TransportLineBadge(line.number, size: 42)
      · 12
      Expanded > Column(çapraz start):
        Text(line.name, 14.5/w800 ink)
        · 2
        Text(line.directionLabel(returnTrip: arrival.returnTrip), 12.5 muted)
      · 8
      WaitTime(times arrival.times, now now)
    …approaching
_StopField(title, value, icon, selected, onTap, onClear):
  Material(renk card, biçim yarıçap 16 kenar selected ? 1.6 : 1px selected ? primaryDark : cardBorder) > InkWell(yarıçap 16, onTap → onTap) > Padding(dolgu yatay 12 dikey 10) > Row:
    TintedIcon(icon, size: 40)
    · 12
    Expanded > Column(çapraz start):
      Text(title, 12 muted)
      · 2
      Text(value ?? 'Durak seçin', 15/w700 value == null ? muted : ink)
    onClear != null ise:
      IconButton(ipucu '$title temizle', icon close_rounded muted, onPressed → onClear)
    Icon(keyboard_arrow_down_rounded, renk primaryDark, 28)
```

## P-15.4 · `lib/screens/transport/stop_list_sheet.dart`

```text
showStopListSheet alt penceresi (isScrollControlled true, useSafeArea true, showDragHandle true, zemin card):
  _StopListSheet(title title, network network, selected selected, excluded excluded)
_StopListSheet(title, network, selected, excluded):
  stops =
    her final stop in network.stopsMatching(_query) için:
      stop != excluded ise:
        stop
  keyboard = MediaQuery.viewInsetsOf(context).bottom
  FractionallySizedBox(heightFactor keyboard > 0 ? 1 : .72) > Padding(dolgu alt keyboard) > Column(çapraz stretch):
    Padding(dolgu 22,0,22,12) > Text(title, 20/w800 ink)
    Padding(dolgu 20,0,20,8) > TextField(süs transportSearchDecoration('Durak ara'), onChanged(value) → setState(() => _query = value))
    Expanded:
      stops.isEmpty ise:
        Padding(dolgu 24) > Text('Bu adla bir durak bulunamadı.', textAlign center, muted)
      değilse:
        Scrollbar(thumbVisibility true) > ListView.separated(dolgu 8,0,8,16, itemCount stops.length):
          separatorBuilder: Divider(boy 1, indent 60, endIndent 14, renk cardBorder)
          itemBuilder: _StopTile(stop stops[index], lines network.linesAt(stops[index]), selected stops[index] == selected)
_StopTile(stop, lines, selected):
  ListTile(selected selected, selectedColor primaryDark, biçim yarıçap 14, subtitle lines.isEmpty ? yok : Text('${lines.length > 1 ? 'Hatlar' : 'Hat'}: ${[for (final line in lines) line.number].join(', ')}', style: 12.5 muted), onTap → Navigator.pop(stop)):
    leading: Icon(directions_bus_rounded, renk primaryDark)
    title: Text(stop.name, 15/w700 ink)
    trailing: selected ise:
      Icon(check_rounded, renk primaryDark)
    değilse:
      yok
```

## P-15.5 · `lib/screens/transport/transit_card_screen.dart`

```text
TransitCardScreen(ownerId):
  _removeCard penceresi:
    AlertDialog(title 'Kartı kaldır', content '${card.maskedNumber} numaralı kart hesabınızdan kaldırılacak. Bakiyesi kartta kalır; aynı numarayla yeniden eklerseniz geri gelir.'):
      actions: 
        TextButton(onPressed → Navigator.pop(context, false)) > Text('Vazgeç')
        TextButton(onPressed → Navigator.pop(context, true)) > Text('Kartı Kaldır')
  Scaffold(zemin background, appBar transportAppBar('Ulaşım Kartım')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      _card.error case final message? ise:
        SingleChildScrollView > ErrorRetryView(message message, onRetry → _card.retry)
      _card.loading ise:
        LoadingView
      card = _card.value
      card == null ise:
        _EmptyCard(onAdd → _addCard)
      _AddedCard(card card, onTopUp → _topUp(card), onRemove → _removeCard(card))
_EmptyCard(onAdd):
  LayoutBuilder:
    SingleChildScrollView(dolgu 24,12,24,28) > ConstrainedBox(constraints minHeight constraints.maxHeight - 40) > Column(ana center):
      Image.asset('assets/images/transit_card_empty.png', boy 180, fit contain):
        errorBuilder: ClipRRect(yarıçap 18) > SizedBox(en 270, boy 180) > EmptyImageBox
      · 24
      Text('Henüz kart eklenmedi', textAlign center, 22/w800 ink)
      · 10
      Text('Ulaşım kartınızı ekleyerek bakiyenizi ve son işlemlerinizi görüntüleyin.', textAlign center, 14.5 muted satır 1.4)
      · 24
      SizedBox(en double.infinity) > FilledButton.icon(stil transportButtonStyle, icon add_card_rounded, label 'Kart Ekle', onPressed → onAdd)
      · 10
      Text('Kart sistemi deneme amaçlıdır; yeni kartın bakiyesi sıfırdır.', textAlign center, 12 muted)
_AddedCard(card, onTopUp, onRemove):
  ListView(dolgu 20,8,20,26):
    TransitCardVisual(number card.maskedNumber, balanceLabel liraText(card.balance))
    · 14
    Row:
      Expanded > _ActionButton(icon add_card_rounded, title 'Bakiye Yükle', onTap → onTopUp)
      · 10
      Expanded > _ActionButton(icon credit_card_off_outlined, title 'Kartı Kaldır', onTap → onRemove)
    · 22
    Text('Son İşlemler', 18/w800 ink)
    · 10
    ListenableBuilder:
      _history()
    · 10
    SampleNote('Kart sistemi deneme amaçlıdır; yüklemelerde gerçek ödeme alınmaz.')
  _history():
    _transactions.error case final message? ise:
      ErrorBanner(message message, onRetry → _transactions.retry)
    transactions = _transactions.value
    transactions == null ise:
      LoadingView(message 'İşlemler yükleniyor…')
    transactions.isEmpty ise:
      AppPanel(dolgu EdgeInsets.zero) > EmptyStateView(icon receipt_long_outlined, title 'Henüz işlem yok', message 'Bakiye yüklediğinizde işlemleriniz burada listelenir.')
    now = DateTime.now()
    AppPanel(dolgu 14,4,14,4) > Column:
      her final (i, item) in transactions.indexed için:
        _TransactionRow(transaction item, now now, divider i > 0)
_TransactionRow(transaction, now, divider):
  topUp = transaction.type == CardTransactionType.topUp
  Container(dolgu dikey 11, kenar divider ? Border(top: 1px cardBorder) : yok) > Row:
    TintedIcon(topUp ? account_balance_wallet_outlined : directions_bus_outlined, size: 38)
    · 12
    Expanded > Column(çapraz start):
      Text(topUp ? 'Bakiye yükleme' : 'Biniş', 14/w800 ink)
      · 1
      Text(topUp ? 'Mobil uygulama' : transaction.line, maxLines 1, overflow ellipsis, 12 muted)
    · 8
    Column(çapraz end):
      Text('${topUp ? '+' : '−'}${liraText(transaction.amount)}', 14/w800 topUp ? 0xFF398B61 : ink)
      · 1
      Text(relativeTime(transaction.createdAt, now), 11.5 muted)
_ActionButton(icon, title, onTap):
  Material(renk card, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(yarıçap 16, onTap → onTap) > Padding(dolgu yatay 6 dikey 14) > Row(ana center):
    Icon(icon, renk primaryDark, 22)
    · 8
    Flexible > Text(title, 14/w800 ink)
```

## P-15.5 · `lib/screens/transport/transit_card_sheets.dart`

```text
_show alt penceresi (isScrollControlled true, showDragHandle true, zemin card):
  sheet
_SheetFrame(title, children, error, saving, action, onAction):
  SafeArea > SingleChildScrollView(dolgu 22,0,22,18 + MediaQuery.viewInsetsOf(context).bottom) > Column(mainAxisSize min, çapraz stretch):
    Text(title, 20/w800 ink)
    · 8
    …children
    error case final message? ise:
      · 12
      Semantics(liveRegion true) > Text(message, 13/w600 0xFFB3261E)
    · 18
    FilledButton(stil transportButtonStyle, onPressed → saving ? null : onAction):
      saving ise:
        SizedBox.square(dimension 20) > CircularProgressIndicator(strokeWidth 2.4)
      değilse:
        Text(action)
_hintStyle = 13.5 muted satır 1.4
_AddCardSheet(ownerId):
  _SheetFrame(title 'Kart Ekle', error _error, saving _saving, action 'Kartı Ekle', onAction → _save):
    Text('Ulaşım kartınızın üzerindeki ${TransitCard.numberLength} haneli numarayı yazın.', _hintStyle)
    · 14
    TextField(autofocus true, enabled !_saving, keyboardType number, 19/w700 ink harf aralığı 2, onChanged → setState(() => _error = null), onSubmitted → _save()):
      inputFormatters: 
        FilteringTextInputFormatter.digitsOnly
        LengthLimitingTextInputFormatter(TransitCard.numberLength)
      decoration: InputDecoration(etiket 'Kart numarası', counterText '${_number.text.length}/${TransitCard.numberLength}', kenar kenarlık yarıçap 14):
        prefixIcon: Icon(credit_card_rounded)
    · 6
    SampleNote('Banka kartı numaranızı yazmayın; istenmez.')
_TopUpSheet(card):
  _amounts = [5000, 10000, 20000, 50000]
  amount = _amount
  _SheetFrame(title 'Bakiye Yükle', error _error, saving _saving, action amount == null ? 'Tutar Seçin' : '${liraText(amount)} Yükle', onAction → amount == null ? null : _save):
    Text('Şu anki bakiyeniz ${liraText(card.balance)}.', _hintStyle)
    · 14
    Wrap(aralık 8, satır aralığı 8):
      her final value in _amounts için:
        AppChoiceChip(label '${value ~/ 100} ₺', selected amount == value && _custom.text.isEmpty, onSelected → if (!_saving) _pick(value);)
    · 14
    TextField(enabled !_saving, keyboardType number, etiket 'Başka tutar', örnek yazı '10 – 1000', suffixText '₺', kenar kenarlık yarıçap 14, onChanged → _onCustomChanged):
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
  ConstrainedBox(constraints minHeight 170 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0)) > AspectRatio(aspectRatio 1.7 / MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0)) > ClipRRect(yarıçap 18) > Stack(fit expand):
    Image.asset('assets/images/transit_card_bg.png', fit cover):
      errorBuilder: EmptyImageBox(renk primaryDark, iconColor white38)
    Padding(dolgu yatay 16 dikey 9) > Column(çapraz start):
      Row(çapraz start):
        Icon(directions_bus_filled_rounded, renk white, 28)
        · 9
        Expanded > Column(çapraz start):
          Text('Ulaşım Kartım', maxLines 1, overflow ellipsis, 17/w800 white)
          · 4
          _TrialBadge
        Icon(contactless_rounded, renk white, 28)
      Spacer
      Text(number, 17/w800 white harf aralığı 1)
      · 4
      Container(boy 1, en 175, renk white38)
      · 4
      Text('Bakiye', 12 white)
      Text(balanceLabel, maxLines 1, 19/w800 white)
_TrialBadge:
  Container(dolgu yatay 9 dikey 3, renk 0xFFADE5D5, yarıçap 14) > Text('Deneme kartı', 10/w700 0xFF07554C)
```
