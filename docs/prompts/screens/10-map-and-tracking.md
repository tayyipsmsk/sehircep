# Harita ve Talep Takibi – Yerleşim ve Ölçüler

Küme: [10-map-and-tracking.md](../modules/10-map-and-tracking.md)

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

## P-10.2 · `lib/screens/citizen/citizen_map.dart`

```text
_teal = primaryDark
CitizenMapScreen:
  Scaffold(zemin background):
    body: SafeArea > ListenableBuilder:
      all = _reports.value ?? <Report>[]
      visible = _visible(all)
      Column:
        _buildHeader(all)
        _reports.loading ise:
          LinearProgressIndicator(minHeight 3, renk primary, zemin softTint)
        _reports.error case final message? ise:
          ErrorBanner(message message, onRetry → _reports.retry)
        Expanded > _buildMap(visible)
        _MapNavigationBar(onHome → _goHome, onReport → requireSignIn(context, reason: SignInReason.report, permission: Permission.createRequests, action: () => _openPage(InfrastructureReportScreen())), onRequests → requireSignIn(context, reason: SignInReason.requests, action: () => _openPage(MyRequestsScreen())))
  _buildHeader(all):
    Padding(dolgu 8,4,16,12) > Column:
      Row:
        IconButton(ipucu 'Geri', icon arrow_back_rounded, onPressed → _goHome)
        Expanded > Text('Harita', maxLines 1, overflow ellipsis, 22/w800 ink)
      · 6
      Padding(dolgu sol 8) > Column:
        TextField(onChanged(value) → setState(() {_search = value; _selectedId = null;}), onSubmitted → final found = _visible(all); if (found.isEmpty) {_message('Aramanıza uyan bildirim bulunamadı.');} else {_positioned = true; _showAll(found);}):
          decoration: InputDecoration(örnek yazı 'Mahalle, sokak veya sorun ara', hintStyle 14 muted, isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
            prefixIcon: Icon(search_rounded, renk muted)
        · 10
        Row:
          her final stage in ReportStage.onMap için:
            Expanded > Padding(dolgu sağ stage == ReportStage.resolved ? 0 : 5) > _StatusFilter(stage stage, count all.where((r) => r.stage == stage).length, selected _enabled.contains(stage), onTap → setState(() {if (!_enabled.add(stage)) _enabled.remove(stage);}))
  _buildMap(visible):
    Stack:
      Positioned.fill > CityMap(center mapCenter, onReady → _mapReady = true; WidgetsBinding.instance.addPostFrameCallback((_) {if (mounted) _positionMap();});, onTap → setState(() => _selectedId = null), onMoved → _positioned = true):
        layers: 
          MarkerLayer:
            markers: 
              _userPoint case final point? ise:
                userMarker(point)
              her final report in visible için:
                report != selected ise:
                  _marker(report, selected false)
              selected != null ise:
                _marker(selected, selected true)
      selected case final report? ise:
        Positioned(left 0, right 0, bottom 0) > GestureDetector(onVerticalDragEnd(details) → if ((details.primaryVelocity ?? 0) > 100) {setState(() => _selectedId = null);}) > _ReportCard(report report, own report.ownerId == SessionStore.instance.user?.id, reacted CitizenFeedStore.instance.hasReacted(report), busy CitizenFeedStore.instance.isPending(report), onReact → _toggleReaction(report), onDirections → openDirections(context, report.location), onDetails → _openPage(MapReportDetailScreen(reportId: report.id, initial: report)), onClose → setState(() => _selectedId = null))
      değilse:
        Positioned(right 12, bottom 12) > Column:
          MapRoundButton(icon zoom_out_map_rounded, ipucu 'Tüm bildirimleri göster', onPressed → _showAll(visible))
          · 10
          MapRoundButton(icon my_location_rounded, ipucu 'Konumuma git', busy _locating, onPressed → _goToUser)
  _marker(report, selected):
    Marker(anahtar 'marker-${report.id}', point report.location, en 44, boy 44, hiza topCenter) > Semantics(button true, label '${report.stage.label}: ${report.title}') > GestureDetector(onTap → _select(report)) > MapPin(renk _stageColor(report.stage), size: selected ? 39 : 32)
_StatusFilter(stage, count, selected, onTap):
  Semantics(button true, selected selected, label '${stage.label}, $count bildirim') > Material(renk selected ? _stageColor(stage).withValues(alpha: .12) : card, biçim StadiumBorder kenar 1px selected ? _stageColor(stage) : cardBorder) > InkWell(onTap → onTap) > Container(boy 40, dolgu yatay 4) > FittedBox(fit scaleDown) > Row(mainAxisSize min):
    Icon(selected ? check_circle : circle, 16, renk selected ? _stageColor(stage) : cardBorder)
    · 4
    Text('${stage.label} ($count)', 12/selected ? w700 : w400 selected ? ink : muted)
_ReportCard(report, own, reacted, busy, onReact, onDirections, onDetails, onClose):
  resolved = report.isResolved
  count = report.countOf(report.reaction)
  buttonStyle = en az 0×44, dolgu yatay 6, ön renk _teal, kenar 1px cardBorder, biçim StadiumBorder
  Material(renk card, yükselti 10, shadowColor black26, yarıçap top 24) > Padding(dolgu 18,8,10,14) > Column(mainAxisSize min, çapraz start):
    Center > Container(en 40, boy 4, renk cardBorder, yarıçap 4)
    Row:
      ReportStatusChip(report.stage.label)
      own ise:
        · 8
        Text('Sizin bildiriminiz', 12.5 muted)
      Spacer
      IconButton(ipucu 'Kartı kapat', visualDensity VisualDensity.compact, icon close 20, onPressed → onClose)
    Padding(dolgu sağ 8) > Column(çapraz start):
      Text(report.title, 18/w800 ink)
      · 4
      Row:
        Icon(location_on_outlined, 16, renk muted)
        · 3
        Expanded > Text(report.address, 13 muted)
        Icon(resolved ? favorite : thumb_up_alt, 14, renk muted)
        · 4
        Text(resolved ? '$count beğeni' : '$count destekçi', 13 muted)
      · 14
      Row:
        !own || resolved ise:
          Expanded > OutlinedButton.icon(stil buttonStyle, icon resolved ? reacted ? favorite : favorite_border : reacted ? thumb_up_alt : thumb_up_alt_outlined 17 resolved ? 0xFFB83F43 : _teal, onPressed → busy ? null : onReact):
            label: FittedBox > Text(resolved ? reacted ? 'Beğenildi' : 'Beğen' : reacted ? 'Desteklendi' : 'Destekle')
          · 8
        Expanded > OutlinedButton.icon(stil buttonStyle, icon directions_outlined 17, onPressed → onDirections):
          label: FittedBox > Text('Yol Tarifi')
        · 8
        Expanded > FilledButton(stil zemin _teal, en az 0×44, dolgu yatay 6, biçim StadiumBorder, onPressed → onDetails) > FittedBox > Text(resolved ? 'Çözümü Gör' : 'Detaylar')
_MapNavigationBar(onHome, onReport, onRequests, onProfile):
  Container(renk white, dolgu 4,4,4,6) > Row:
    _NavItem(icon home_outlined, label 'Ana sayfa', onTap → onHome)
    _NavItem(icon map_rounded, label 'Harita', selected true)
    Expanded > Column(mainAxisSize min):
      Semantics(button true, label 'Arıza Bildir') > Material(renk _teal, biçim CircleBorder) > InkWell(onTap → onReport) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
      · 3
      Text('Arıza Bildir', 10)
    _NavItem(icon format_list_bulleted_rounded, label 'İşlemlerim', onTap → onRequests)
    _NavItem(icon person_outline_rounded, label 'Profil', onTap → onProfile)
_NavItem(icon, label, onTap, selected = false):
  Expanded > InkWell(yarıçap 14, onTap → onTap) > Container(dolgu yatay 2 dikey 7, renk selected ? _teal : transparent, yarıçap 14) > Column(mainAxisSize min):
    Icon(icon, renk selected ? white : black87, 24)
    · 3
    Text(label, maxLines 1, overflow ellipsis, 10 selected ? white : black87)
```

