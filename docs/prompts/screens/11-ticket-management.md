# Talep Yönetimi – Yerleşim ve Ölçüler

Küme: [11-ticket-management.md](../modules/11-ticket-management.md)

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

## P-11.2 · `lib/screens/staff/staff_shell.dart`

```text
StaffShell(user, tabs):
  Scaffold(zemin background):
    body: SafeArea(bottom false) > Column:
      _StaffTopBar(user user, onAccount → _select(tabs.length - 1))
      _TicketFeedStatus
      Expanded > IndexedStack(index _index):
        her final tab in tabs için:
          tab.builder(context, _select)
    bottomNavigationBar: SafeArea(top false) > Container(renk card, dolgu 8,4,8,6) > Row:
      her var i = 0; i < tabs.length; i++ için:
        _StaffNavItem(tab tabs[i], selected i == _index, onTap → _select(i))
_TicketFeedStatus:
  store = OperationsStore.instance
  ListenableBuilder:
    store.error case final message? ise:
      ErrorBanner(message message, onRetry → store.retry)
    !store.loading ise:
      SizedBox.shrink
    LinearProgressIndicator(minHeight 3, renk primary, zemin softTint)
_StaffTopBar(user, onAccount):
  Padding(dolgu 20,4,8,0) > Row:
    SmartCityLogo(size: 32)
    · 8
    Expanded > LayoutBuilder:
      Row:
        ConstrainedBox(constraints maxWidth box.maxWidth * .6) > Text(AppBrand.appName, maxLines 1, overflow ellipsis, 20/w800 SmartCityLogo.ink)
        · 8
        Flexible > _RoleTitle(user.role)
    IconButton(ipucu 'Hesabım', onPressed → onAccount):
      icon: UserAvatar(initials initialsOf(user.name), role user.role, userId user.id)
_StaffNavItem(tab, selected, onTap):
  color = selected ? white : black87
  Expanded > Semantics(selected selected, button true) > InkWell(yarıçap 14, onTap → onTap) > AnimatedContainer(duration 160 ms, dolgu yatay 2 dikey 7, renk selected ? primaryDark : transparent, yarıçap 14) > Column(mainAxisSize min):
    Badge(isLabelVisible tab.badge > 0, zemin 0xFFC44843, label '${tab.badge}') > Icon(tab.icon, renk color, 24)
    · 3
    Text(tab.label, maxLines 1, overflow ellipsis, 10 color)
StaffGreeting(user, badge, showDate = true):
  now = DateTime.now()
  firstName = user.name.trim().split(' ').first
  Row(çapraz start):
    Expanded > Column(çapraz start):
      FittedBox(fit scaleDown, hiza centerLeft) > Text('${greetingFor(now)}, $firstName', maxLines 1, headlineMedium w800 ink)
      showDate ise:
        · 2
        Text(longDate(now), 14 muted)
    · 12
    badge
StaffInfoBadge(icon, title, subtitle):
  Container(dolgu 8,8,12,8, renk card, yarıçap 16, kenar 1px cardBorder) > Row(mainAxisSize min):
    Icon(icon, renk primaryDark, 24)
    · 8
    ConstrainedBox(constraints maxWidth 104) > Column(çapraz start, mainAxisSize min):
      Text(title, maxLines 2, overflow ellipsis, 12.5/w800 ink satır 1.2)
      · 2
      Text(subtitle, maxLines 1, overflow ellipsis, 11 muted)
StaffSectionHeading(title, action, onAction):
  Row:
    Expanded > Text(title, 19/w800 ink satır 1.2)
    action != null ise:
      TextButton(stil ön renk primary, visualDensity VisualDensity.compact, dolgu yatay 6, yazı 13/w700, onPressed → onAction) > Text(action!)
_RoleTitle(role):
  color = roleColor(role)
  Container(anahtar 'staff-role-title', dolgu 7,3,9,3, renk color.withValues(alpha: .1), yarıçap 99) > Row(mainAxisSize min):
    Icon(roleIcon(role), 13, renk color)
    · 4
    Flexible > Text(role.label, maxLines 1, overflow ellipsis, 11/w700 color)
StaffHighlightCard(icon, title, subtitle, tiles, compact = false):
  Container(dolgu compact ? 14 : 16, yarıçap 20, gradient LinearGradient(begin: topLeft, end: bottomRight, colors: [primaryDark, primary])) > Column(çapraz stretch):
    Row:
      Container(en 40, boy 40, renk white.withValues(alpha: .16), yarıçap 12) > Icon(icon, renk white, 22)
      · 12
      Expanded > Column(çapraz start):
        Text(title, 17/w800 white)
        · 2
        Text(subtitle, 12.5 white.withValues(alpha: .82))
    · compact ? 10 : 14
    Row:
      her var i = 0; i < tiles.length; i++ için:
        i > 0 ise:
          · 10
        Expanded > _HighlightTile(tile tiles[i], compact compact)
_HighlightTile(tile, compact):
  Material(anahtar tile.key, renk white.withValues(alpha: .13), yarıçap 14, clipBehavior antiAlias) > InkWell(onTap → tile.onTap) > Padding(dolgu 12,compact ? 8 : 10,6,compact ? 8 : 10) > Row:
    Expanded > Column(çapraz start):
      Text('${tile.count}', compact ? 19 : 22/w800 white satır 1.1)
      · 2
      Text(tile.label, maxLines 1, overflow ellipsis, 12/w600 white.withValues(alpha: .9))
    Icon(chevron_right_rounded, renk white.withValues(alpha: .85), 20)
StaffStatusStrip(title, items, compact = false):
  Container(dolgu 14,compact ? 10 : 12,14,compact ? 8 : 10, renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz start):
    !compact ise:
      Row:
        Icon(insights_rounded, renk primaryDark, 18)
        · 6
        Flexible > Text(title, maxLines 1, overflow ellipsis, 13/w800 ink)
      · 8
    Row:
      her var i = 0; i < items.length; i++ için:
        i > 0 ise:
          Container(en 1, boy 34, dış boşluk yatay 8, renk cardBorder)
        _StatusCell(anahtar items[i].key, label items[i].label, value items[i].value, renk items[i].color, onTap → items[i].onTap)
_StatusCell(label, value, color, onTap):
  Expanded > InkWell(yarıçap 10, onTap → onTap) > Padding(dolgu yatay 2 dikey 4) > Column(çapraz start):
    Row:
      Container(en 7, boy 7, renk color, biçim circle)
      · 5
      Flexible > Text(label, maxLines 1, overflow ellipsis, 11.5/w600 muted)
    · 4
    Text('$value', 20/w800 ink satır 1.1)
StaffAccountView(user, onLogout):
  department = user.department
  ListenableBuilder:
    permissions =
      her final permission in Permission.values için:
        user.can(permission) ise:
          permission
    ListView(dolgu 20,8,20,16):
      Text('Hesabım', 24/w800 ink)
      · 2
      Text('Hesap bilgileriniz ve bu roldeki yetkileriniz', 13 muted)
      · 12
      ProfileHeaderCard(userId user.id, name user.name, email user.email, roleLabel department == null ? user.role.label : '${user.role.label} · $department', initials initialsOf(user.name), role user.role)
      SettingsGroupLabel('Yetkilerim')
      AppPanel(dolgu 14,12,14,4) > Column:
        permissions.isEmpty ise:
          Padding(dolgu alt 8) > Text('Bu rol için tanımlı yetki yok.', muted)
        her final permission in permissions için:
          Padding(dolgu alt 9) > Row(çapraz start):
            Icon(check_circle_rounded, 18, renk primary)
            · 10
            Expanded > Text(permission.label, 13.5 ink satır 1.3)
      · 6
      SampleNote('Yetkiler Sistem Yöneticisi tarafından rol ekranından belirlenir.')
      SettingsGroupLabel('Hesap ve gizlilik')
      SettingsGroup:
        SettingsTile(icon lock_outline_rounded, title 'Şifre Değiştir', subtitle 'Hesabınızın güvenliği için', onTap → _open(context, ChangePasswordScreen()))
        SettingsTile(icon shield_outlined, title 'Gizlilik ve İzinler', subtitle 'Uygulama izinleri ve yasal metinler', onTap → _open(context, PrivacyPermissionsScreen()))
      · 16
      LogoutButton(onPressed → onLogout(context))
```

