# Talep Yönetimi – Yerleşim ve Ölçüler

Küme: [11-ticket-management.md](../modules/11-ticket-management.md)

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

## P-11.2 · `lib/screens/staff/staff_shell.dart`

```text
StaffShell(user, tabs):
  Scaffold(zemin background):
    gövde: SafeArea(alt false) > Column:
      StaffTopBar(user, onAccount → select(tabs sayısı - 1))
      TicketFeedStatus
      Expanded > IndexedStack(index):
        tabs içindeki her tab için:
          tab.builder(select)
    alt çubuk: SafeArea(üst false) > Container(renk card, dolgu 8,4,8,6) > Row:
      i, 0 ile tabs sayısı arasında (tabs sayısı hariç), her değer için:
        StaffNavItem(tab tabs (i. sıradaki), seçili i = index, dokununca → select(i))
TicketFeedStatus:
  store = OperationsStore
  ListenableBuilder:
    store.error var (message) ise:
      ErrorBanner(ileti message, onRetry → store.retry)
    store.loading değilse:
      boş (yer kaplamaz)
    LinearProgressIndicator(en az boy 3, renk primary, zemin softTint)
StaffTopBar(user, onAccount):
  Padding(dolgu 20,4,8,0) > Row:
    SmartCityLogo(boyut 32)
    · 8
    Expanded > LayoutBuilder:
      Row:
        ConstrainedBox(sınır maxWidth box.maxWidth × .6) > Text(appName, en çok satır 1, taşma ellipsis, 20/w800 SmartCityLogo.ink)
        · 8
        Flexible > RoleTitle(user.role)
    IconButton(ipucu 'Hesabım', basınca → onAccount):
      simge: UserAvatar(initials initialsOf(user.name), role user.role, userId user.id)
StaffNavItem(tab, selected, onTap):
  color = selected ise white, değilse black87
  Expanded > Semantics(seçili selected, button true) > InkWell(yarıçap 14, dokununca → onTap) > AnimatedContainer(süre 160 ms, dolgu yatay 2 dikey 7, renk (selected ise primaryDark, değilse transparent), yarıçap 14) > Column(ana boyut min):
    Badge(isLabelVisible tab.badge > 0, zemin 0xFFC44843, yazı '{tab.badge}') > Icon(tab.icon, renk color, 24)
    · 3
    Text(tab.label, en çok satır 1, taşma ellipsis, 10 color)
StaffGreeting(user, badge, showDate (varsayılan true)):
  now = şu an
  firstName = user.name (kırpılmış) (ilk sözcüğü)
  Row(çapraz start):
    Expanded > Column(çapraz start):
      FittedBox(sığdırma scaleDown, hiza centerLeft) > Text('{greetingFor(now)}, {firstName}', en çok satır 1, headlineMedium w800 ink)
      showDate ise:
        · 2
        Text(longDate(now), 14 muted)
    · 12
    badge
StaffInfoBadge(icon, title, subtitle):
  Container(dolgu 8,8,12,8, renk card, yarıçap 16, kenar 1px cardBorder) > Row(ana boyut min):
    Icon(icon, renk primaryDark, 24)
    · 8
    ConstrainedBox(sınır maxWidth 104) > Column(çapraz start, ana boyut min):
      Text(title, en çok satır 2, taşma ellipsis, 12.5/w800 ink satır 1.2)
      · 2
      Text(subtitle, en çok satır 1, taşma ellipsis, 11 muted)
StaffSectionHeading(title, action, onAction):
  Row:
    Expanded > Text(title, 19/w800 ink satır 1.2)
    action varsa:
      TextButton(stil ön renk primary, visualDensity VisualDensity.compact, dolgu yatay 6, yazı 13/w700, basınca → onAction) > Text(action)
RoleTitle(role):
  color = roleColor(role)
  Container(anahtar 'staff-role-title', dolgu 7,3,9,3, renk color %10, yarıçap 99) > Row(ana boyut min):
    Icon(roleIcon(role), 13, renk color)
    · 4
    Flexible > Text(role.label, en çok satır 1, taşma ellipsis, 11/w700 color)
StaffHighlightCard(icon, title, subtitle, tiles, compact (varsayılan false)):
  Container(dolgu (compact ise 14, değilse 16), yarıçap 20, geçiş LinearGradient(başlangıç topLeft, bitiş bottomRight, renkler [primaryDark, primary])) > Column(çapraz stretch):
    Row:
      Container(en 40, boy 40, renk white %16, yarıçap 12) > Icon(icon, renk white, 22)
      · 12
      Expanded > Column(çapraz start):
        Text(title, 17/w800 white)
        · 2
        Text(subtitle, 12.5 white %82)
    · (compact ise 10, değilse 14)
    Row:
      i, 0 ile tiles sayısı arasında (tiles sayısı hariç), her değer için:
        i > 0 ise:
          · 10
        Expanded > HighlightTile(tile tiles (i. sıradaki), sıkışık compact)
HighlightTile(tile, compact):
  Material(anahtar tile.key, renk white %13, yarıçap 14, clipBehavior antiAlias) > InkWell(dokununca → tile.onTap) > Padding(dolgu 12,(compact ise 8, değilse 10),6,(compact ise 8, değilse 10)) > Row:
    Expanded > Column(çapraz start):
      Text('{tile.count}', (compact ise 19, değilse 22)/w800 white satır 1.1)
      · 2
      Text(tile.label, en çok satır 1, taşma ellipsis, 12/w600 white %90)
    Icon(chevron_right_rounded, renk white %85, 20)
StaffStatusStrip(title, items, compact (varsayılan false)):
  Container(dolgu 14,(compact ise 10, değilse 12),14,(compact ise 8, değilse 10), renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz start):
    compact değilse:
      Row:
        Icon(insights_rounded, renk primaryDark, 18)
        · 6
        Flexible > Text(title, en çok satır 1, taşma ellipsis, 13/w800 ink)
      · 8
    Row:
      i, 0 ile items sayısı arasında (items sayısı hariç), her değer için:
        i > 0 ise:
          Container(en 1, boy 34, dış boşluk yatay 8, renk cardBorder)
        StatusCell(anahtar items (i. sıradaki).key, yazı items (i. sıradaki).label, değer items (i. sıradaki).value, renk items (i. sıradaki).color, dokununca → items (i. sıradaki).onTap)
StatusCell(label, value, color, onTap):
  Expanded > InkWell(yarıçap 10, dokununca → onTap) > Padding(dolgu yatay 2 dikey 4) > Column(çapraz start):
    Row:
      Container(en 7, boy 7, renk color, biçim circle)
      · 5
      Flexible > Text(label, en çok satır 1, taşma ellipsis, 11.5/w600 muted)
    · 4
    Text('{value}', 20/w800 ink satır 1.1)
StaffAccountView(user, onLogout):
  department = user.department
  ListenableBuilder:
    permissions:
      bütün Permission değerleri içindeki her permission için:
        permission yetkisi varsa:
          permission
    ListView(dolgu 20,8,20,16):
      Text('Hesabım', 24/w800 ink)
      · 2
      Text('Hesap bilgileriniz ve bu roldeki yetkileriniz', 13 muted)
      · 12
      ProfileHeaderCard(userId user.id, name user.name, email user.email, roleLabel (department yoksa user.role.label, değilse '{user.role.label} · {department}'), initials initialsOf(user.name), role user.role)
      SettingsGroupLabel('Yetkilerim')
      AppPanel(dolgu 14,12,14,4) > Column:
        permissions boşsa:
          Padding(dolgu alt 8) > Text('Bu rol için tanımlı yetki yok.', muted)
        permissions içindeki her permission için:
          Padding(dolgu alt 9) > Row(çapraz start):
            Icon(check_circle_rounded, 18, renk primary)
            · 10
            Expanded > Text(permission.label, 13.5 ink satır 1.3)
      · 6
      SampleNote('Yetkiler Sistem Yöneticisi tarafından rol ekranından belirlenir.')
      SettingsGroupLabel('Hesap ve gizlilik')
      SettingsGroup:
        SettingsTile(simge lock_outline_rounded, başlık 'Şifre Değiştir', alt yazı 'Hesabınızın güvenliği için', dokununca → open(ChangePasswordScreen))
        SettingsTile(simge shield_outlined, başlık 'Gizlilik ve İzinler', alt yazı 'Uygulama izinleri ve yasal metinler', dokununca → open(PrivacyPermissionsScreen))
      · 16
      LogoutButton(basınca → onLogout)
```