## P-10.2 · `lib/widgets/report_status_chip.dart`

```text
ReportStatusChip(status):
  color = reportStatusColor(status)
  Container(dolgu yatay 9 dikey 4, renk color.withValues(alpha: .12), yarıçap 20) > Text(status, 11.5/w700 color)
```

## P-10.3 · `lib/screens/citizen/map_report_detail.dart`

```text
_teal = primaryDark
_cancelColor = 0xFFB3261E
MapReportDetailScreen(reportId, initial):
  _cancel penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, title 'Bildirim iptal edilsin mi?', content 'Bildiriminiz haritadan ve belediyenin listesinden kalkar, İşlemlerim ekranında iptal edilmiş olarak kalır. Bu işlem geri alınamaz.'):
      actions: 
        TextButton(onPressed → Navigator.pop(context, false)) > Text('Vazgeç')
        FilledButton(stil zemin _cancelColor, onPressed → Navigator.pop(context, true)) > Text('İptal Et')
  ListenableBuilder:
    settled = !_live.loading && _live.error == null
    report = settled ? _live.value : _live.value ?? initial
    Scaffold(zemin background):
      appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
        title: Text(report?.isResolved ?? false ? 'Çözüm Detayı' : 'Bildirim Detayı', maxLines 1, overflow ellipsis, w800 ink)
      body: SafeArea > Center > ConstrainedBox(constraints maxWidth 600):
        report != null ise:
          _buildReport(report)
        değilse:
          settled ise:
            EmptyStateView(icon search_off_rounded, title 'Bildirim bulunamadı', message 'Bu bildirim kaldırılmış olabilir.')
          değilse:
            _live.error != null ise:
              ErrorRetryView(message _live.error!, onRetry → _live.retry)
            değilse:
              LoadingView(message 'Bildirim yükleniyor…')
  _buildReport(report):
    own = report.ownerId == SessionStore.instance.user?.id
    resolved = report.isResolved
    details =
      (category_outlined, 'Kategori', report.category)
      (event_outlined, 'Oluşturulma', fullDate(report.createdAt))
      report.completedAt case final date? ise:
        (event_available_outlined, 'Çözülme', fullDate(date))
      report.previousReportTitle case final title? ise:
        (history_rounded, 'Önceki bildirim', title)
    Column:
      _live.error case final message? ise:
        ErrorBanner(message message, onRetry → _live.retry)
      Expanded > ListView(dolgu 20,4,20,24):
        resolved ise:
          Row:
            Expanded > ReportPhotoView(reportId report.id, kind ReportPhotoKind.before, available report.hasPhoto, label 'Öncesi', boy 200)
            · 10
            Expanded > ReportPhotoView(reportId report.id, kind ReportPhotoKind.after, available report.hasAfterPhoto, label 'Sonrası', status report.status, boy 200)
        değilse:
          ReportPhotoView(reportId report.id, kind ReportPhotoKind.before, available report.hasPhoto, label 'Bildirim fotoğrafı', boy 190)
        · 18
        Align(hiza centerLeft) > ReportStatusChip(report.statusLabel(own: own))
        · 8
        Text(report.title, 23/w800 ink satır 1.15)
        · 6
        Row:
          Icon(location_on_outlined, 18, renk muted)
          · 4
          Expanded > Text(report.address, 14/w600 muted)
        · 14
        MapPreview(point report.location, boy 130)
        · 12
        _Card(dolgu yatay 14 dikey 4) > Column:
          her final (index, (icon, label, value)) in details.indexed için:
            index > 0 ise:
              Divider(boy 1, renk cardBorder)
            _DetailRow(icon icon, label label, value value)
        resolved ise:
          · 12
          _NoteCard(resolved true, note report.resolutionNote)
        !resolved || report.note.isNotEmpty ise:
          · 12
          _NoteCard(resolved false, note report.note)
        · 24
        Text('Süreç Takibi', 18/w800 ink)
        · 14
        _Timeline(stage report.stage.index + 1, cancelledLabel !report.isCancelled ? yok : own ? 'Bildirimi siz iptal ettiniz' : 'Bildirimi yapan kişi iptal etti', reviewLabel switch report.status { OperationStatus.assigned: 'Saha ekibine atandı'; OperationStatus.inProgress: 'Saha ekibi çalışıyor'; OperationStatus.awaitingApproval: 'Çalışma bitti, birim onayı bekleniyor'; _: 'İlgili birim inceledi' }, receivedLabel '${fullDate(report.createdAt)} tarihinde kaydedildi')
        own && report.canCancel ise:
          · 12
          Center > TextButton.icon(stil ön renk _cancelColor, icon cancel_outlined 19, label 'Bildirimi İptal Et', onPressed → _cancelling ? null : () => requireSignIn(context, reason: SignInReason.report, permission: Permission.createRequests, action: () => _cancel(report)))
          Text('Ekip görevlendirilene kadar iptal edebilirsiniz.', textAlign center, 12.5 muted)
      !report.isCancelled && (!own || resolved) ise:
        _buildActions(report)
  _buildActions(report):
    feed = CitizenFeedStore.instance
    reacted = feed.hasReacted(report)
    resolved = report.isResolved
    count = report.countOf(report.reaction)
    label = resolved ? reacted ? 'Beğenildi' : 'Beğen' : reacted ? 'Desteklendi' : 'Destekle'
    Container(en double.infinity, dolgu 20,12,20,8, renk card, kenar Border(top: 1px cardBorder)) > Column(mainAxisSize min):
      Row:
        Expanded > FilledButton.icon(stil zemin _teal, en az 0×48, biçim StadiumBorder, dolgu yatay 8, icon resolved ? reacted ? favorite : favorite_border : reacted ? thumb_up_alt : thumb_up_alt_outlined 19, onPressed → feed.isPending(report) ? null : () => _toggle(report)):
          label: FittedBox > Text('$label ($count)')
        · 10
        Expanded > OutlinedButton.icon(stil en az 0×48, biçim StadiumBorder, ön renk _teal, kenar 1px _teal, icon directions_outlined 19, onPressed → openDirections(context, report.location)):
          label: FittedBox > Text('Yol Tarifi')
      resolved ise:
        TextButton(stil ön renk muted, visualDensity VisualDensity.compact, onPressed → _reportAgain(report)) > Text('Sorun devam ediyorsa bildir', decoration underline)
_Card(child, padding = 16):
  Container(en double.infinity, dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
_DetailRow(icon, label, value):
  Padding(dolgu dikey 11) > Row:
    Icon(icon, 20, renk _teal)
    · 12
    Text(label, 13 muted)
    · 12
    Expanded > Text(value, textAlign right, 13.5/w700 ink)
_NoteCard(resolved, note):
  hasNote = note.isNotEmpty
  _Card > Column(çapraz start):
    Row:
      Icon(resolved ? engineering_outlined : notes_rounded, 20, renk _teal)
      · 8
      Expanded > Text(resolved ? 'Ekip Çözüm Notu' : 'Vatandaş Açıklaması', 15/w800 _teal)
    · 8
    Text(hasNote ? note : resolved ? 'Çözüm notu eklenmemiş.' : 'Açıklama eklenmemiş.', hasNote ? ink : muted satır 1.4)
_Timeline(stage, reviewLabel, receivedLabel, cancelledLabel):
  cancelled = cancelledLabel
  steps =
    ('Bildirim Alındı', receivedLabel)
    cancelled != null ise:
      ('İptal Edildi', cancelled)
    değilse:
      ('İnceleniyor', stage >= 2 ? reviewLabel : 'Bekleniyor')
      ('Çözüldü', stage >= 3 ? 'Sorun giderildi' : 'Bekleniyor')
  _Card(dolgu 14,16,14,2) > Column:
    her var i = 0; i < steps.length; i++ için:
      _TimelineStep(title steps[i].$1, subtitle steps[i].$2, done i < stage, current stage == 2 && i == 1, cancelled cancelled != null && i == 1, last i == steps.length - 1, lineDone i + 1 < stage)
_TimelineStep(title, subtitle, done, current, cancelled, last, lineDone):
  color = cancelled ? muted : done ? current ? reportStatusColor('İnceleniyor') : _teal : cardBorder
  IntrinsicHeight > Row(çapraz start):
    SizedBox(en 26) > Column:
      CircleAvatar(radius 12, zemin color) > Icon(cancelled ? close : done && !current ? check : circle, renk white, done && !current ? 15 : 8)
      !last ise:
        Expanded > Container(en 2, dış boşluk dikey 3, renk lineDone ? _teal : cardBorder)
    · 12
    Expanded > Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 14.5/w800 done ? ink : muted)
      · 2
      Text(subtitle, 12.5 muted)
```

