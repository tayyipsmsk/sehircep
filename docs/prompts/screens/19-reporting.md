# İzleme ve Raporlar – Yerleşim ve Ölçüler

Küme: [19-reporting.md](../modules/19-reporting.md)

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

## P-19.1 · `lib/screens/observer/observer_panel.dart`

```text
ObserverPanel(user, onLogout):
  AnimatedBuilder:
    tickets = OperationsStore.instance.ticketsFor(user)
    showStatistics = user.can(Permission.viewStatistics)
    StaffShell(user user):
      tabs: 
        StaffTab(icon home_rounded, label 'Ana sayfa'):
          _ObserverHome(user user, tickets tickets, showStatistics showStatistics, onAllRequests → select(showStatistics ? 2 : 1))
        showStatistics ise:
          StaffTab(icon bar_chart_rounded, label 'Raporlar'):
            ObserverReportsView(user user, tickets tickets)
        StaffTab(icon format_list_bulleted_rounded, label 'Talepler'):
          TicketRecordsView(user user, title 'Talepler', intro 'Tüm birimlerdeki talepler · yalnızca görüntüleme')
        StaffTab(icon person_outline_rounded, label 'Hesabım'):
          StaffAccountView(user user, onLogout → onLogout)
_ObserverHome(user, tickets, showStatistics, onAllRequests):
  store = OperationsStore.instance
  open = tickets.where((t) => t.status != OperationStatus.completed).length
  recent = store.recentActivities(tickets)
  media = MediaQuery.of(context)
  short = media.size.height / media.textScaler.scale(1) < 700
  stage(key, label, status) =
    StaffStatusItem(anahtar 'observer-stage-$key', label label, value _count(status), renk operationStatusColor(status), onTap → _showRecords(context, operationStatusLabel(status), status: status))
  top =
    · 4
    StaffGreeting(user user, showDate !short):
      badge: StaffInfoBadge(icon visibility_outlined, title 'Tüm birimler', subtitle 'İzleme alanınız')
    · short ? 12 : 18
    showStatistics ise:
      StaffHighlightCard(compact short, icon insights_rounded, title tickets.isEmpty ? 'Henüz talep bulunmuyor' : 'Belediye genelinde ${tickets.length} talep', subtitle 'Tüm birimler · yalnızca görüntüleme'):
        tiles: 
          StaffHighlightTile(anahtar 'observer-open', count open, label 'Açık Talep', onTap → _showRecords(context, 'Açık Talepler', onlyOpen: true))
          StaffHighlightTile(anahtar 'observer-completed', count _count(OperationStatus.completed), label 'Tamamlanan', onTap → _showRecords(context, 'Tamamlanan', status: OperationStatus.completed))
      · short ? 10 : 14
      StaffStatusStrip(title 'Açık talep aşamaları', compact short, items [stage('received', 'Bekleyen', OperationStatus.received), stage('assigned', 'Atanan', OperationStatus.assigned), stage('in-progress', 'İşlemde', OperationStatus.inProgress), stage('approval', 'Onayda', OperationStatus.awaitingApproval)])
      · short ? 12 : 18
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index) =
    activity = recent[index]
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'observer-activity-$index', activity activity, ticket ticket, onTap → if (ticket != null) {_push(context, ManagerTicketDetail(id: ticket.id, user: user));})
  empty =
    OperationEmptyNotice('Henüz işlem bulunmuyor.')
  Center > ConstrainedBox(constraints maxWidth 720):
    short ise:
      ListView(anahtar 'observer-home-scroll', dolgu 20,0,20,12):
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
            ListView.builder(anahtar 'observer-recent', dolgu alt 12, itemCount recent.length):
              itemBuilder: card(i)
```

## P-19.2 · `lib/screens/observer/observer_reports_view.dart`

