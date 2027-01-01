# Harita ve Talep Takibi – Yerleşim ve Ölçüler

Küme: [10-map-and-tracking.md](../modules/10-map-and-tracking.md)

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

## P-10.2 · `lib/screens/citizen/citizen_map.dart`

```text
teal = primaryDark
CitizenMapScreen:
  Scaffold(zemin background):
    gövde: SafeArea > ListenableBuilder:
      all = reports verisi, yoksa boş liste
      visible = visible(all)
      Column:
        buildHeader(all)
        reports.loading ise:
          LinearProgressIndicator(en az boy 3, renk primary, zemin softTint)
        reports hatası var (message) ise:
          ErrorBanner(ileti message, onRetry → reports.retry)
        Expanded > buildMap(visible)
        MapNavigationBar(onHome → goHome, onReport → requireSignIn(reason report, permission createRequests, action openPage(InfrastructureReportScreen)), onRequests → requireSignIn(reason requests, action openPage(MyRequestsScreen)), onProfile → requireSignIn(reason profile, action name = SessionStore.user.name; openPage(ProfileScreen(name, roleLabel 'Vatandaş hesabı', initials initialsOf(name)))))
  buildHeader(all):
    Padding(dolgu 8,4,16,12) > Column:
      Row:
        IconButton(ipucu 'Geri', simge arrow_back_rounded, basınca → goHome)
        Expanded > Text('Harita', en çok satır 1, taşma ellipsis, 22/w800 ink)
      · 6
      Padding(dolgu sol 8) > Column:
        TextField(değişince (value) → search: value; selectedId boşalır, klavyeden onaylanınca → found = visible(all); found boşsa message('Aramanıza uyan bildirim bulunamadı.'), değilse positioned: true; showAll(found)):
          süs: InputDecoration(örnek yazı 'Mahalle, sokak veya sorun ara', hintStyle 14 muted, isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
            ön simge: Icon(search_rounded, renk muted)
        · 10
        Row:
          onMap içindeki her stage için:
            Expanded > Padding(dolgu sağ (stage = resolved ise 0, değilse 5)) > StatusFilter(stage, sayı all içinde aynı stage olanlar sayısı, seçili enabled içinde stage var, dokununca → enabled + stage değilse enabled.remove(stage))
  buildMap(visible):
    Stack:
      Positioned.fill > CityMap(center mapCenter, onReady → mapReady: true; WidgetsBinding.addPostFrameCallback(mounted ise positionMap), dokununca → selectedId boşalır, onMoved → positioned: true):
        layers: 
          MarkerLayer:
            markers: 
              userPoint var (point) ise:
                userMarker(point)
              visible içindeki her report için:
                report ≠ selected ise:
                  marker(report, seçili false)
              selected varsa:
                marker(selected, seçili true)
      selected var (report) ise:
        Positioned(sol 0, sağ 0, alt 0) > GestureDetector(onVerticalDragEnd (details) → ((details.primaryVelocity, yoksa 0)) > 100 ise selectedId boşalır) > ReportCard(report, own report.ownerId = SessionStore.user.id, reacted CitizenFeedStore.hasReacted(report), meşgul CitizenFeedStore.isPending(report), onReact → toggleReaction(report), onDirections → openDirections(report.location), onDetails → openPage(MapReportDetailScreen(reportId report.id, initial report)), onClose → selectedId boşalır)
      değilse:
        Positioned(sağ 12, alt 12) > Column:
          MapRoundButton(simge zoom_out_map_rounded, ipucu 'Tüm bildirimleri göster', basınca → showAll(visible))
          · 10
          MapRoundButton(simge my_location_rounded, ipucu 'Konumuma git', meşgul locating, basınca → goToUser)
  marker(report, selected):
    Marker(anahtar 'marker-{report.id}', point report.location, en 44, boy 44, hiza topCenter) > Semantics(button true, okunan ad '{report.stage.label}: {report.title}') > GestureDetector(dokununca → select(report)) > MapPin(renk stageColor(report.stage), boyut (selected ise 39, değilse 32))
StatusFilter(stage, count, selected, onTap):
  Semantics(button true, seçili selected, okunan ad '{stage.label}, {count} bildirim') > Material(renk (selected ise stageColor(stage) %12, değilse card), biçim StadiumBorder kenar 1px (selected ise stageColor(stage), değilse cardBorder)) > InkWell(dokununca → onTap) > Container(boy 40, dolgu yatay 4) > FittedBox(sığdırma scaleDown) > Row(ana boyut min):
    Icon((selected ise check_circle, değilse circle), 16, renk (selected ise stageColor(stage), değilse cardBorder))
    · 4
    Text('{stage.label} ({count})', 12/(selected ise w700, değilse w400) (selected ise ink, değilse muted))
ReportCard(report, own, reacted, busy, onReact, onDirections, onDetails, onClose):
  resolved = report.isResolved
  count = report.countOf(report.reaction)
  buttonStyle = en az 0×44, dolgu yatay 6, ön renk teal, kenar 1px cardBorder, biçim StadiumBorder
  Material(renk card, yükselti 10, shadowColor black26, yarıçap top 24) > Padding(dolgu 18,8,10,14) > Column(ana boyut min, çapraz start):
    Center > Container(en 40, boy 4, renk cardBorder, yarıçap 4)
    Row:
      ReportStatusChip(report.stage.label)
      own ise:
        · 8
        Text('Sizin bildiriminiz', 12.5 muted)
      Spacer
      IconButton(ipucu 'Kartı kapat', visualDensity VisualDensity.compact, simge close 20, basınca → onClose)
    Padding(dolgu sağ 8) > Column(çapraz start):
      Text(report.title, 18/w800 ink)
      · 4
      Row:
        Icon(location_on_outlined, 16, renk muted)
        · 3
        Expanded > Text(report.address, 13 muted)
        Icon((resolved ise favorite, değilse thumb_up_alt), 14, renk muted)
        · 4
        Text((resolved ise '{count} beğeni', değilse '{count} destekçi'), 13 muted)
      · 14
      Row:
        own değil ya da resolved ise:
          Expanded > OutlinedButton.icon(stil buttonStyle, simge (resolved ise (reacted ise favorite, değilse favorite_border), değilse (reacted ise thumb_up_alt, değilse thumb_up_alt_outlined)) 17 (resolved ise 0xFFB83F43, değilse teal), basınca → busy ise yok, değilse onReact):
            yazı: FittedBox > Text((resolved ise (reacted ise 'Beğenildi', değilse 'Beğen'), değilse (reacted ise 'Desteklendi', değilse 'Destekle')))
          · 8
        Expanded > OutlinedButton.icon(stil buttonStyle, simge directions_outlined 17, basınca → onDirections):
          yazı: FittedBox > Text('Yol Tarifi')
        · 8
        Expanded > FilledButton(stil zemin teal, en az 0×44, dolgu yatay 6, biçim StadiumBorder, basınca → onDetails) > FittedBox > Text((resolved ise 'Çözümü Gör', değilse 'Detaylar'))
MapNavigationBar(onHome, onReport, onRequests, onProfile):
  Container(renk white, dolgu 4,4,4,6) > Row:
    NavItem(simge home_outlined, yazı 'Ana sayfa', dokununca → onHome)
    NavItem(simge map_rounded, yazı 'Harita', seçili true)
    Expanded > Column(ana boyut min):
      Semantics(button true, okunan ad 'Arıza Bildir') > Material(renk teal, biçim CircleBorder) > InkWell(dokununca → onReport) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
      · 3
      Text('Arıza Bildir', 10)
    NavItem(simge format_list_bulleted_rounded, yazı 'İşlemlerim', dokununca → onRequests)
    NavItem(simge person_outline_rounded, yazı 'Profil', dokununca → onProfile)
NavItem(icon, label, onTap, selected (varsayılan false)):
  Expanded > InkWell(yarıçap 14, dokununca → onTap) > Container(dolgu yatay 2 dikey 7, renk (selected ise teal, değilse transparent), yarıçap 14) > Column(ana boyut min):
    Icon(icon, renk (selected ise white, değilse black87), 24)
    · 3
    Text(label, en çok satır 1, taşma ellipsis, 10 (selected ise white, değilse black87))
```