## P-10.3 · `lib/widgets/report_photo_view.dart`

```text
ReportPhotoView(reportId, kind, available, label, height, status, emptyText = 'Fotoğraf eklenmemiş'):
  ClipRRect(yarıçap 18) > Container(boy height, en double.infinity, renk 0xFFDCE8E6) > Stack(fit expand):
    _photo == null ise:
      _message(image_outlined, emptyText)
    değilse:
      FutureBuilder(future _photo):
        snapshot.connectionState != ConnectionState.done ise:
          Center > SizedBox.square(dimension 26) > CircularProgressIndicator(strokeWidth 3)
        snapshot.hasError ise:
          InkWell(onTap → setState(_load)) > _message(refresh_rounded, 'Fotoğraf yüklenemedi.\nTekrar denemek için dokunun.')
        bytes = snapshot.data
        bytes == null ise:
          _message(image_outlined, emptyText)
        Semantics(image true, button true, label '${label}, büyütmek için dokunun') > GestureDetector(onTap → showPhotoFullScreen(context, bytes)) > Image.memory(bytes, fit cover, gaplessPlayback true)
    Positioned(left 10, top 10) > IgnorePointer > Container(dolgu yatay 10 dikey 5, renk kind == ReportPhotoKind.after ? reportStatusColor('Çözüldü') : 0xFF526563, yarıçap 16) > Text(label, 11/w600 white)
  _message(icon, text):
    Center > Padding(dolgu yatay 10) > Column(mainAxisSize min):
      Icon(icon, renk primaryDark, 36)
      · 6
      Text(text, textAlign center, 12 muted)
```