## P-11.2 · `lib/screens/staff/operation_widgets.dart`

```text
OperationStatusBadge(status):
  color = operationStatusColor(status)
  Container(dolgu yatay 9 dikey 4, renk color.withValues(alpha: .12), yarıçap 20) > Text(operationStatusLabel(status), 11.5/w700 color)
OperationCard(child, onTap, padding = 14):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(onTap → onTap) > Padding(dolgu padding) > child
OperationEmptyNotice(text):
  Container(en double.infinity, dolgu 18, renk card, yarıçap 16, kenar 1px cardBorder) > Text(text, muted)
OperationActivityCard(activity, ticket, onTap):
  ticket = this.ticket
  OperationCard(dolgu 12,12,8,12, onTap → ticket == null ? null : onTap) > Row:
    TintedIcon(ticket == null ? history_rounded : operationIcon(ticket), size: 42)
    · 12
    Expanded > Column(çapraz start):
      Row:
        Expanded > Text(activity.label, maxLines 1, overflow ellipsis, 12/w700 primary)
        · 6
        Text(relativeTime(activity.time, DateTime.now()), 11.5 muted)
      · 4
      Text(ticket?.title ?? 'Kayıt artık bulunmuyor', maxLines 1, overflow ellipsis, 15/w800 ink)
      · 3
      ticket != null ise:
        · 2
        Text(ticket.address, maxLines 1, overflow ellipsis, 12.5 muted)
    ticket != null ise:
      Icon(chevron_right_rounded, renk muted)
operationDetailLines(ticket):
  OperationInfoLine(icon location_on_outlined, label 'Konum', value ticket.address)
  OperationInfoLine(icon description_outlined, label 'Açıklama', value ticket.description.isEmpty ? 'Açıklama eklenmemiş.' : ticket.description)
  OperationInfoLine(icon calendar_today_outlined, label 'Oluşturulma', value operationDate(ticket.createdAt))
  ticket.previousReportTitle?.trim().isNotEmpty == true ise:
    OperationInfoLine(icon history_rounded, label 'Önceki bildirim', value ticket.previousReportTitle!)
OperationMediaSection(ticket):
  location = ticket.location
  photo(kind, label) =
    ReportPhotoView(reportId ticket.id, kind kind, available kind == ReportPhotoKind.before ? ticket.hasPhoto : ticket.hasAfterPhoto, label label, status ticket.status, boy ticket.hasAfterPhoto ? 150 : 180)
  OperationSection(title 'Fotoğraf ve Konum'):
    ticket.hasAfterPhoto ise:
      Row:
        Expanded > photo(ReportPhotoKind.before, 'Öncesi')
        · 10
        Expanded > photo(ReportPhotoKind.after, 'Sonrası')
    değilse:
      photo(ReportPhotoKind.before, 'Bildirim fotoğrafı')
    location != null ise:
      · 10
      MapPreview(point location, boy 140)
      · 10
      SizedBox(en double.infinity) > OutlinedButton.icon(stil en az boy 44, ön renk primaryDark, kenar 1px cardBorder, icon directions_outlined 19, label 'Yol Tarifi', onPressed → openDirections(context, location))
    · 12
OperationTicketHeader(ticket):
  AppPanel > Column(çapraz start):
    Row:
      TintedIcon(operationIcon(ticket), size: 48)
      · 14
      Expanded > Column(çapraz start):
        Text(ticket.title, 19/w800 ink)
        · 2
        Text(ticket.category, 13 muted)
    · 12
    OperationStatusBadge(ticket.status)
OperationProcessSteps(status):
  _labels = ['Alındı', 'Atandı', 'İşlemde', 'Onayda', 'Tamamlandı']
  current = status.index
  finished = status == OperationStatus.completed
  Row(çapraz start):
    her var i = 0; i < _labels.length; i++ için:
      Expanded > Column:
        SizedBox(boy 24) > Row:
          Expanded > Container(boy 2, renk i == 0 ? transparent : i <= current ? primary : cardBorder)
          _StepDot(done i < current || finished, current i == current && !finished, renk operationStatusColor(status))
          Expanded > Container(boy 2, renk i == _labels.length - 1 ? transparent : i < current ? primary : cardBorder)
        · 6
        FittedBox(fit scaleDown) > Text(_labels[i], 11.5/i == current ? w800 : w600 i <= current ? ink : muted)
_StepDot(done, current, color):
  done ise:
    CircleAvatar(radius 11, zemin primary) > Icon(check_rounded, 14, renk white)
  Container(en 22, boy 22, biçim circle, renk current ? color : card, kenar 2px current ? color : cardBorder):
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
  Container(en double.infinity, dolgu 12, renk tint == null ? softTint : tint.withValues(alpha: .1), yarıçap 14) > Row(çapraz title == null ? center : start):
    Icon(icon, renk tint ?? primaryDark, 20)
    · 10
    Expanded > Column(çapraz start):
      title != null ise:
        Text(title!, 13/w800 tint ?? ink)
        · 3
      Text(text, 12.5 ink satır 1.3)
OperationActionBar(children):
  DecoratedBox(renk card, kenar Border(top: 1px cardBorder)) > SafeArea(top false) > Padding(dolgu 18,10,18,10) > Column(mainAxisSize min, çapraz stretch):
    her var i = 0; i < children.length; i++ için:
      i > 0 ise:
        · 8
      children[i]
OperationActionButton(icon, label, onPressed, busy = false):
  onPressed = busy ? yok : this.onPressed
  icon =
    busy ise:
      SizedBox.square(dimension 18) > CircularProgressIndicator(strokeWidth 2.4)
    değilse:
      Icon(this.icon)
  shape = yarıçap 18
  size = boy 50
  text = 15/w700
  outlined ise:
    OutlinedButton.icon(stil en az size, biçim shape, ön renk primaryDark, kenar 1px cardBorder, yazı text, icon icon, label label, onPressed → onPressed)
  değilse:
    FilledButton.icon(stil en az size, biçim shape, zemin primary, yazı text, icon icon, label label, onPressed → onPressed)
```