## P-11.2 · `lib/screens/staff/operation_widgets.dart`

```text
OperationStatusBadge(status):
  color = operationStatusColor(status)
  Container(dolgu yatay 9 dikey 4, renk color %12, yarıçap 20) > Text(operationStatusLabel(status), 11.5/w700 color)
OperationCard(child, onTap, padding (varsayılan 14)):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(dokununca → onTap) > Padding(dolgu padding) > child
OperationEmptyNotice(text):
  Container(en sonsuz, dolgu 18, renk card, yarıçap 16, kenar 1px cardBorder) > Text(text, muted)
OperationActivityCard(activity, ticket, onTap):
  OperationCard(dolgu 12,12,8,12, dokununca → ticket yoksa yok, değilse onTap) > Row:
    TintedIcon((ticket yoksa history_rounded, değilse operationIcon(ticket)), boyut 42)
    · 12
    Expanded > Column(çapraz start):
      Row:
        Expanded > Text(activity.label, en çok satır 1, taşma ellipsis, 12/w700 primary)
        · 6
        Text(relativeTime(activity.time, şu an), 11.5 muted)
      · 4
      Text((ticket.title, yoksa 'Kayıt artık bulunmuyor'), en çok satır 1, taşma ellipsis, 15/w800 ink)
      · 3
      ticket varsa:
        · 2
        Text(ticket.address, en çok satır 1, taşma ellipsis, 12.5 muted)
    ticket varsa:
      Icon(chevron_right_rounded, renk muted)
operationDetailLines(ticket):
  OperationInfoLine(simge location_on_outlined, yazı 'Konum', değer ticket.address)
  OperationInfoLine(simge description_outlined, yazı 'Açıklama', değer (ticket.description boşsa 'Açıklama eklenmemiş.', değilse ticket.description))
  OperationInfoLine(simge calendar_today_outlined, yazı 'Oluşturulma', değer operationDate(ticket.createdAt))
  ticket.previousReportTitle (kırpılmış) dolu = true ise:
    OperationInfoLine(simge history_rounded, yazı 'Önceki bildirim', değer ticket.previousReportTitle)
OperationMediaSection(ticket):
  location = ticket.location
  photo(kind, label):
    ReportPhotoView(reportId ticket.id, kind, available (kind = before ise ticket.hasPhoto, değilse ticket.hasAfterPhoto), yazı label, status ticket.status, boy (ticket.hasAfterPhoto ise 150, değilse 180))
  OperationSection(başlık 'Fotoğraf ve Konum'):
    ticket.hasAfterPhoto ise:
      Row:
        Expanded > photo(before, 'Öncesi')
        · 10
        Expanded > photo(after, 'Sonrası')
    değilse:
      photo(before, 'Bildirim fotoğrafı')
    location varsa:
      · 10
      MapPreview(point location, boy 140)
      · 10
      SizedBox(en sonsuz) > OutlinedButton.icon(stil en az boy 44, ön renk primaryDark, kenar 1px cardBorder, simge directions_outlined 19, yazı 'Yol Tarifi', basınca → openDirections(location))
    · 12
OperationTicketHeader(ticket):
  AppPanel > Column(çapraz start):
    Row:
      TintedIcon(operationIcon(ticket), boyut 48)
      · 14
      Expanded > Column(çapraz start):
        Text(ticket.title, 19/w800 ink)
        · 2
        Text(ticket.category, 13 muted)
    · 12
    OperationStatusBadge(ticket.status)
OperationProcessSteps(status):
  labels = ['Alındı', 'Atandı', 'İşlemde', 'Onayda', 'Tamamlandı']
  current = status.index
  finished = status = completed
  Row(çapraz start):
    i, 0 ile labels sayısı arasında (labels sayısı hariç), her değer için:
      Expanded > Column:
        SizedBox(boy 24) > Row:
          Expanded > Container(boy 2, renk (i = 0 ise transparent, değilse (i ≤ current ise primary, değilse cardBorder)))
          StepDot(done i < current ya da finished, current i = current ve finished değil, renk operationStatusColor(status))
          Expanded > Container(boy 2, renk (i = labels sayısı - 1 ise transparent, değilse (i < current ise primary, değilse cardBorder)))
        · 6
        FittedBox(sığdırma scaleDown) > Text(labels (i. sıradaki), 11.5/(i = current ise w800, değilse w600) (i ≤ current ise ink, değilse muted))
StepDot(done, current, color):
  done ise:
    CircleAvatar(yarıçap 11, zemin primary) > Icon(check_rounded, 14, renk white)
  Container(en 22, boy 22, biçim circle, renk (current ise color, değilse card), kenar 2px (current ise color, değilse cardBorder)):
    current ise:
      Icon(circle, 8, renk white)
    değilse:
      yok
OperationSection(title, children):
  AppPanel(dolgu 16,16,16,4) > Column(çapraz start):
    Text(title, 16/w800 ink)
    · 14
    …children
OperationInfoLine(icon, label, value):
  Padding(dolgu alt 13) > Row(çapraz start):
    Icon(icon, renk primaryDark, 19)
    · 10
    Expanded > Column(çapraz start):
      Text(label, 12 muted)
      · 2
      Text(value, 14/w600 ink satır 1.3)
OperationNotice(icon, text, title, color):
  tint = color
  Container(en sonsuz, dolgu 12, renk (tint yoksa softTint, değilse tint %10), yarıçap 14) > Row(çapraz (title yoksa center, değilse start)):
    Icon(icon, renk (tint, yoksa primaryDark), 20)
    · 10
    Expanded > Column(çapraz start):
      title varsa:
        Text(title, 13/w800 (tint, yoksa ink))
        · 3
      Text(text, 12.5 ink satır 1.3)
OperationActionBar(children):
  DecoratedBox(renk card, kenar Border(üst 1px cardBorder)) > SafeArea(üst false) > Padding(dolgu 18,10,18,10) > Column(ana boyut min, çapraz stretch):
    i, 0 ile children sayısı arasında (children sayısı hariç), her değer için:
      i > 0 ise:
        · 8
      children (i. sıradaki)
OperationActionButton(icon, label, onPressed, busy (varsayılan false)):
  onPressed = busy ise yok, değilse onPressed
  icon:
    busy ise:
      SizedBox.square(dimension 18) > CircularProgressIndicator(çizgi kalınlığı 2.4)
    değilse:
      Icon(icon)
  shape = yarıçap 18
  size = boy 50
  text = 15/w700
  outlined ise:
    OutlinedButton.icon(stil en az size, biçim shape, ön renk primaryDark, kenar 1px cardBorder, yazı text, simge icon, yazı label, basınca → onPressed)
  değilse:
    FilledButton.icon(stil en az size, biçim shape, zemin primary, yazı text, simge icon, yazı label, basınca → onPressed)
```