## P-10.4 · `lib/screens/citizen/my_requests_screen.dart`

```text
_teal = primaryDark
MyRequestsScreen(initialTab = 0):
  DefaultTabController(length 2, initialIndex initialTab) > Scaffold(zemin background):
    appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      title: Text('İşlemlerim', w800 ink)
      bottom: PreferredSize(preferredSize boy 58) > Container(boy 46, dış boşluk 20,0,20,12, dolgu 4, renk card, yarıçap 16, kenar 1px cardBorder) > TabBar(indicatorSize TabBarIndicatorSize.tab, dividerColor transparent, indicator renk _teal, yarıçap 12, labelColor white, unselectedLabelColor ink, labelStyle 13/w700):
        tabs: 
          Tab(text 'Arıza Bildirimleri')
          Tab(text 'Vefat Bildirimleri')
    body: TabBarView:
      _reports case final reports? ise:
        ListenableBuilder:
          _buildReports(reports)
      değilse:
        SizedBox.shrink
      _notices case final notices? ise:
        ListenableBuilder:
          _buildNotices(notices)
      değilse:
        SizedBox.shrink
    bottomNavigationBar: SafeArea(top false) > Container(renk white, dolgu 4,4,4,6) > Row:
      _MyRequestsNavItem(icon home_outlined, label 'Ana sayfa', onTap → Navigator.pushAndRemoveUntil(sayfa(CitizenHomeScreen()), (route) => false))
      _MyRequestsNavItem(icon map_outlined, label 'Harita', onTap → _push(CitizenMapScreen()))
      Expanded > Column(mainAxisSize min):
        Material(renk _teal, biçim CircleBorder) > InkWell(onTap → requireSignIn(context, reason: SignInReason.report, permission: Permission.createRequests, action: () => _push(InfrastructureReportScreen()))) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      _MyRequestsNavItem(icon format_list_bulleted_rounded, label 'İşlemlerim', selected true)
      _MyRequestsNavItem(icon person_outline_rounded, label 'Profil', onTap → final name = SessionStore.instance.user?.name ?? ''; _push(ProfileScreen(name: name, roleLabel: 'Vatandaş hesabı', initials: initialsOf(name)));)
  _pending(source, message):
    Center > SingleChildScrollView:
      source.error == null ise:
        LoadingView(message message)
      değilse:
        ErrorRetryView(message source.error!, onRetry → source.retry)
  _buildNotices(notices):
    all = notices.value
    all == null ise:
      _pending(notices, 'Bildirimleriniz yükleniyor…')
    ListView(dolgu 20,16,20,24):
      notices.error case final message? ise:
        ErrorBanner(message message, onRetry → notices.retry)
      her final notice in all için:
        _RequestListItem(icon volunteer_activism_outlined, title notice.name, subtitle 'Vefat bildirimi · ${shortDate(notice.createdAt)}', status notice.stage.label, onTap → _push(DeathNoticeDetailScreen(noticeId: notice.id, initial: notice)))
      all.isEmpty ise:
        EmptyStateView(icon volunteer_activism_outlined, title 'Henüz vefat bildiriminiz yok', message 'Cenaze hizmetleri menüsünden vefat bildirimi yapabilirsiniz.')
  _buildReports(reports):
    all = reports.value
    all == null ise:
      _pending(reports, 'Bildirimleriniz yükleniyor…')
    shown =
      her final report in all için:
        _filter == null || report.stage == _filter ise:
          report
    ListView(dolgu 20,4,20,24):
      SingleChildScrollView(scrollDirection horizontal) > Row:
        her final filter in [null, ...ReportStage.values] için:
          Padding(dolgu sağ 8) > ChoiceChip(label filter?.label ?? 'Tümü', selected _filter == filter, showCheckmark false, selectedColor _teal, zemin card, kenar 1px _filter == filter ? _teal : cardBorder, labelStyle 13/w600 _filter == filter ? white : ink, biçim StadiumBorder, onSelected → setState(() => _filter = filter))
      · 14
      reports.error case final message? ise:
        ErrorBanner(message message, onRetry → reports.retry)
      her final report in shown için:
        _RequestListItem(icon reportCategoryIcon(report.categoryId), title report.title, subtitle '${report.address} · ${shortDate(report.createdAt)}', status report.statusLabel(own: true), onTap → _push(MapReportDetailScreen(reportId: report.id, initial: report)))
      all.isEmpty ise:
        EmptyStateView(icon inbox_outlined, title 'Henüz bildiriminiz yok', message 'Çevrenizdeki bir sorunu aşağıdaki Arıza Bildir düğmesiyle belediyeye iletebilirsiniz.')
      değilse:
        shown.isEmpty ise:
          EmptyStateView(icon inbox_outlined, title 'Bu durumda bildiriminiz yok', message 'Farklı bir durum seçebilirsiniz.')
_MyRequestsNavItem(icon, label, onTap, selected = false):
  Expanded > InkWell(yarıçap 14, onTap → onTap) > Container(dolgu yatay 2 dikey 7, renk selected ? _teal : transparent, yarıçap 14) > Column(mainAxisSize min):
    Icon(icon, renk selected ? white : black87, 24)
    · 3
    Text(label, maxLines 1, overflow ellipsis, 10 selected ? white : black87)
_RequestListItem(icon, title, subtitle, status, onTap):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, onTap → onTap) > Padding(dolgu 14) > Row:
    Container(en 44, boy 44, renk softTint, yarıçap 13) > Icon(icon, renk _teal, 23)
    · 12
    Expanded > Column(çapraz start):
      Text(title, 14.5/w800 ink)
      · 3
      Text(subtitle, 12.5 muted)
      · 8
      ReportStatusChip(status)
    · 4
    Icon(chevron_right_rounded, renk muted)
```