## P-11.3 · `lib/screens/manager/unit_manager_panel.dart`

```text
UnitManagerPanel(user, onLogout):
  AnimatedBuilder:
    tickets = OperationsStore.instance.ticketsFor(user)
    waiting = tickets.where((t) => t.status == OperationStatus.received).length
    department = user.department ?? 'Biriminiz'
    StaffShell(user user):
      tabs: 
        StaffTab(icon home_rounded, label 'Ana sayfa'):
          _UnitHome(user user, tickets tickets, onAllRequests → select(1))
        StaffTab(icon format_list_bulleted_rounded, label 'Talepler', badge waiting):
          TicketRecordsView(user user, title 'Talepler', intro '$department birimine gelen vatandaş talepleri')
        StaffTab(icon person_outline_rounded, label 'Hesabım'):
          StaffAccountView(user user, onLogout → onLogout)
_UnitHome(user, tickets, onAllRequests):
  store = OperationsStore.instance
  recent = store.recentActivities(tickets)
  media = MediaQuery.of(context)
  short = media.size.height / media.textScaler.scale(1) < 640
  pending = _count(OperationStatus.received) + _count(OperationStatus.awaitingApproval)
  top =
    · 4
    StaffGreeting(user user, showDate !short):
      badge: StaffInfoBadge(icon account_tree_outlined, title user.department ?? 'Birim atanmadı', subtitle 'Biriminiz')
    · short ? 12 : 18
    StaffHighlightCard(compact short, icon pending > 0 ? pending_actions_rounded : task_alt_rounded, title pending > 0 ? 'Sizi bekleyen $pending iş' : 'Bekleyen işiniz yok', subtitle pending > 0 ? 'Vatandaş talepleri yanıtınızı bekliyor.' : 'Yeni talepler geldiğinde burada görünecek.'):
      tiles: 
        StaffHighlightTile(anahtar 'pending-assign', count _count(OperationStatus.received), label 'Atama Bekleyen', onTap → _showRecords(context, 'Atama Bekleyen', status: OperationStatus.received))
        StaffHighlightTile(anahtar 'pending-approval', count _count(OperationStatus.awaitingApproval), label 'Onay Bekleyen', onTap → _showRecords(context, 'Onay Bekleyen', status: OperationStatus.awaitingApproval))
    user.can(Permission.viewStatistics) ise:
      · short ? 10 : 14
      StaffStatusStrip(title 'Birim durumu', compact short):
        items: 
          StaffStatusItem(anahtar 'unit-open', label 'Açık talep', value tickets.where((t) => t.status != OperationStatus.completed).length, renk primaryDark, onTap → _showRecords(context, 'Açık Talepler', onlyOpen: true))
          StaffStatusItem(anahtar 'unit-in-progress', label 'İşlemde', value _count(OperationStatus.inProgress), renk operationStatusColor(OperationStatus.inProgress), onTap → _showRecords(context, 'İşlemde', status: OperationStatus.inProgress))
          StaffStatusItem(anahtar 'unit-completed', label 'Tamamlanan', value _count(OperationStatus.completed), renk operationStatusColor(OperationStatus.completed), onTap → _showRecords(context, 'Tamamlanan', status: OperationStatus.completed))
    · short ? 12 : 18
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index) =
    activity = recent[index]
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'activity-$index', activity activity, ticket ticket, onTap → if (ticket != null) _open(context, ticket);)
  empty =
    OperationEmptyNotice('Biriminizde henüz işlem bulunmuyor.')
  content =
    Center > ConstrainedBox(constraints maxWidth 720):
      short ise:
        ListView(anahtar 'unit-home-scroll', dolgu 20,0,20,12):
          …top
          recent.isEmpty ise:
            empty
          değilse:
            her var i = 0; i < recent.length; i++ için:
              card(i)
      değilse:
        Padding(dolgu yatay 20) > Column(çapraz stretch):
          …top
          Expanded:
            recent.isEmpty ise:
              Align(hiza topCenter) > empty
            değilse:
              ListView.builder(anahtar 'recent-activity-list', dolgu alt 12, itemCount recent.length):
                itemBuilder: card(i)
  content
```

