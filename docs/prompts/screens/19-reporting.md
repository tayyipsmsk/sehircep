# İzleme ve Raporlar – Yerleşim ve Ölçüler

Küme: [19-reporting.md](../modules/19-reporting.md)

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

## P-19.1 · `lib/screens/observer/observer_panel.dart`

```text
ObserverPanel(user, onLogout):
  AnimatedBuilder:
    tickets = OperationsStore.ticketsFor(user)
    showStatistics = viewStatistics yetkisi var
    StaffShell(user):
      tabs: 
        StaffTab(simge home_rounded, yazı 'Ana sayfa'):
          ObserverHome(user, tickets, showStatistics, onAllRequests → select(showStatistics ise 2, değilse 1))
        showStatistics ise:
          StaffTab(simge bar_chart_rounded, yazı 'Raporlar'):
            ObserverReportsView(user, tickets)
        StaffTab(simge format_list_bulleted_rounded, yazı 'Talepler'):
          TicketRecordsView(user, başlık 'Talepler', intro 'Tüm birimlerdeki talepler · yalnızca görüntüleme')
        StaffTab(simge person_outline_rounded, yazı 'Hesabım'):
          StaffAccountView(user, onLogout → onLogout)
ObserverHome(user, tickets, showStatistics, onAllRequests):
  store = OperationsStore
  open = tickets içinde status ≠ completed olanlar sayısı
  recent = store.recentActivities(tickets)
  short = ekran yüksekliği / yazı ölçeği < 700
  stage(key, label, status):
    StaffStatusItem(anahtar 'observer-stage-{key}', yazı label, değer count(status), renk operationStatusColor(status), dokununca → showRecords(operationStatusLabel(status), status))
  top:
    · 4
    StaffGreeting(user, showDate short değil):
      badge: StaffInfoBadge(simge visibility_outlined, başlık 'Tüm birimler', alt yazı 'İzleme alanınız')
    · (short ise 12, değilse 18)
    showStatistics ise:
      StaffHighlightCard(sıkışık short, simge insights_rounded, başlık (tickets boşsa 'Henüz talep bulunmuyor', değilse 'Belediye genelinde {tickets sayısı} talep'), alt yazı 'Tüm birimler · yalnızca görüntüleme'):
        tiles: 
          StaffHighlightTile(anahtar 'observer-open', sayı open, yazı 'Açık Talep', dokununca → showRecords('Açık Talepler', onlyOpen true))
          StaffHighlightTile(anahtar 'observer-completed', sayı count(completed), yazı 'Tamamlanan', dokununca → showRecords('Tamamlanan', status completed))
      · (short ise 10, değilse 14)
      StaffStatusStrip(başlık 'Açık talep aşamaları', sıkışık short, items [stage('received', 'Bekleyen', received), stage('assigned', 'Atanan', assigned), stage('in-progress', 'İşlemde', inProgress), stage('approval', 'Onayda', awaitingApproval)])
      · (short ise 12, değilse 18)
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index):
    activity = recent (index. sıradaki)
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'observer-activity-{index}', activity, ticket, dokununca → ticket varsa push(ManagerTicketDetail(id ticket.id, user)))
  empty:
    OperationEmptyNotice('Henüz işlem bulunmuyor.')
  Center > ConstrainedBox(sınır maxWidth 720):
    short ise:
      ListView(anahtar 'observer-home-scroll', dolgu 20,0,20,12):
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
            ListView.builder(anahtar 'observer-recent', dolgu alt 12, itemCount recent sayısı):
              her öğe: card(i)
```

## P-19.2 · `lib/screens/observer/observer_reports_view.dart`