## P-11.3 · `lib/screens/manager/unit_manager_panel.dart`

```text
UnitManagerPanel(user, onLogout):
  AnimatedBuilder:
    tickets = OperationsStore.ticketsFor(user)
    waiting = tickets içinde status = received olanlar sayısı
    department = user.department, yoksa 'Biriminiz'
    StaffShell(user):
      tabs: 
        StaffTab(simge home_rounded, yazı 'Ana sayfa'):
          UnitHome(user, tickets, onAllRequests → select(1))
        StaffTab(simge format_list_bulleted_rounded, yazı 'Talepler', badge waiting):
          TicketRecordsView(user, başlık 'Talepler', intro '{department} birimine gelen vatandaş talepleri')
        StaffTab(simge person_outline_rounded, yazı 'Hesabım'):
          StaffAccountView(user, onLogout → onLogout)
UnitHome(user, tickets, onAllRequests):
  store = OperationsStore
  recent = store.recentActivities(tickets)
  short = ekran yüksekliği / yazı ölçeği < 640
  pending = count(received) + count(awaitingApproval)
  top:
    · 4
    StaffGreeting(user, showDate short değil):
      badge: StaffInfoBadge(simge account_tree_outlined, başlık (user.department, yoksa 'Birim atanmadı'), alt yazı 'Biriminiz')
    · (short ise 12, değilse 18)
    StaffHighlightCard(sıkışık short, simge (pending > 0 ise pending_actions_rounded, değilse task_alt_rounded), başlık (pending > 0 ise 'Sizi bekleyen {pending} iş', değilse 'Bekleyen işiniz yok'), alt yazı (pending > 0 ise 'Vatandaş talepleri yanıtınızı bekliyor.', değilse 'Yeni talepler geldiğinde burada görünecek.')):
      tiles: 
        StaffHighlightTile(anahtar 'pending-assign', sayı count(received), yazı 'Atama Bekleyen', dokununca → showRecords('Atama Bekleyen', status received))
        StaffHighlightTile(anahtar 'pending-approval', sayı count(awaitingApproval), yazı 'Onay Bekleyen', dokununca → showRecords('Onay Bekleyen', status awaitingApproval))
    viewStatistics yetkisi varsa:
      · (short ise 10, değilse 14)
      StaffStatusStrip(başlık 'Birim durumu', sıkışık short):
        items: 
          StaffStatusItem(anahtar 'unit-open', yazı 'Açık talep', değer tickets içinde status ≠ completed olanlar sayısı, renk primaryDark, dokununca → showRecords('Açık Talepler', onlyOpen true))
          StaffStatusItem(anahtar 'unit-in-progress', yazı 'İşlemde', değer count(inProgress), renk operationStatusColor(inProgress), dokununca → showRecords('İşlemde', status inProgress))
          StaffStatusItem(anahtar 'unit-completed', yazı 'Tamamlanan', değer count(completed), renk operationStatusColor(completed), dokununca → showRecords('Tamamlanan', status completed))
    · (short ise 12, değilse 18)
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index):
    activity = recent (index. sıradaki)
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'activity-{index}', activity, ticket, dokununca → ticket varsa open(ticket))
  empty:
    OperationEmptyNotice('Biriminizde henüz işlem bulunmuyor.')
  content:
    Center > ConstrainedBox(sınır maxWidth 720):
      short ise:
        ListView(anahtar 'unit-home-scroll', dolgu 20,0,20,12):
          …top
          recent boşsa:
            empty
          değilse:
            i, 0 ile recent sayısı arasında (recent sayısı hariç), her değer için:
              card(i)
      değilse:
        Padding(dolgu yatay 20) > Column(çapraz stretch):
          …top
          Expanded:
            recent boşsa:
              Align(hiza topCenter) > empty
            değilse:
              ListView.builder(anahtar 'recent-activity-list', dolgu alt 12, itemCount recent sayısı):
                her öğe: card(i)
  content
```