## P-11.3 · `lib/screens/manager/manager_records_page.dart`

```text
ManagerRecordsPage(title, status, onlyOpen, user, department, category):
  Scaffold(zemin background, appBar screenAppBar(title)):
    body: SafeArea(top false) > TicketRecordsView(user user, status status, onlyOpen onlyOpen, department department, category category)
TicketRecordsView(user, status, onlyOpen = false, department, category, title, intro):
  Center > ConstrainedBox(constraints maxWidth 720) > AnimatedBuilder:
    tickets = _filtered(_store.ticketsFor(user))
    ListView(dolgu 18,4,18,24):
      title != null ise:
        · 8
        Text(title!, 24/w800 ink)
        · 2
      Text(intro ?? (department != null ? 'Bu birimin sorumlu olduğu talepler' : category != null ? 'Bu kategorideki talepler' : 'Vatandaşların arıza bildirimleri'), 13 muted)
      · 12
      TextField(onChanged(value) → setState(() => _query = value)):
        decoration: InputDecoration(örnek yazı 'Talep, kategori, adres veya ekip ara', isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          prefixIcon: Icon(search_rounded)
          suffixIcon: _query.isEmpty ise:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', icon close_rounded, onPressed → _search.clear(); setState(() => _query = '');)
      · 14
      Text('${tickets.length} talep', 13/w700 muted)
      · 10
      tickets.isEmpty ise:
        AppPanel(dolgu EdgeInsets.zero) > EmptyStateView(icon inbox_outlined, title 'Talep bulunamadı', message 'Bu listede kayıt yok ya da aramanıza uyan kayıt bulunmuyor.')
      değilse:
        her final ticket in tickets için:
          Padding(dolgu alt 10) > _TicketCard(ticket ticket, onTap → _open(ticket))
_TicketCard(ticket, onTap):
  OperationCard(onTap → onTap) > Row(çapraz start):
    TintedIcon(operationIcon(ticket), size: 42)
    · 12
    Expanded > Column(çapraz start):
      Text(ticket.category, maxLines 1, overflow ellipsis, 12/w700 muted)
      · 3
      Text(ticket.title, 15/w800 ink)
      · 2
      Text(ticket.address, maxLines 1, overflow ellipsis, 12.5 muted)
      · 9
      Wrap(aralık 8, satır aralığı 6, çapraz center):
        OperationStatusBadge(ticket.status)
        Row(mainAxisSize min):
          Icon(groups_outlined, 15, renk muted)
          · 4
          Flexible > Text(ticket.assignedTeam.isEmpty ? 'Ekip atanmadı' : ticket.assignedTeam, maxLines 1, overflow ellipsis, 12 muted)
    Icon(chevron_right_rounded, renk muted)
```