## P-10.2 · `lib/widgets/report_status_chip.dart`

```text
ReportStatusChip(status):
  color = reportStatusColor(status)
  Container(dolgu yatay 9 dikey 4, renk color %12, yarıçap 20) > Text(status, 11.5/w700 color)
```

## P-10.3 · `lib/screens/citizen/map_report_detail.dart`

```text
teal = primaryDark
cancelColor = 0xFFB3261E
MapReportDetailScreen(reportId, initial):
  cancel penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, başlık 'Bildirim iptal edilsin mi?', içerik 'Bildiriminiz haritadan ve belediyenin listesinden kalkar, İşlemlerim ekranında iptal edilmiş olarak kalır. Bu işlem geri alınamaz.'):
      düğmeler: 
        TextButton(basınca → kapanır (sonuç false)) > Text('Vazgeç')
        FilledButton(stil zemin cancelColor, basınca → kapanır (sonuç true)) > Text('İptal Et')
  ListenableBuilder:
    settled = live.loading değil ve live hatası yok
    report = settled ise live verisi, değilse (live verisi, yoksa initial)
    Scaffold(zemin background):
      üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
        başlık: Text((report.isResolved ise 'Çözüm Detayı', değilse 'Bildirim Detayı'), en çok satır 1, taşma ellipsis, w800 ink)
      gövde: SafeArea > Center > ConstrainedBox(sınır maxWidth 600):
        report varsa:
          buildReport(report)
        değilse:
          settled ise:
            EmptyStateView(simge search_off_rounded, başlık 'Bildirim bulunamadı', ileti 'Bu bildirim kaldırılmış olabilir.')
          değilse:
            live hatası varsa:
              ErrorRetryView(ileti live hatası, onRetry → live.retry)
            değilse:
              LoadingView(ileti 'Bildirim yükleniyor…')
  buildReport(report):
    own = report.ownerId = SessionStore.user.id
    resolved = report.isResolved
    details:
      (category_outlined, 'Kategori', report.category)
      (event_outlined, 'Oluşturulma', fullDate(report.createdAt))
      report.completedAt var (date) ise:
        (event_available_outlined, 'Çözülme', fullDate(date))
      report.previousReportTitle var (title) ise:
        (history_rounded, 'Önceki bildirim', title)
    Column:
      live hatası var (message) ise:
        ErrorBanner(ileti message, onRetry → live.retry)
      Expanded > ListView(dolgu 20,4,20,24):
        resolved ise:
          Row:
            Expanded > ReportPhotoView(reportId report.id, kind before, available report.hasPhoto, yazı 'Öncesi', boy 200)
            · 10
            Expanded > ReportPhotoView(reportId report.id, kind after, available report.hasAfterPhoto, yazı 'Sonrası', status report.status, boy 200)
        değilse:
          ReportPhotoView(reportId report.id, kind before, available report.hasPhoto, yazı 'Bildirim fotoğrafı', boy 190)
        · 18
        Align(hiza centerLeft) > ReportStatusChip(report.statusLabel(own))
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
        Card(dolgu yatay 14 dikey 4) > Column:
          details içindeki her (icon, label, value) için (sırası index):
            index > 0 ise:
              Divider(boy 1, renk cardBorder)
            DetailRow(simge icon, yazı label, değer value)
        resolved ise:
          · 12
          NoteCard(resolved true, note report.resolutionNote)
        resolved değil ya da report.note doluysa:
          · 12
          NoteCard(resolved false, note report.note)
        · 24
        Text('Süreç Takibi', 18/w800 ink)
        · 14
        Timeline(stage report.stage.index + 1, cancelledLabel (report.isCancelled değilse yok, değilse (own ise 'Bildirimi siz iptal ettiniz', değilse 'Bildirimi yapan kişi iptal etti')), reviewLabel (report.status: assigned → 'Saha ekibine atandı'; inProgress → 'Saha ekibi çalışıyor'; awaitingApproval → 'Çalışma bitti, birim onayı bekleniyor'; diğer → 'İlgili birim inceledi'), receivedLabel '{fullDate(report.createdAt)} tarihinde kaydedildi')
        own ve report.canCancel ise:
          · 12
          Center > TextButton.icon(stil ön renk cancelColor, simge cancel_outlined 19, yazı 'Bildirimi İptal Et', basınca → cancelling ise yok, değilse requireSignIn(reason report, permission createRequests, action cancel(report)))
          Text('Ekip görevlendirilene kadar iptal edebilirsiniz.', yazı hizası center, 12.5 muted)
      report.isCancelled değil ve (own değil ya da resolved) ise:
        buildActions(report)
  buildActions(report):
    feed = CitizenFeedStore
    reacted = feed.hasReacted(report)
    resolved = report.isResolved
    count = report.countOf(report.reaction)
    label = resolved ise (reacted ise 'Beğenildi', değilse 'Beğen'), değilse (reacted ise 'Desteklendi', değilse 'Destekle')
    Container(en sonsuz, dolgu 20,12,20,8, renk card, kenar Border(üst 1px cardBorder)) > Column(ana boyut min):
      Row:
        Expanded > FilledButton.icon(stil zemin teal, en az 0×48, biçim StadiumBorder, dolgu yatay 8, simge (resolved ise (reacted ise favorite, değilse favorite_border), değilse (reacted ise thumb_up_alt, değilse thumb_up_alt_outlined)) 19, basınca → feed.isPending(report) ise yok, değilse toggle(report)):
          yazı: FittedBox > Text('{label} ({count})')
        · 10
        Expanded > OutlinedButton.icon(stil en az 0×48, biçim StadiumBorder, ön renk teal, kenar 1px teal, simge directions_outlined 19, basınca → openDirections(report.location)):
          yazı: FittedBox > Text('Yol Tarifi')
      resolved ise:
        TextButton(stil ön renk muted, visualDensity VisualDensity.compact, basınca → reportAgain(report)) > Text('Sorun devam ediyorsa bildir', decoration underline)
Card(child, padding (varsayılan 16)):
  Container(en sonsuz, dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
DetailRow(icon, label, value):
  Padding(dolgu dikey 11) > Row:
    Icon(icon, 20, renk teal)
    · 12
    Text(label, 13 muted)
    · 12
    Expanded > Text(value, yazı hizası right, 13.5/w700 ink)
NoteCard(resolved, note):
  hasNote = note dolu
  Card > Column(çapraz start):
    Row:
      Icon((resolved ise engineering_outlined, değilse notes_rounded), 20, renk teal)
      · 8
      Expanded > Text((resolved ise 'Ekip Çözüm Notu', değilse 'Vatandaş Açıklaması'), 15/w800 teal)
    · 8
    Text((hasNote ise note, değilse (resolved ise 'Çözüm notu eklenmemiş.', değilse 'Açıklama eklenmemiş.')), (hasNote ise ink, değilse muted) satır 1.4)
Timeline(stage, reviewLabel, receivedLabel, cancelledLabel):
  cancelled = cancelledLabel
  steps:
    ('Bildirim Alındı', receivedLabel)
    cancelled varsa:
      ('İptal Edildi', cancelled)
    değilse:
      ('İnceleniyor', (stage ≥ 2 ise reviewLabel, değilse 'Bekleniyor'))
      ('Çözüldü', (stage ≥ 3 ise 'Sorun giderildi', değilse 'Bekleniyor'))
  Card(dolgu 14,16,14,2) > Column:
    i, 0 ile steps sayısı arasında (steps sayısı hariç), her değer için:
      TimelineStep(başlık steps (i. sıradaki) (1. değer), alt yazı steps (i. sıradaki) (2. değer), done i < stage, current stage = 2 ve i = 1, cancelled cancelled var ve i = 1, last i = steps sayısı - 1, lineDone i + 1 < stage)
TimelineStep(title, subtitle, done, current, cancelled, last, lineDone):
  color = cancelled ise muted, değilse (done ise (current ise reportStatusColor('İnceleniyor'), değilse teal), değilse cardBorder)
  IntrinsicHeight > Row(çapraz start):
    SizedBox(en 26) > Column:
      CircleAvatar(yarıçap 12, zemin color) > Icon((cancelled ise close, değilse (done ve current değilse check, değilse circle)), renk white, (done ve current değilse 15, değilse 8))
      last değilse:
        Expanded > Container(en 2, dış boşluk dikey 3, renk (lineDone ise teal, değilse cardBorder))
    · 12
    Expanded > Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 14.5/w800 (done ise ink, değilse muted))
      · 2
      Text(subtitle, 12.5 muted)
```