## P-11.3 · `lib/screens/manager/manager_records_page.dart`

```text
ManagerRecordsPage(title, status, onlyOpen, user, department, category):
  Scaffold(zemin background, appBar screenAppBar(title)):
    gövde: SafeArea(üst false) > TicketRecordsView(user, status, onlyOpen, department, category)
TicketRecordsView(user, status, onlyOpen (varsayılan false), department, category, title, intro):
  Center > ConstrainedBox(sınır maxWidth 720) > AnimatedBuilder:
    tickets = filtered(store.ticketsFor(user))
    ListView(dolgu 18,4,18,24):
      title varsa:
        · 8
        Text(title, 24/w800 ink)
        · 2
      Text((intro, yoksa department varsa 'Bu birimin sorumlu olduğu talepler', değilse (category varsa 'Bu kategorideki talepler', değilse 'Vatandaşların arıza bildirimleri')), 13 muted)
      · 12
      TextField(değişince (value) → query: value):
        süs: InputDecoration(örnek yazı 'Talep, kategori, adres veya ekip ara', isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          ön simge: Icon(search_rounded)
          son simge: query boşsa:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', simge close_rounded, basınca → search temizlenir; query: '')
      · 14
      Text('{tickets sayısı} talep', 13/w700 muted)
      · 10
      tickets boşsa:
        AppPanel(dolgu 0) > EmptyStateView(simge inbox_outlined, başlık 'Talep bulunamadı', ileti 'Bu listede kayıt yok ya da aramanıza uyan kayıt bulunmuyor.')
      değilse:
        tickets içindeki her ticket için:
          Padding(dolgu alt 10) > TicketCard(ticket, dokununca → open(ticket))
TicketCard(ticket, onTap):
  OperationCard(dokununca → onTap) > Row(çapraz start):
    TintedIcon(operationIcon(ticket), boyut 42)
    · 12
    Expanded > Column(çapraz start):
      Text(ticket.category, en çok satır 1, taşma ellipsis, 12/w700 muted)
      · 3
      Text(ticket.title, 15/w800 ink)
      · 2
      Text(ticket.address, en çok satır 1, taşma ellipsis, 12.5 muted)
      · 9
      Wrap(aralık 8, satır aralığı 6, çapraz center):
        OperationStatusBadge(ticket.status)
        Row(ana boyut min):
          Icon(groups_outlined, 15, renk muted)
          · 4
          Flexible > Text((ticket.assignedTeam boşsa 'Ekip atanmadı', değilse ticket.assignedTeam), en çok satır 1, taşma ellipsis, 12 muted)
    Icon(chevron_right_rounded, renk muted)
```