## P-11.4 · `lib/screens/manager/manager_ticket_detail.dart`

```text
ManagerTicketDetail(id, user):
  _assign penceresi:
    StatefulBuilder:
      AlertDialog(zemin card, surfaceTintColor transparent, insetPadding yatay 16 dikey 24, dolgu 22,12,22,8):
        title: Text('Ekip Görevlendir', w800 ink)
        content: Column(mainAxisSize min, çapraz start):
          Text('Talebin kategorisine göre önerilen birim seçili gelir; gerekirse değiştirebilirsiniz.', muted satır 1.4)
          · 16
          DropdownButtonFormField(initialValue selected, isExpanded true, onChanged(value) → if (value != null) setDialogState(() => selected = value);):
            decoration: InputDecoration(etiket 'Görevli birim', dolgu yatay 12 dikey 12, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px fieldBorder):
              prefixIcon: Icon(groups_outlined)
            items: 
              her final item in teams için:
                DropdownMenuItem(value item) > Text(item, maxLines 1, overflow ellipsis)
        actions: 
          TextButton(onPressed → Navigator.pop(ctx)) > Text('Vazgeç')
          FilledButton(stil zemin primary, onPressed → Navigator.pop(ctx, selected)) > Text('Ekip Ata')
  _returnForWork penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent):
      title: Text('Ekibe Geri Gönder', w800 ink)
      content: Form(anahtar formKey) > TextFormField(maxLines 3, etiket 'Düzeltme notu', örnek yazı 'Ekibin neyi tamamlaması gerektiğini yazın.', alignLabelWithHint true, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px fieldBorder, onChanged(value) → noteText = value, denetim(value) → value == null || value.trim().isEmpty ? 'Düzeltme notu girin.' : null)
      actions: 
        TextButton(onPressed → Navigator.pop(ctx)) > Text('Vazgeç')
        FilledButton(stil zemin primary, onPressed → if (formKey.currentState!.validate()) {Navigator.pop(ctx, noteText.trim());}) > Text('Geri Gönder')
  AnimatedBuilder:
    matches = OperationsStore.instance.ticketsFor(user).where((t) => t.id == id)
    matches.isEmpty ise:
      Scaffold(zemin background, appBar screenAppBar('Talep Detayı')):
        body: Center > EmptyStateView(icon search_off_rounded, title 'Talep bulunamadı.', message 'Vatandaş iptal etmiş ya da artık yetkiniz dışında olabilir.')
    ticket = matches.first
    canAssign = canActOnTicket(user, ticket, Permission.assignTickets)
    canReview = canActOnTicket(user, ticket, Permission.reviewTickets)
    readOnly = !user.can(Permission.assignTickets) && !user.can(Permission.reviewTickets)
    actions =
      canAssign && (ticket.status == OperationStatus.received || ticket.status == OperationStatus.assigned) && _teams.any((team) => team != ticket.assignedTeam) ise:
        OperationActionButton.filled(icon group_add_outlined, label ticket.status == OperationStatus.assigned ? 'Ekibi Değiştir' : 'Ekip Görevlendir', busy _busy, onPressed → _assign(context, ticket))
      canReview && ticket.status == OperationStatus.awaitingApproval ise:
        OperationActionButton.filled(icon check_circle_outline, label 'Tamamlanmayı Onayla', busy _busy, onPressed → _approve)
        OperationActionButton.outlined(icon reply_outlined, label 'Ekibe Geri Gönder', busy _busy, onPressed → _returnForWork(context))
    Scaffold(zemin background, appBar screenAppBar('Talep Detayı')):
      body: SafeArea(top false, bottom actions.isEmpty) > Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,24):
        OperationTicketHeader(ticket ticket)
        readOnly ise:
          · 12
          OperationNotice(icon visibility_outlined, text 'Bu rol yalnızca görüntüleme yetkisine sahiptir; talepte değişiklik yapamaz.')
        · 12
        OperationSection(title 'Talep Bilgileri', children operationDetailLines(ticket))
        · 12
        OperationMediaSection(ticket ticket)
        · 12
        OperationSection(title 'Ekip ve Süreç'):
          OperationProcessSteps(status ticket.status)
          · 16
          OperationInfoLine(icon groups_outlined, label 'Görevli ekip', value ticket.assignedTeam.isEmpty ? 'Henüz atanmadı' : ticket.assignedTeam)
          ticket.staffNote.isNotEmpty ise:
            OperationInfoLine(icon engineering_outlined, label 'Ekip notu', value ticket.staffNote)
          ticket.managerNote.isNotEmpty ise:
            OperationInfoLine(icon note_alt_outlined, label 'Yönetici notu', value ticket.managerNote)
        ticket.status == OperationStatus.awaitingApproval && canReview ise:
          · 14
          SampleNote('Onayladığınızda ekip notu ve çalışma fotoğrafı vatandaşa gösterilir.')
      bottomNavigationBar: actions.isEmpty ise:
        yok
      değilse:
        OperationActionBar(children actions)
```