## P-10.3 · `lib/widgets/report_photo_view.dart`

```text
ReportPhotoView(reportId, kind, available, label, height, status, emptyText (varsayılan 'Fotoğraf eklenmemiş')):
  ClipRRect(yarıçap 18) > Container(boy height, en sonsuz, renk 0xFFDCE8E6) > Stack(sığdırma expand):
    photo yoksa:
      message(image_outlined, emptyText)
    değilse:
      FutureBuilder(future photo):
        snapshot.connectionState ≠ ConnectionState.done ise:
          Center > SizedBox.square(dimension 26) > CircularProgressIndicator(çizgi kalınlığı 3)
        snapshot.hasError ise:
          InkWell(dokununca → load) > message(refresh_rounded, 'Fotoğraf yüklenemedi.\nTekrar denemek için dokunun.')
        bytes = snapshot.data
        bytes yoksa:
          message(image_outlined, emptyText)
        Semantics(görsel true, button true, okunan ad '{label}, büyütmek için dokunun') > GestureDetector(dokununca → showPhotoFullScreen(bytes)) > Image.memory(bytes, sığdırma cover, gaplessPlayback true)
    Positioned(sol 10, üst 10) > IgnorePointer > Container(dolgu yatay 10 dikey 5, renk (kind = after ise reportStatusColor('Çözüldü'), değilse 0xFF526563), yarıçap 16) > Text(label, 11/w600 white)
  message(icon, text):
    Center > Padding(dolgu yatay 10) > Column(ana boyut min):
      Icon(icon, renk primaryDark, 36)
      · 6
      Text(text, yazı hizası center, 12 muted)
```