```text
ObserverReportsView(user, tickets):
  total = tickets.length
  byStatus = {for (final status in OperationStatus.process) status : tickets.where((t) => t.status == status).length}
  open = tickets.where((t) => t.status != OperationStatus.completed).toList()
  byDepartment = <String, int>{for (final name in OrganizationStore.instance.departments) name : 0}
  departments = _sorted(byDepartment)
  departmentMax = departments.isEmpty || departments.first.$2 == 0 ? 1 : departments.first.$2
  byCategory = <String, int>{}
  categories = _sorted(byCategory)
  categoryMax = categories.isEmpty ? 1 : categories.first.$2
  Center > ConstrainedBox(constraints maxWidth 720) > ListView(anahtar 'observer-reports-scroll', dolgu 18,4,18,24):
    · 8
    Text('Raporlar', 24/w800 ink)
    · 2
    Text('Belediye genelindeki taleplerin dağılımı', 13 muted)
    · 14
    _ReportCard(anahtar 'report-status', icon timeline_rounded, title 'Süreç durumu', trailing '$total talep'):
      _StackedBar:
        segments: 
          her final status in OperationStatus.process için:
            (byStatus[status]!, operationStatusColor(status))
      · 6
      her final status in OperationStatus.process için:
        _ReportRow(anahtar 'report-status-${status.name}', label operationStatusLabel(status), value byStatus[status]!, dot operationStatusColor(status), share share(byStatus[status]!), onTap → _showRecords(context, operationStatusLabel(status), status: status))
    · 12
    _ReportCard(anahtar 'report-departments', icon account_tree_outlined, title 'Birimlere göre açık talepler', trailing '${open.length} açık'):
      her final (name, count) in departments için:
        _ReportRow(anahtar 'report-department-$name', label name, value count, fraction count / departmentMax, onTap → _showRecords(context, name, department: name))
    · 12
    _ReportCard(anahtar 'report-categories', icon category_outlined, title 'Kategorilere göre talepler', trailing '${categories.length} kategori'):
      categories.isEmpty ise:
        Padding(dolgu 4,2,4,8) > Text('Henüz talep bulunmuyor.', 12.5 muted)
      her final (name, count) in categories için:
        _ReportRow(anahtar 'report-category-$name', label name, value count, fraction count / categoryMax, onTap → _showRecords(context, name, category: name))
    · 14
    SampleNote('Raporlar, taleplerin güncel durumundan anlık hesaplanır.')
_ReportCard(icon, title, trailing, children):
  Container(dolgu 12,12,8,6, renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz stretch):
    Padding(dolgu 2,0,6,8) > Row:
      Icon(icon, renk primaryDark, 18)
      · 6
      Expanded > Text(title, maxLines 1, overflow ellipsis, 13.5/w800 ink)
      · 8
      Text(trailing, 12/w600 muted)
    …children
_StackedBar(segments):
  filled = segments.where((s) => s.$1 > 0).toList()
  Padding(dolgu yatay 4) > ClipRRect(yarıçap 6) > SizedBox(boy 12):
    filled.isEmpty ise:
      ColoredBox(renk softTint)
    değilse:
      Row:
        her var i = 0; i < filled.length; i++ için:
          Expanded(flex filled[i].$1) > Container(dış boşluk sağ i == filled.length - 1 ? 0 : 2, renk filled[i].$2)
_ReportRow(label, value, onTap, dot, fraction, share):
  InkWell(yarıçap 10, onTap → onTap) > Padding(dolgu 4,7,0,7) > Row:
    dot != null ise:
      Container(en 9, boy 9, renk dot, biçim circle)
      · 8
    Expanded(flex 5) > Text(label, maxLines 1, overflow ellipsis, 13/w600 ink)
    fraction != null ise:
      · 10
      Expanded(flex 4) > ClipRRect(yarıçap 4) > LinearProgressIndicator(value fraction, minHeight 8, zemin softTint, renk primary)
    SizedBox(en 30) > Text('$value', textAlign end, 14/w800 ink)
    share != null ise:
      SizedBox(en 44) > Text(share!, textAlign end, 12/w600 muted)
    Icon(chevron_right_rounded, 18, renk muted.withValues(alpha: .55))
```
