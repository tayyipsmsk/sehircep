# Saha Görevleri – Yerleşim ve Ölçüler

Küme: [12-field-tasks.md](../modules/12-field-tasks.md)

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

## P-12.1 · `lib/screens/field/field_team_panel.dart`

```text
FieldTeamPanel(user, onLogout):
  AnimatedBuilder:
    tasks = fieldTasksFor(user)
    waiting = tasks.where((t) => t.status == OperationStatus.assigned).length
    StaffShell(user user):
      tabs: 
        StaffTab(icon home_rounded, label 'Ana sayfa'):
          _FieldHome(user user, tasks tasks, onAllTasks → select(1))
        StaffTab(icon assignment_outlined, label 'Görevlerim', badge waiting):
          FieldTaskListView(user user, title 'Görevlerim', intro user.department == null ? 'Tüm ekiplere atanan görevler' : '${user.department} ekibine atanan görevler')
        StaffTab(icon person_outline_rounded, label 'Hesabım'):
          StaffAccountView(user user, onLogout → onLogout)
_FieldHome(user, tasks, onAllTasks):
  store = OperationsStore.instance
  byId = {for (final t in tasks) t.id : t}
  recent = store.recentActivities(tasks)
  inProgress =
    her final a in store.activities için:
      byId[a.ticketId] case final task? when task.status == OperationStatus.inProgress ise:
        task
    …tasks.where((t) => t.status == OperationStatus.inProgress)
  next = tasks.where((t) => t.status == OperationStatus.assigned).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt))
  focus = inProgress.firstOrNull ?? next.firstOrNull
  media = MediaQuery.of(context)
  short = media.size.height / media.textScaler.scale(1) < 640
  top =
    · 4
    StaffGreeting(user user, showDate !short):
      badge: StaffInfoBadge(icon engineering_outlined, title user.department ?? 'Tüm ekipler', subtitle 'Ekibiniz')
    · short ? 12 : 18
    _FocusTaskCard(ticket focus, compact short, onOpen → if (focus != null) openFieldTask(context, focus, user);)
    · short ? 10 : 14
    StaffStatusStrip(title 'Görev durumu', compact short):
      items: 
        her final (group, color) in [(FieldTaskGroup.active, primaryDark), (FieldTaskGroup.approval, operationStatusColor(OperationStatus.awaitingApproval)), (FieldTaskGroup.done, operationStatusColor(OperationStatus.completed))] için:
          StaffStatusItem(anahtar 'field-group-${group.name}', label group.label, value _count(group), renk color, onTap → _showGroup(context, group))
    · short ? 12 : 18
    StaffSectionHeading('Son İşlemler', action 'Tüm Görevler', onAction → onAllTasks)
    · 6
  card(index) =
    activity = recent[index]
    ticket = byId[activity.ticketId]!
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'field-activity-$index', activity activity, ticket ticket, onTap → openFieldTask(context, ticket, user))
  empty =
    OperationEmptyNotice('Henüz görev işlemi bulunmuyor.')
  Center > ConstrainedBox(constraints maxWidth 720):
    short ise:
      ListView(anahtar 'field-home-scroll', dolgu 20,0,20,12):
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
            ListView.builder(anahtar 'field-recent', dolgu alt 12, itemCount recent.length):
              itemBuilder: card(i)
_FocusTaskCard(ticket, compact, onOpen):
  ticket = this.ticket
  working = ticket?.status == OperationStatus.inProgress
  soft = white.withValues(alpha: .84)
  DecoratedBox(yarıçap 20, gradient LinearGradient(begin: topLeft, end: bottomRight, colors: [primaryDark, primary])) > Material(type MaterialType.transparency) > InkWell(anahtar 'field-current', yarıçap 20, onTap → ticket == null ? null : onOpen) > Padding(dolgu compact ? 14 : 16) > Column(çapraz stretch):
    Row:
      Container(en 40, boy 40, renk white.withValues(alpha: .16), yarıçap 12) > Icon(ticket == null ? task_alt_rounded : operationIcon(ticket), renk white, 22)
      · 12
      Expanded > Column(çapraz start):
        Text(ticket == null ? 'Bekleyen göreviniz yok' : working ? 'Şu anki göreviniz' : 'Sıradaki göreviniz', ticket == null ? 17/w800 white : 12.5/w600 soft)
        · 2
        Text(ticket?.title ?? 'Yeni görev atandığında burada görünecek.', maxLines 2, overflow ellipsis, ticket == null ? 12.5 soft : 17/w800 white satır 1.2)
    ticket != null ise:
      · compact ? 8 : 10
      Row:
        Icon(location_on_outlined, 16, renk soft)
        · 6
        Expanded > Text(ticket.address.isEmpty ? 'Adres belirtilmedi' : ticket.address, maxLines 1, overflow ellipsis, 12.5 soft)
      fieldTaskReturned(ticket) ise:
        · 8
        Align(hiza centerLeft) > Container(dolgu yatay 9 dikey 4, renk 0xFFFFE7B8, yarıçap 20) > Row(mainAxisSize min):
          Icon(reply_rounded, 14, renk fieldReturnColor)
          · 4
          Flexible > Text('Yönetici düzeltme istedi', maxLines 1, overflow ellipsis, 11.5/w800 fieldReturnColor)
      · compact ? 10 : 14
      FilledButton.icon(stil zemin white, ön renk primaryDark, en az boy compact ? 40 : 44, biçim yarıçap 14, yazı 14/w800, icon working ? arrow_forward_rounded : assignment_outlined, label working ? 'Göreve Devam Et' : 'Görevi İncele', onPressed → onOpen)
```