```text
ObserverReportsView(user, tickets):
  total = tickets sayısı
  byStatus = process içindeki her status için: status: tickets içinde aynı status olanlar sayısı
  open = tickets içinde status ≠ completed olanlar
  byDepartment = OrganizationStore.departments içindeki her name için: name: 0
  departments = sorted(byDepartment)
  departmentMax = departments boş ya da ilk departments (2. değer) = 0 ise 1, değilse ilk departments (2. değer)
  byCategory = boş eşleme
  categories = sorted(byCategory)
  categoryMax = categories boşsa 1, değilse ilk categories (2. değer)
  Center > ConstrainedBox(sınır maxWidth 720) > ListView(anahtar 'observer-reports-scroll', dolgu 18,4,18,24):
    · 8
    Text('Raporlar', 24/w800 ink)
    · 2
    Text('Belediye genelindeki taleplerin dağılımı', 13 muted)
    · 14
    ReportCard(anahtar 'report-status', simge timeline_rounded, başlık 'Süreç durumu', sağda '{total} talep'):
      StackedBar:
        segments: 
          process içindeki her status için:
            (byStatus içinden status, operationStatusColor(status))
      · 6
      process içindeki her status için:
        ReportRow(anahtar 'report-status-{status.name}', yazı operationStatusLabel(status), değer byStatus içinden status, dot operationStatusColor(status), share share(byStatus içinden status), dokununca → showRecords(operationStatusLabel(status), status))
    · 12
    ReportCard(anahtar 'report-departments', simge account_tree_outlined, başlık 'Birimlere göre açık talepler', sağda '{open sayısı} açık'):
      departments içindeki her (name, count) için:
        ReportRow(anahtar 'report-department-{name}', yazı name, değer count, fraction count / departmentMax, dokununca → showRecords(name, department name))
    · 12
    ReportCard(anahtar 'report-categories', simge category_outlined, başlık 'Kategorilere göre talepler', sağda '{categories sayısı} kategori'):
      categories boşsa:
        Padding(dolgu 4,2,4,8) > Text('Henüz talep bulunmuyor.', 12.5 muted)
      categories içindeki her (name, count) için:
        ReportRow(anahtar 'report-category-{name}', yazı name, değer count, fraction count / categoryMax, dokununca → showRecords(name, category name))
    · 14
    SampleNote('Raporlar, taleplerin güncel durumundan anlık hesaplanır.')
ReportCard(icon, title, trailing, children):
  Container(dolgu 12,12,8,6, renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz stretch):
    Padding(dolgu 2,0,6,8) > Row:
      Icon(icon, renk primaryDark, 18)
      · 6
      Expanded > Text(title, en çok satır 1, taşma ellipsis, 13.5/w800 ink)
      · 8
      Text(trailing, 12/w600 muted)
    …children
StackedBar(segments):
  filled = segments içinde 1. değeri > 0 olanlar
  Padding(dolgu yatay 4) > ClipRRect(yarıçap 6) > SizedBox(boy 12):
    filled boşsa:
      ColoredBox(renk softTint)
    değilse:
      Row:
        i, 0 ile filled sayısı arasında (filled sayısı hariç), her değer için:
          Expanded(pay filled (i. sıradaki) (1. değer)) > Container(dış boşluk sağ (i = filled sayısı - 1 ise 0, değilse 2), renk filled (i. sıradaki) (2. değer))
ReportRow(label, value, onTap, dot, fraction, share):
  InkWell(yarıçap 10, dokununca → onTap) > Padding(dolgu 4,7,0,7) > Row:
    dot varsa:
      Container(en 9, boy 9, renk dot, biçim circle)
      · 8
    Expanded(pay 5) > Text(label, en çok satır 1, taşma ellipsis, 13/w600 ink)
    fraction varsa:
      · 10
      Expanded(pay 4) > ClipRRect(yarıçap 4) > LinearProgressIndicator(değer fraction, en az boy 8, zemin softTint, renk primary)
    SizedBox(en 30) > Text('{value}', yazı hizası end, 14/w800 ink)
    share varsa:
      SizedBox(en 44) > Text(share, yazı hizası end, 12/w600 muted)
    Icon(chevron_right_rounded, 18, renk muted %55)
```
