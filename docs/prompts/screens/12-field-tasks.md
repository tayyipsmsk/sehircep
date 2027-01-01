# Saha Görevleri – Yerleşim ve Ölçüler

Küme: [12-field-tasks.md](../modules/12-field-tasks.md)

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

## P-12.1 · `lib/screens/field/field_team_panel.dart`

```text
FieldTeamPanel(user, onLogout):
  AnimatedBuilder:
    tasks = fieldTasksFor(user)
    waiting = tasks içinde status = assigned olanlar sayısı
    StaffShell(user):
      tabs: 
        StaffTab(simge home_rounded, yazı 'Ana sayfa'):
          FieldHome(user, tasks, onAllTasks → select(1))
        StaffTab(simge assignment_outlined, yazı 'Görevlerim', badge waiting):
          FieldTaskListView(user, başlık 'Görevlerim', intro (user.department yoksa 'Tüm ekiplere atanan görevler', değilse '{user.department} ekibine atanan görevler'))
        StaffTab(simge person_outline_rounded, yazı 'Hesabım'):
          StaffAccountView(user, onLogout → onLogout)
FieldHome(user, tasks, onAllTasks):
  store = OperationsStore
  byId = tasks içindeki her t için: t.id: t
  recent = store.recentActivities(tasks)
  inProgress:
    store.activities içindeki her a için:
      byId içinden a.ticketId var (task) ve task.status = inProgress ise:
        task
    …tasks içinde status = inProgress olanlar
  next = tasks içinde status = assigned olanlar; eskiden yeniye (createdAt)
  focus = inProgress.firstOrNull, yoksa next.firstOrNull
  short = ekran yüksekliği / yazı ölçeği < 640
  top:
    · 4
    StaffGreeting(user, showDate short değil):
      badge: StaffInfoBadge(simge engineering_outlined, başlık (user.department, yoksa 'Tüm ekipler'), alt yazı 'Ekibiniz')
    · (short ise 12, değilse 18)
    FocusTaskCard(ticket focus, sıkışık short, onOpen → focus varsa openFieldTask(focus, user))
    · (short ise 10, değilse 14)
    StaffStatusStrip(başlık 'Görev durumu', sıkışık short):
      items: 
        [(active, primaryDark), (approval, operationStatusColor(awaitingApproval)), (done, operationStatusColor(completed))] içindeki her (group, color) için:
          StaffStatusItem(anahtar 'field-group-{group.name}', yazı group.label, değer count(group), renk color, dokununca → showGroup(group))
    · (short ise 12, değilse 18)
    StaffSectionHeading('Son İşlemler', action 'Tüm Görevler', onAction → onAllTasks)
    · 6
  card(index):
    activity = recent (index. sıradaki)
    ticket = byId içinden activity.ticketId
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'field-activity-{index}', activity, ticket, dokununca → openFieldTask(ticket, user))
  empty:
    OperationEmptyNotice('Henüz görev işlemi bulunmuyor.')
  Center > ConstrainedBox(sınır maxWidth 720):
    short ise:
      ListView(anahtar 'field-home-scroll', dolgu 20,0,20,12):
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
            ListView.builder(anahtar 'field-recent', dolgu alt 12, itemCount recent sayısı):
              her öğe: card(i)
FocusTaskCard(ticket, compact, onOpen):
  working = ticket.status = inProgress
  soft = white %84
  DecoratedBox(yarıçap 20, geçiş LinearGradient(başlangıç topLeft, bitiş bottomRight, renkler [primaryDark, primary])) > Material(type MaterialType.transparency) > InkWell(anahtar 'field-current', yarıçap 20, dokununca → ticket yoksa yok, değilse onOpen) > Padding(dolgu (compact ise 14, değilse 16)) > Column(çapraz stretch):
    Row:
      Container(en 40, boy 40, renk white %16, yarıçap 12) > Icon((ticket yoksa task_alt_rounded, değilse operationIcon(ticket)), renk white, 22)
      · 12
      Expanded > Column(çapraz start):
        Text((ticket yoksa 'Bekleyen göreviniz yok', değilse (working ise 'Şu anki göreviniz', değilse 'Sıradaki göreviniz')), (ticket yoksa 17/w800 white, değilse 12.5/w600 soft))
        · 2
        Text((ticket.title, yoksa 'Yeni görev atandığında burada görünecek.'), en çok satır 2, taşma ellipsis, (ticket yoksa 12.5 soft, değilse 17/w800 white satır 1.2))
    ticket varsa:
      · (compact ise 8, değilse 10)
      Row:
        Icon(location_on_outlined, 16, renk soft)
        · 6
        Expanded > Text((ticket.address boşsa 'Adres belirtilmedi', değilse ticket.address), en çok satır 1, taşma ellipsis, 12.5 soft)
      fieldTaskReturned(ticket) ise:
        · 8
        Align(hiza centerLeft) > Container(dolgu yatay 9 dikey 4, renk 0xFFFFE7B8, yarıçap 20) > Row(ana boyut min):
          Icon(reply_rounded, 14, renk fieldReturnColor)
          · 4
          Flexible > Text('Yönetici düzeltme istedi', en çok satır 1, taşma ellipsis, 11.5/w800 fieldReturnColor)
      · (compact ise 10, değilse 14)
      FilledButton.icon(stil zemin white, ön renk primaryDark, en az boy (compact ise 40, değilse 44), biçim yarıçap 14, yazı 14/w800, simge (working ise arrow_forward_rounded, değilse assignment_outlined), yazı (working ise 'Göreve Devam Et', değilse 'Görevi İncele'), basınca → onOpen)
```