## P-11.4 · `lib/screens/manager/manager_ticket_detail.dart`

```text
ManagerTicketDetail(id, user):
  assign penceresi:
    StatefulBuilder:
      AlertDialog(zemin card, surfaceTintColor transparent, insetPadding yatay 16 dikey 24, dolgu 22,12,22,8):
        başlık: Text('Ekip Görevlendir', w800 ink)
        içerik: Column(ana boyut min, çapraz start):
          Text('Talebin kategorisine göre önerilen birim seçili gelir; gerekirse değiştirebilirsiniz.', muted satır 1.4)
          · 16
          DropdownButtonFormField(ilk değer selected, isExpanded true, değişince (value) → value varsa setDialogState(selected: value)):
            süs: InputDecoration(etiket 'Görevli birim', dolgu yatay 12 dikey 12, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px fieldBorder):
              ön simge: Icon(groups_outlined)
            items: 
              teams içindeki her item için:
                DropdownMenuItem(değer item) > Text(item, en çok satır 1, taşma ellipsis)
        düğmeler: 
          TextButton(basınca → kapanır (sonuç ctx)) > Text('Vazgeç')
          FilledButton(stil zemin primary, basınca → kapanır (sonuç ctx)) > Text('Ekip Ata')
  returnForWork penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent):
      başlık: Text('Ekibe Geri Gönder', w800 ink)
      içerik: Form(anahtar formKey) > TextFormField(en çok satır 3, etiket 'Düzeltme notu', örnek yazı 'Ekibin neyi tamamlaması gerektiğini yazın.', alignLabelWithHint true, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px fieldBorder, değişince (value) → noteText: value, denetim (value) → value yok ya da value (kırpılmış) boşsa 'Düzeltme notu girin.', değilse uyarı yok)
      düğmeler: 
        TextButton(basınca → kapanır (sonuç ctx)) > Text('Vazgeç')
        FilledButton(stil zemin primary, basınca → formKey.validate ise kapanır (sonuç ctx)) > Text('Geri Gönder')
  AnimatedBuilder:
    matches = OperationsStore.ticketsFor(user) içinde aynı id olanlar
    matches boşsa:
      Scaffold(zemin background, appBar screenAppBar('Talep Detayı')):
        gövde: Center > EmptyStateView(simge search_off_rounded, başlık 'Talep bulunamadı.', ileti 'Vatandaş iptal etmiş ya da artık yetkiniz dışında olabilir.')
    ticket = ilk matches
    canAssign = canActOnTicket(user, ticket, assignTickets)
    canReview = canActOnTicket(user, ticket, reviewTickets)
    readOnly = assignTickets yetkisi yok ve reviewTickets yetkisi yok
    actions:
      canAssign ve (ticket.status = received ya da ticket.status = assigned) ve teams içinde team ≠ ticket.assignedTeam olan varsa:
        OperationActionButton.filled(simge group_add_outlined, yazı (ticket.status = assigned ise 'Ekibi Değiştir', değilse 'Ekip Görevlendir'), meşgul busy, basınca → assign(ticket))
      canReview ve ticket.status = awaitingApproval ise:
        OperationActionButton.filled(simge check_circle_outline, yazı 'Tamamlanmayı Onayla', meşgul busy, basınca → approve)
        OperationActionButton.outlined(simge reply_outlined, yazı 'Ekibe Geri Gönder', meşgul busy, basınca → returnForWork)
    Scaffold(zemin background, appBar screenAppBar('Talep Detayı')):
      gövde: SafeArea(üst false, alt actions boş) > Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,24):
        OperationTicketHeader(ticket)
        readOnly ise:
          · 12
          OperationNotice(simge visibility_outlined, yazı 'Bu rol yalnızca görüntüleme yetkisine sahiptir; talepte değişiklik yapamaz.')
        · 12
        OperationSection(başlık 'Talep Bilgileri', children operationDetailLines(ticket))
        · 12
        OperationMediaSection(ticket)
        · 12
        OperationSection(başlık 'Ekip ve Süreç'):
          OperationProcessSteps(status ticket.status)
          · 16
          OperationInfoLine(simge groups_outlined, yazı 'Görevli ekip', değer (ticket.assignedTeam boşsa 'Henüz atanmadı', değilse ticket.assignedTeam))
          ticket.staffNote doluysa:
            OperationInfoLine(simge engineering_outlined, yazı 'Ekip notu', değer ticket.staffNote)
          ticket.managerNote doluysa:
            OperationInfoLine(simge note_alt_outlined, yazı 'Yönetici notu', değer ticket.managerNote)
        ticket.status = awaitingApproval ve canReview ise:
          · 14
          SampleNote('Onayladığınızda ekip notu ve çalışma fotoğrafı vatandaşa gösterilir.')
      alt çubuk: actions boşsa:
        yok
      değilse:
        OperationActionBar(children actions)
```