## P-12.2 · `lib/screens/field/field_task_list.dart`

```text
fieldReturnColor = 0xFFAD7005
FieldTaskListPage(group, user):
  Scaffold(zemin background, appBar screenAppBar(group.title)):
    body: SafeArea(top false) > FieldTaskListView(user user, initialGroup group, showGroupChips false)
FieldTaskListView(user, initialGroup = FieldTaskGroup.active, showGroupChips = true, title, intro):
  Center > ConstrainedBox(constraints maxWidth 720) > AnimatedBuilder:
    all = fieldTasksFor(user)
    text = searchKey(_query)
    tasks = all.where((t) => _group.includes(t.status) && (text.isEmpty || searchKey('${t.title} ${t.category} ${t.address}').contains(text))).toList()..sort((a, b) {final order = _rank(a.status).compareTo(_rank(b.status)); return order != 0 ? order : b.createdAt.compareTo(a.createdAt);})
    ListView(dolgu 18,4,18,24):
      title != null ise:
        · 8
        Text(title!, 24/w800 ink)
        · 2
      Text(intro ?? _group.description, 13 muted)
      · 12
      TextField(onChanged(value) → setState(() => _query = value)):
        decoration: InputDecoration(örnek yazı 'Görev, kategori veya adres ara', isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          prefixIcon: Icon(search_rounded)
          suffixIcon: _query.isEmpty ise:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', icon close_rounded, onPressed → _search.clear(); setState(() => _query = '');)
      showGroupChips ise:
        · 12
        SingleChildScrollView(scrollDirection horizontal) > Row:
          her final group in FieldTaskGroup.values için:
            Padding(dolgu sağ 8) > AppChoiceChip(anahtar 'field-chip-${group.name}', label '${group.label} (${all.where((t) => group.includes(t.status)).length})', icon group.icon, selected _group == group, onSelected → setState(() => _group = group))
      · 14
      Text('${tasks.length} görev', 13/w700 muted)
      · 10
      tasks.isEmpty ise:
        AppPanel(dolgu EdgeInsets.zero) > EmptyStateView(icon text.isEmpty ? _group.icon : search_off_rounded, title text.isEmpty ? 'Bu grupta görev yok' : 'Görev bulunamadı', message text.isEmpty ? _group.emptyMessage : 'Aramayı değiştirmeyi deneyin.')
      değilse:
        her final task in tasks için:
          Padding(dolgu alt 10) > FieldTaskCard(ticket task, onTap → openFieldTask(context, task, user))
FieldTaskCard(ticket, onTap):
  OperationCard(onTap → onTap) > Row(çapraz start):
    TintedIcon(operationIcon(ticket), size: 42)
    · 12
    Expanded > Column(çapraz start):
      Text(ticket.category, maxLines 1, overflow ellipsis, 12/w700 muted)
      · 3
      Text(ticket.title, 15/w800 ink)
      · 2
      Text(ticket.address.isEmpty ? 'Adres belirtilmedi' : ticket.address, maxLines 1, overflow ellipsis, 12.5 muted)
      · 9
      Wrap(aralık 8, satır aralığı 6, çapraz center):
        OperationStatusBadge(ticket.status)
        fieldTaskReturned(ticket) ise:
          Container(dolgu yatay 9 dikey 4, renk fieldReturnColor.withValues(alpha: .12), yarıçap 20) > Text('Düzeltme istendi', 11.5/w700 fieldReturnColor)
        Text(operationDate(ticket.createdAt), 11.5 muted)
    Icon(chevron_right_rounded, renk muted)
```

## P-12.3 · `lib/screens/field/field_task_detail.dart`