## P-10.4 · `lib/screens/citizen/my_requests_screen.dart`

```text
teal = primaryDark
MyRequestsScreen(initialTab (varsayılan 0)):
  DefaultTabController(length 2, initialIndex initialTab) > Scaffold(zemin background):
    üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      başlık: Text('İşlemlerim', w800 ink)
      alt: PreferredSize(preferredSize boy 58) > Container(boy 46, dış boşluk 20,0,20,12, dolgu 4, renk card, yarıçap 16, kenar 1px cardBorder) > TabBar(indicatorSize TabBarIndicatorSize.tab, dividerColor transparent, indicator renk teal, yarıçap 12, labelColor white, unselectedLabelColor ink, labelStyle 13/w700):
        tabs: 
          Tab(yazı 'Arıza Bildirimleri')
          Tab(yazı 'Vefat Bildirimleri')
    gövde: TabBarView:
      reports varsa:
        ListenableBuilder:
          buildReports(reports)
      değilse:
        boş (yer kaplamaz)
      notices varsa:
        ListenableBuilder:
          buildNotices(notices)
      değilse:
        boş (yer kaplamaz)
    alt çubuk: SafeArea(üst false) > Container(renk white, dolgu 4,4,4,6) > Row:
      MyRequestsNavItem(simge home_outlined, yazı 'Ana sayfa', dokununca → bütün ekranların yerine CitizenHomeScreen açılır)
      MyRequestsNavItem(simge map_outlined, yazı 'Harita', dokununca → push(CitizenMapScreen))
      Expanded > Column(ana boyut min):
        Material(renk teal, biçim CircleBorder) > InkWell(dokununca → requireSignIn(reason report, permission createRequests, action push(InfrastructureReportScreen))) > SizedBox(en 52, boy 52) > Icon(add_rounded, 34, renk white)
        · 3
        Text('Arıza Bildir', 10)
      MyRequestsNavItem(simge format_list_bulleted_rounded, yazı 'İşlemlerim', seçili true)
      MyRequestsNavItem(simge person_outline_rounded, yazı 'Profil', dokununca → name = SessionStore.user.name, yoksa ''; push(ProfileScreen(name, roleLabel 'Vatandaş hesabı', initials initialsOf(name))))
  pending(source, message):
    Center > SingleChildScrollView:
      source.error yoksa:
        LoadingView(ileti message)
      değilse:
        ErrorRetryView(ileti source.error, onRetry → source.retry)
  buildNotices(notices):
    all = notices verisi
    all yoksa:
      pending(notices, 'Bildirimleriniz yükleniyor…')
    ListView(dolgu 20,16,20,24):
      notices hatası var (message) ise:
        ErrorBanner(ileti message, onRetry → notices.retry)
      all içindeki her notice için:
        RequestListItem(simge volunteer_activism_outlined, başlık notice.name, alt yazı 'Vefat bildirimi · {shortDate(notice.createdAt)}', status notice.stage.label, dokununca → push(DeathNoticeDetailScreen(noticeId notice.id, initial notice)))
      all boşsa:
        EmptyStateView(simge volunteer_activism_outlined, başlık 'Henüz vefat bildiriminiz yok', ileti 'Cenaze hizmetleri menüsünden vefat bildirimi yapabilirsiniz.')
  buildReports(reports):
    all = reports verisi
    all yoksa:
      pending(reports, 'Bildirimleriniz yükleniyor…')
    shown:
      all içindeki her report için:
        filter yok ya da report.stage = filter ise:
          report
    ListView(dolgu 20,4,20,24):
      SingleChildScrollView(scrollDirection horizontal) > Row:
        [yok, bütün ReportStage değerleri] içindeki her filter için:
          Padding(dolgu sağ 8) > ChoiceChip(yazı (filter.label, yoksa 'Tümü'), seçili filter seçili, showCheckmark false, selectedColor teal, zemin card, kenar 1px (filter seçili ise teal, değilse cardBorder), labelStyle 13/w600 (filter seçili ise white, değilse ink), biçim StadiumBorder, seçilince → filter: filter)
      · 14
      reports hatası var (message) ise:
        ErrorBanner(ileti message, onRetry → reports.retry)
      shown içindeki her report için:
        RequestListItem(simge reportCategoryIcon(report.categoryId), başlık report.title, alt yazı '{report.address} · {shortDate(report.createdAt)}', status report.statusLabel(own true), dokununca → push(MapReportDetailScreen(reportId report.id, initial report)))
      all boşsa:
        EmptyStateView(simge inbox_outlined, başlık 'Henüz bildiriminiz yok', ileti 'Çevrenizdeki bir sorunu aşağıdaki Arıza Bildir düğmesiyle belediyeye iletebilirsiniz.')
      değilse:
        shown boşsa:
          EmptyStateView(simge inbox_outlined, başlık 'Bu durumda bildiriminiz yok', ileti 'Farklı bir durum seçebilirsiniz.')
MyRequestsNavItem(icon, label, onTap, selected (varsayılan false)):
  Expanded > InkWell(yarıçap 14, dokununca → onTap) > Container(dolgu yatay 2 dikey 7, renk (selected ise teal, değilse transparent), yarıçap 14) > Column(ana boyut min):
    Icon(icon, renk (selected ise white, değilse black87), 24)
    · 3
    Text(label, en çok satır 1, taşma ellipsis, 10 (selected ise white, değilse black87))
RequestListItem(icon, title, subtitle, status, onTap):
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 18 kenar 1px cardBorder) > InkWell(yarıçap 18, dokununca → onTap) > Padding(dolgu 14) > Row:
    Container(en 44, boy 44, renk softTint, yarıçap 13) > Icon(icon, renk teal, 23)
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