## P-12.2 · `lib/screens/field/field_task_list.dart`

```text
fieldReturnColor = 0xFFAD7005
FieldTaskListPage(group, user):
  Scaffold(zemin background, appBar screenAppBar(group.title)):
    gövde: SafeArea(üst false) > FieldTaskListView(user, initialGroup group, showGroupChips false)
FieldTaskListView(user, initialGroup (varsayılan active), showGroupChips (varsayılan true), title, intro):
  Center > ConstrainedBox(sınır maxWidth 720) > AnimatedBuilder:
    all = fieldTasksFor(user)
    text = searchKey(query)
    tasks = all içinde group.includes(status) ve (text boş ya da searchKey('{title} {category} {address}') içinde text var) olanlar; rank(status) sırasıyla, eşitse yeniden eskiye (createdAt)
    ListView(dolgu 18,4,18,24):
      title varsa:
        · 8
        Text(title, 24/w800 ink)
        · 2
      Text((intro, yoksa group.description), 13 muted)
      · 12
      TextField(değişince (value) → query: value):
        süs: InputDecoration(örnek yazı 'Görev, kategori veya adres ara', isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          ön simge: Icon(search_rounded)
          son simge: query boşsa:
            yok
          değilse:
            IconButton(ipucu 'Aramayı temizle', simge close_rounded, basınca → search temizlenir; query: '')
      showGroupChips ise:
        · 12
        SingleChildScrollView(scrollDirection horizontal) > Row:
          bütün FieldTaskGroup değerleri içindeki her group için:
            Padding(dolgu sağ 8) > AppChoiceChip(anahtar 'field-chip-{group.name}', yazı '{group.label} ({all içinde group.includes(status) olanlar sayısı})', simge group.icon, seçili group seçili, seçilince → group: group)
      · 14
      Text('{tasks sayısı} görev', 13/w700 muted)
      · 10
      tasks boşsa:
        AppPanel(dolgu 0) > EmptyStateView(simge (text boşsa group.icon, değilse search_off_rounded), başlık (text boşsa 'Bu grupta görev yok', değilse 'Görev bulunamadı'), ileti (text boşsa group.emptyMessage, değilse 'Aramayı değiştirmeyi deneyin.'))
      değilse:
        tasks içindeki her task için:
          Padding(dolgu alt 10) > FieldTaskCard(ticket task, dokununca → openFieldTask(task, user))
FieldTaskCard(ticket, onTap):
  OperationCard(dokununca → onTap) > Row(çapraz start):
    TintedIcon(operationIcon(ticket), boyut 42)
    · 12
    Expanded > Column(çapraz start):
      Text(ticket.category, en çok satır 1, taşma ellipsis, 12/w700 muted)
      · 3
      Text(ticket.title, 15/w800 ink)
      · 2
      Text((ticket.address boşsa 'Adres belirtilmedi', değilse ticket.address), en çok satır 1, taşma ellipsis, 12.5 muted)
      · 9
      Wrap(aralık 8, satır aralığı 6, çapraz center):
        OperationStatusBadge(ticket.status)
        fieldTaskReturned(ticket) ise:
          Container(dolgu yatay 9 dikey 4, renk fieldReturnColor %12, yarıçap 20) > Text('Düzeltme istendi', 11.5/w700 fieldReturnColor)
        Text(operationDate(ticket.createdAt), 11.5 muted)
    Icon(chevron_right_rounded, renk muted)
```

## P-12.3 · `lib/screens/field/field_task_detail.dart`