```text
FieldTaskDetail(id, user):
  _submit penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent):
      title: Text('Yönetici Onayına Gönder', w800 ink)
      content: Text('Çalışma notunuz birim yöneticisine iletilecek. Yönetici onaylayınca görev tamamlanmış sayılır; notunuz ve fotoğrafınız vatandaşa gösterilir.', muted satır 1.4)
      actions: 
        TextButton(onPressed → Navigator.pop(ctx, false)) > Text('Vazgeç')
        FilledButton(stil zemin primary, onPressed → Navigator.pop(ctx, true)) > Text('Gönder')
  AnimatedBuilder:
    matches = _store.ticketsFor(user).where((t) => t.id == id)
    matches.isEmpty ise:
      Scaffold(zemin background, appBar screenAppBar('Görev Detayı')):
        body: Center > EmptyStateView(icon search_off_rounded, title 'Görev bulunamadı.', message 'Görev kaldırılmış ya da başka bir ekibe aktarılmış olabilir.')
    ticket = matches.first
    canWork = canActOnTicket(user, ticket, Permission.workOnTasks)
    returned = fieldTaskReturned(ticket)
    actions =
      canWork && ticket.status == OperationStatus.assigned ise:
        OperationActionButton.filled(icon play_arrow_rounded, label 'Görevi Başlat', busy _busy, onPressed → _start(ticket))
      canWork && ticket.status == OperationStatus.inProgress ise:
        OperationActionButton.filled(icon send_outlined, label 'Yönetici Onayına Gönder', busy _busy, onPressed → _submit(ticket))
    statusNotice =
      !user.can(Permission.workOnTasks) ise:
        OperationNotice(icon visibility_outlined, text 'Bu rolün görev üzerinde işlem yetkisi yok.')
      değilse:
        ticket.status == OperationStatus.awaitingApproval ise:
          OperationNotice(icon hourglass_top_rounded, renk operationStatusColor(ticket.status), text 'Yönetici onayı bekleniyor.')
        değilse:
          ticket.status == OperationStatus.completed ise:
            OperationNotice(icon task_alt_rounded, renk operationStatusColor(ticket.status), text 'Görev tamamlandı ve yönetici tarafından onaylandı.')
          değilse:
            yok
    Scaffold(zemin background, appBar screenAppBar('Görev Detayı')):
      body: SafeArea(top false, bottom actions.isEmpty) > Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,24):
        OperationTicketHeader(ticket ticket)
        returned ise:
          · 12
          OperationNotice(anahtar 'field-return-note', icon reply_rounded, renk fieldReturnColor, title 'Yönetici düzeltme istedi', text ticket.managerNote)
        statusNotice != null ise:
          · 12
          statusNotice
        · 12
        OperationSection(title 'Görev Bilgileri', children operationDetailLines(ticket))
        · 12
        OperationMediaSection(ticket ticket)
        · 12
        OperationSection(title 'Süreç'):
          OperationProcessSteps(status ticket.status)
          · 16
          OperationInfoLine(icon groups_outlined, label 'Görevli ekip', value ticket.assignedTeam)
          ticket.staffNote.isNotEmpty ise:
            OperationInfoLine(icon engineering_outlined, label 'Çalışma notunuz', value ticket.staffNote)
          ticket.managerNote.isNotEmpty && !returned ise:
            OperationInfoLine(icon note_alt_outlined, label 'Yönetici notu', value ticket.managerNote)
        canWork && ticket.status == OperationStatus.inProgress ise:
          · 12
          OperationSection(title 'Yapılan Çalışma'):
            Text('Onaya göndermeden önce yapılan işi kısaca yazın.', 12.5 muted)
            · 10
            TextField(anahtar 'field-work-note', minLines 3, maxLines 5, textCapitalization sentences, örnek yazı 'Örn. Hasarlı taşlar değiştirildi, alan temizlendi.', filled true, fillColor background, kenar kenarlık yarıçap 14, enabledBorder kenarlık yarıçap 14 1px fieldBorder)
            · 10
            _WorkPhoto(photo _photo, onAdd → _busy ? null : _addPhoto, onRemove → _busy ? null : () => setState(() => _photo = null))
            · 14
      bottomNavigationBar: actions.isEmpty ise:
        yok
      değilse:
        OperationActionBar(children actions)
_WorkPhoto(photo, onAdd, onRemove):
  photo = this.photo
  photo == null ise:
    SizedBox(en double.infinity) > OutlinedButton.icon(anahtar 'field-add-photo', stil en az boy 46, ön renk primaryDark, kenar 1px cardBorder, icon add_a_photo_outlined 19, onPressed → onAdd):
      label: FittedBox > Text('Çalışma sonrası fotoğraf ekle (isteğe bağlı)')
  Row:
    ClipRRect(yarıçap 12) > Image.memory(photo, en 84, boy 84, fit cover)
    · 12
    Expanded > Text('Çalışma sonrası fotoğraf eklendi', w700 ink)
    IconButton(ipucu 'Fotoğrafı kaldır', icon delete_outline_rounded, onPressed → onRemove)
```