```text
FieldTaskDetail(id, user):
  submit penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent):
      başlık: Text('Yönetici Onayına Gönder', w800 ink)
      içerik: Text('Çalışma notunuz birim yöneticisine iletilecek. Yönetici onaylayınca görev tamamlanmış sayılır; notunuz ve fotoğrafınız vatandaşa gösterilir.', muted satır 1.4)
      düğmeler: 
        TextButton(basınca → kapanır (sonuç ctx)) > Text('Vazgeç')
        FilledButton(stil zemin primary, basınca → kapanır (sonuç ctx)) > Text('Gönder')
  AnimatedBuilder:
    matches = store.ticketsFor(user) içinde aynı id olanlar
    matches boşsa:
      Scaffold(zemin background, appBar screenAppBar('Görev Detayı')):
        gövde: Center > EmptyStateView(simge search_off_rounded, başlık 'Görev bulunamadı.', ileti 'Görev kaldırılmış ya da başka bir ekibe aktarılmış olabilir.')
    ticket = ilk matches
    canWork = canActOnTicket(user, ticket, workOnTasks)
    returned = fieldTaskReturned(ticket)
    actions:
      canWork ve ticket.status = assigned ise:
        OperationActionButton.filled(simge play_arrow_rounded, yazı 'Görevi Başlat', meşgul busy, basınca → start(ticket))
      canWork ve ticket.status = inProgress ise:
        OperationActionButton.filled(simge send_outlined, yazı 'Yönetici Onayına Gönder', meşgul busy, basınca → submit(ticket))
    statusNotice:
      workOnTasks yetkisi yoksa:
        OperationNotice(simge visibility_outlined, yazı 'Bu rolün görev üzerinde işlem yetkisi yok.')
      değilse:
        ticket.status = awaitingApproval ise:
          OperationNotice(simge hourglass_top_rounded, renk operationStatusColor(ticket.status), yazı 'Yönetici onayı bekleniyor.')
        değilse:
          ticket.status = completed ise:
            OperationNotice(simge task_alt_rounded, renk operationStatusColor(ticket.status), yazı 'Görev tamamlandı ve yönetici tarafından onaylandı.')
          değilse:
            yok
    Scaffold(zemin background, appBar screenAppBar('Görev Detayı')):
      gövde: SafeArea(üst false, alt actions boş) > Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,24):
        OperationTicketHeader(ticket)
        returned ise:
          · 12
          OperationNotice(anahtar 'field-return-note', simge reply_rounded, renk fieldReturnColor, başlık 'Yönetici düzeltme istedi', yazı ticket.managerNote)
        statusNotice varsa:
          · 12
          statusNotice
        · 12
        OperationSection(başlık 'Görev Bilgileri', children operationDetailLines(ticket))
        · 12
        OperationMediaSection(ticket)
        · 12
        OperationSection(başlık 'Süreç'):
          OperationProcessSteps(status ticket.status)
          · 16
          OperationInfoLine(simge groups_outlined, yazı 'Görevli ekip', değer ticket.assignedTeam)
          ticket.staffNote doluysa:
            OperationInfoLine(simge engineering_outlined, yazı 'Çalışma notunuz', değer ticket.staffNote)
          ticket.managerNote dolu ve returned değilse:
            OperationInfoLine(simge note_alt_outlined, yazı 'Yönetici notu', değer ticket.managerNote)
        canWork ve ticket.status = inProgress ise:
          · 12
          OperationSection(başlık 'Yapılan Çalışma'):
            Text('Onaya göndermeden önce yapılan işi kısaca yazın.', 12.5 muted)
            · 10
            TextField(anahtar 'field-work-note', en az satır 3, en çok satır 5, textCapitalization sentences, örnek yazı 'Örn. Hasarlı taşlar değiştirildi, alan temizlendi.', dolu true, dolgu rengi background, kenar kenarlık yarıçap 14, enabledBorder kenarlık yarıçap 14 1px fieldBorder)
            · 10
            WorkPhoto(photo, onAdd → busy ise yok, değilse addPhoto, onRemove → busy ise yok, değilse photo boşalır)
            · 14
      alt çubuk: actions boşsa:
        yok
      değilse:
        OperationActionBar(children actions)
WorkPhoto(photo, onAdd, onRemove):
  photo yoksa:
    SizedBox(en sonsuz) > OutlinedButton.icon(anahtar 'field-add-photo', stil en az boy 46, ön renk primaryDark, kenar 1px cardBorder, simge add_a_photo_outlined 19, basınca → onAdd):
      yazı: FittedBox > Text('Çalışma sonrası fotoğraf ekle (isteğe bağlı)')
  Row:
    ClipRRect(yarıçap 12) > Image.memory(photo, en 84, boy 84, sığdırma cover)
    · 12
    Expanded > Text('Çalışma sonrası fotoğraf eklendi', w700 ink)
    IconButton(ipucu 'Fotoğrafı kaldır', simge delete_outline_rounded, basınca → onRemove)
```
