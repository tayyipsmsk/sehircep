# 11 – Talep Yönetimi (Birim Yöneticisi)

**Amaç:** Birim Yöneticisinin kendi birimine gelen talepleri görmesini, ekip atamasını, biten işi onaylamasını ya da geri göndermesini sağlamak; bütün personel panellerinin ortak iskeletini kurmak.

**Bağlam:** P-3.2 süreç adımları, P-6.3 yetkiler, P-9.2 depoları. Gereksinimler: FR-4.1 – FR-4.5, BR-3, BR-4.

## Promptlar

### P-11.1 – Ortak talep havuzu

```text
lib/providers/operations_store.dart içinde ChangeNotifier'dan türeyen, tek örnekli OperationsStore sınıfını yaz. Personel
panellerinin ortak talep havuzudur: bildirimleri ve işlem geçmişini canlı izler, durum değişikliklerini Firestore'a yazar.
Dosya operation_ticket.dart'ı da dışa aktarsın.
- connect(AppUser user): oturum açan personelin görebildiği talepleri izlemeye başlar. disconnect(): oturum kapanınca bitirir.
- loading (bool): talepler ilk kez yükleniyor. error (String?): talepler ya da işlem geçmişi okunamadıysa açıklaması.
  retry(): hatadan sonra yeniden bağlanır.
- tickets (List<OperationTicket>) ve activities (List<OperationActivity>): yeniden eskiye.
- recentActivities(Iterable<OperationTicket> tickets, {int limit}) → List<OperationActivity>: panellerin "Son İşlemler"
  listesi. Verilen taleplerden en son işlem görenler, yeniden eskiye; her talep bir kez, son işlemiyle yer alır. limit
  varsayılan 5.
- ticketsFor(AppUser user) → List<OperationTicket>: kişinin görebildiği talepler (canViewTicket).
- ticketById(id) → OperationTicket?: silinmiş kayıt için null.
- Süreç adımları; hepsi Future<String?> döner (başarılıysa null, değilse gösterilecek açıklama). İsteğe bağlı by (AppUser?)
  verilirse yetki ve talebi görme hakkı burada da denetlenir; asıl denetim Security Rules'dadır:
  · assign(id, team, {by}): bildirimi team birimine atar.
  · start(id, {by}): görevi başlatır.
  · submitForApproval(id, note, {by, Uint8List? afterPhoto}): çalışma notunu ve varsa fotoğrafı yöneticiye gönderir.
  · approve(id, {by}): çalışmayı onaylayıp talebi kapatır; ekibin notu vatandaşa gösterilir.
  · returnForWork(id, note, {by}): düzeltme notuyla ekibe geri gönderir.
Kurallar:
- connect: viewAllTickets yetkisi varsa bütün bildirimler (watchAll) ve bütün işlemler; yoksa birimi bulunan ve
  viewDepartmentTickets ya da viewTeamTasks yetkisi olan kişi için birimininkiler (watchDepartment) ve o birimin işlemleri;
  ikisi de değilse hiçbir şey izlenmez. Vatandaşta boş kalır.
- Rapor, OperationTicket'a çevrilir: assignedTeam, durum received iken boş, sonra birimin adı; staffNote son "submitted",
  managerNote son "returned" işlem kaydının notudur.
- İşlem adları: received "Bildirim alındı", assigned "Ekibe atandı: {birim}", started "Saha çalışması başlatıldı",
  submitted "Yönetici onayına gönderildi", approved "Tamamlanma onaylandı", returned "Ekibe geri gönderildi", cancelled
  "Vatandaş iptal etti".
- Adımlar:
  | adım | yetki | önceki durum | yeni durum | işlem türü |
  | assign | assignTickets | received, assigned, inProgress, awaitingApproval | assigned | assigned |
  | start | workOnTasks | assigned | inProgress | started |
  | submitForApproval | workOnTasks | inProgress | awaitingApproval | submitted |
  | approve | reviewTickets | awaitingApproval | completed | approved |
  | returnForWork | reviewTickets | awaitingApproval | assigned | returned |
  Denetim sırası: birim ya da not (assign, submitForApproval, returnForWork), kaydın varlığı, by verildiyse yetki
  (canActOnTicket), durum, aynı birim. Sonra ReportRepository.apply çağrılır; AppFailure'ın açıklaması döner. by
  verilmezse yetki denetlenmez ve actorId boş yazılır; ekranlar her zaman oturumdaki kişiyi verir. approve, ekibin notunu
  resolutionNote olarak vatandaşa açar. Atama düğmesi ekranda yalnızca received ve assigned durumunda görünür (P-11.4).
- Redler: "Talep bulunamadı.", "Bu işlem için yetkiniz yok.", "Talebin durumu değişti; güncel durumu kontrol edin.",
  "Birim bulunamadı.", "Talep zaten {birim} biriminde.", "Lütfen yapılan iş için kısa bir not ekleyin.", "Düzeltme notu
  girin."
- Vatandaşa giden bildirim metinleri P-13.1 tablosundadır.
ReportTransition.from, tablodaki "önceki durum" sütunudur; iptal edilen bildirimler depodan gelmez (P-9.2).
Birim adı OrganizationStore.departmentNames'ten bulunur; bulunamazsa boş metindir. Talep seçilen birimdeyse (assignedTeam
aynı ad) "Talep zaten …" açıklaması döner. retry
yalnızca hatası olan akışları yeniler. Kendi birimine atama sınırı burada denetlenmez; ekrandaki birim listesi ve Security
Rules sağlar.

Bildirim metinleri: "Saha ekibi atandı" / "{başlık} ({adres}) için {birim} birimi görevlendirildi."; "Çalışma başladı" / "Ekip
{başlık} ({adres}) için çalışmaya başladı."; "Bildiriminiz çözüldü" / "{başlık} ({adres}) tamamlandı. Yapılan çalışmayı
bildirimin ayrıntısında görebilirsiniz."
```

### P-11.2 – Personel iskeleti ve talep bileşenleri

```text
lib/screens/staff/staff_shell.dart – vatandaş ekranıyla aynı görünüm dili; dört personel rolü de bunu kullanır.
- StaffTab, bir sekmeyi anlatan sınıftır: builder(context, select) sekmenin içeriğini kurar, select(int) başka sekmeye
  geçirir; badge sıfırdan büyükse simgenin üstünde görünür. StaffShell({user, tabs}): son sekme her zaman "Hesabım"dır.
  Üstte logo 32, uygulama adı 20/w800,
  rol unvanı etiketi (rol simgesi ve renginde, 11/w700; anahtar staff-role-title), sağda UserAvatar ("Hesabım" sekmesini
  açar). Altında yüklenirken 3 px çizgi ya da hata bandı. Sekmeler IndexedStack ile durumunu korur. Alt çubuk: seçili
  sekme primaryDark zemin, 14 yarıçap, yazı 10; sayı rozeti 0xFFC44843.
- StaffGreeting: "{selamlama}, {ad}" headlineMedium/w800 ve uzun tarih; sağda StaffInfoBadge (simge 24, başlık 12.5/w800
  iki satır, alt yazı 11).
- StaffHighlightCard: primaryDark → primary geçişli, 20 yarıçap; 40'lık simge kutusu, başlık 17/w800, açıklama 12.5; altında
  yan yana iki sayı kutusu (sayı 22/w800, ad 12, ok). compact ise dolgu 14, sayı 19.
- StaffStatusStrip: başlık 13/w800 (insights_rounded) ve ince çizgilerle ayrılmış üç sayı (renkli nokta, ad 11.5, sayı
  20/w800); her biri dokunulur.
- StaffSectionHeading(title, action): 19/w800 ve sağda bağlantı.
- StaffAccountView: "Hesabım" 24/w800, "Hesap bilgileriniz ve bu roldeki yetkileriniz"; ProfileHeaderCard (rol · birim);
  "Yetkilerim" listesi (check_circle_rounded; boşsa "Bu rol için tanımlı yetki yok."), "Yetkiler Sistem Yöneticisi
  tarafından rol ekranından belirlenir."; "Hesap ve gizlilik": "Şifre Değiştir", "Gizlilik ve İzinler"; çıkış düğmesi.

lib/screens/staff/operation_widgets.dart:
- operationStatusLabel ve rengi: received "Atama Bekliyor" 0xFFAD7005, assigned "Ekibe Atandı" 0xFF32698A, inProgress
  "İşlemde" primary, awaitingApproval "Onay Bekliyor" 0xFF795494, completed "Tamamlandı" 0xFF267B58, cancelled "İptal
  Edildi" muted. OperationStatusBadge: aynı renk, zemin %12, 11.5/w700.
- operationIcon kategoriye göre (P-9.4 simgeleri); operationDate "05.12.2026 · 14.30".
- OperationCard (16 yarıçap), OperationEmptyNotice, OperationActivityCard (42'lik simge, işlem adı 12/w700 primary, göreli
  zaman, başlık 15/w800, adres; kayıt yoksa "Kayıt artık bulunmuyor").
- OperationTicketHeader: simge 48, başlık 19/w800, kategori, durum. operationDetailLines: Konum, Açıklama ("Açıklama
  eklenmemiş."), Oluşturulma, Önceki bildirim.
- OperationMediaSection "Fotoğraf ve Konum": bildirim fotoğrafı 180 ya da yan yana "Öncesi"/"Sonrası" 150, harita 140, "Yol
  Tarifi".
- OperationProcessSteps: beş nokta – Alındı, Atandı, İşlemde, Onayda, Tamamlandı; geçilenlerde onay işareti.
- OperationSection (başlık 16/w800), OperationInfoLine, OperationNotice (simge, isteğe bağlı başlık ve renk),
  OperationActionBar (altta sabit), OperationActionButton.filled/.outlined (50 yükseklik, 18 yarıçap; busy iken gösterge).
Personel ekranları en çok 720 genişlik.
onLogout, context alan bir işlevdir; returnToLogin verilir. Üst çubuktaki profil düğmesi "Hesabım" sekmesini açar.
Sekme listesi değişince açık sekme etiketine (label) göre korunur; o sekme kalktıysa ilk sekme açılır.

StaffHighlightTile(key, count, label, onTap) ve StaffStatusItem(key, label, value, color, onTap) kartların kutularını tanımlar.
Talepler ilk kez okunurken çizginin ekran okuyucu adı "Talepler yükleniyor". operationStatusColor ve operationStatusLabel
bütün personel ekranlarında ortaktır.
operationIcon: Aydınlatma lightbulb_outline_rounded, Çöp & Temizlik delete_outline_rounded, Su & Kanal water_drop_outlined,
Park & Bahçe park_outlined, Sokak Hayvanı pets_outlined, diğerleri construction_outlined. Bilgi satırları: konum
location_on_outlined, açıklama description_outlined, tarih calendar_today_outlined, önceki bildirim history_rounded, yol
tarifi directions_outlined.
Hesabım satırları: lock_outline_rounded "Hesabınızın güvenliği için", shield_outlined "Uygulama izinleri ve yasal metinler".
Süreç noktasında check_rounded 14.
Rol etiketi dolgusu 7,3,9,3, yarıçap 99, zemin rengin %10'u. StaffStatusStrip'te sayılar arasındaki çizgi 1x34.

Bileşenlerin ve işlevlerin parametreleri:
staff_shell.dart:
- StaffTab({icon, label, builder, badge}): builder (context ve select(int) alan, bileşen döndüren işlev), badge (int,
  varsayılan 0: sıfırdan büyükse ikonun üstünde sayı olarak gösterilir).
- StaffShell({user, tabs}): tabs (List<StaffTab>: son sekme her zaman "Hesabım" olmalıdır; üstteki profil düğmesi onu
  açar).
- StaffGreeting({user, badge, showDate}): badge (Widget), showDate (bool, varsayılan true).
- StaffSectionHeading(title, {action, onAction}): action (String?), onAction (isteğe bağlı).
- StaffHighlightCard({icon, title, subtitle, tiles, compact}): tiles (List<StaffHighlightTile>), compact (bool,
  varsayılan false).
- StaffStatusStrip({title, items, compact}): items (List<StaffStatusItem>), compact (bool, varsayılan false: kısa
  ekranda başlık gizlenir ve boşluklar daralır).
- StaffStatusItem({key, label, value, color, onTap}): value (int).
- StaffAccountView({user, onLogout}): onLogout (context alan işlev).
- StaffInfoBadge({icon, title, subtitle}), StaffHighlightTile({key, count, label, onTap}).
operation_widgets.dart:
- operationStatusLabel(status) → String
- operationStatusColor(status) → Color
- operationIcon(ticket) → IconData
- operationDate(date) → String
- OperationCard({child, onTap, padding}): onTap (isteğe bağlı), padding (EdgeInsetsGeometry, varsayılan 14).
- OperationActivityCard({activity, ticket, onTap}): activity (OperationActivity), ticket (OperationTicket?).
- operationDetailLines(ticket) → List<Widget>
- OperationNotice({icon, text, title, color}): title (String?), color (Color?).
- OperationActionButton.filled ve OperationActionButton.outlined({icon, label, onPressed, busy}): busy (bool,
  varsayılan false: işlem kaydedilirken düğme kapanır ve gösterge döner).
- OperationStatusBadge(status), OperationEmptyNotice(text), OperationMediaSection({ticket}),
  OperationTicketHeader({ticket}), OperationProcessSteps({status}), OperationSection({title, children}),
  OperationInfoLine({icon, label, value}), OperationActionBar({children}).
```

### P-11.3 – Birim Yöneticisi paneli ve talep listesi

```text
lib/screens/manager/unit_manager_panel.dart – UnitManagerPanel({user, onLogout}). Sekmeler: "Ana sayfa" (home_rounded),
"Talepler" (format_list_bulleted_rounded, rozet: atama bekleyen), "Hesabım".

Ana sayfa: StaffGreeting (rozet: account_tree_outlined, birim adı, "Biriminiz"); StaffHighlightCard "Sizi bekleyen {n} iş" /
"Vatandaş talepleri yanıtınızı bekliyor." (iş yoksa "Bekleyen işiniz yok" / "Yeni talepler geldiğinde burada görünecek.");
kutular "Atama Bekleyen" ve "Onay Bekleyen"; viewStatistics yetkisi varsa "Birim durumu": Açık talep, İşlemde, Tamamlanan;
"Son İşlemler" ve "Tüm Talepler", son 5 kayıt ("Biriminizde henüz işlem bulunmuyor."). Her sayı süzülmüş listeyi açar.
Kısa ekranda (yükseklik / yazı ölçeği < 640) tarih gizlenir, kartlar sıkışır ve sayfanın tamamı kayar; diğerlerinde
yalnızca son işlemler kayar.

lib/screens/manager/manager_records_page.dart – TicketRecordsView (süzgeçli, aranabilir talep listesi) ve onu başlıkla
saran ManagerRecordsPage. "Talep, kategori, adres veya ekip ara", "{n} talep", kart: kategori 12,
başlık 15/w800, adres, durum etiketi, ekip ("Ekip atanmadı"). Giriş yazısı: "{birim} birimine gelen vatandaş talepleri",
"Bu birimin sorumlu olduğu talepler", "Bu kategorideki talepler" ya da "Vatandaşların arıza bildirimleri". Boşken "Talep
bulunamadı" / "Bu listede kayıt yok ya da aramanıza uyan kayıt bulunmuyor."

Birimi olmayan yöneticide rozet "Birim atanmadı". Simgeler: bekleyen iş pending_actions_rounded, iş yokken task_alt_rounded;
arama search_rounded, "Aramayı temizle" close_rounded; ekip groups_outlined, boş liste inbox_outlined.
Kutulardan açılan listelerin başlıkları: "Atama Bekleyen", "Onay Bekleyen", "Açık Talepler", "İşlemde", "Tamamlanan".

Bileşenlerin ve işlevlerin parametreleri:
unit_manager_panel.dart:
- UnitManagerPanel({user, onLogout}): onLogout (context alan işlev).
manager_records_page.dart:
- ManagerRecordsPage({title, status, onlyOpen, user, department, category}): status (OperationStatus?), onlyOpen
  (bool), department (String?: verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir), category (String?:
  verilirse yalnızca bu kategorideki talepler listelenir).
- TicketRecordsView({user, status, onlyOpen, department, category, title, intro}): status (OperationStatus?), onlyOpen
  (bool, varsayılan false), department (String?: verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir),
  category (String?: verilirse yalnızca bu kategorideki talepler listelenir), title (String?: verilirse listenin en
  üstünde büyük başlık olarak gösterilir), intro (String?: verilmezse listenin süzgecine göre yazılır).
```

### P-11.4 – Talep ayrıntısı

```text
lib/screens/manager/manager_ticket_detail.dart – ManagerTicketDetail({id, user}), başlık "Talep Detayı". Gözlemci de aynı
ekranı salt okunur kullanır.
- Sırasıyla başlık kartı, "Talep Bilgileri", "Fotoğraf ve Konum", "Ekip ve Süreç" (süreç noktaları, Görevli ekip – "Henüz
  atanmadı", Ekip notu, Yönetici notu). Atama ve onay yetkisi olmayana "Bu rol yalnızca görüntüleme yetkisine sahiptir;
  talepte değişiklik yapamaz."
- received ya da assigned iken "Ekip Görevlendir" / "Ekibi Değiştir": pencerede "Talebin kategorisine göre önerilen birim
  seçili gelir; gerekirse değiştirebilirsiniz.", "Görevli birim", "Vazgeç" / "Ekip Ata". Bütün talepleri görebilen her
  birime, diğerleri yalnızca kendi birimine atar. Sonuç "Talep {birim} birimine atandı."
- awaitingApproval iken "Tamamlanmayı Onayla" ("Tamamlanma onaylandı; talep kapatıldı.") ve "Ekibe Geri Gönder": zorunlu
  "Düzeltme notu", ipucu "Ekibin neyi tamamlaması gerektiğini yazın.", "Geri Gönder" ("Talep düzeltme notuyla ekibe geri
  gönderildi."). Not: "Onayladığınızda ekip notu ve çalışma fotoğrafı vatandaşa gösterilir."
- Kayıt yoksa "Talep bulunamadı." / "Vatandaş iptal etmiş ya da artık yetkiniz dışında olabilir."
- İşlem sürerken düğmeler kapalıdır.
Pencerede seçili gelen birim sırası: assignedTeam, suggestedDepartment(ticket), listedeki ilk birim (listede olan ilki).
Atama düğmesi
yalnızca atanabilecek başka bir birim varken çıkar. Sonuçlar ve hatalar SnackBar ile yazılır (önce hideCurrentSnackBar).

Simgeler: atama group_add_outlined, onay check_circle_outline, geri gönderme reply_outlined; görevli ekip
groups_outlined, ekip notu
engineering_outlined, yönetici notu note_alt_outlined; salt okunur bilgisi visibility_outlined; bulunamadı
search_off_rounded.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/11-ticket-management.md](../screens/11-ticket-management.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-11.1** Talep alındı → atandı → işlemde → onay → tamamlandı sırasıyla ilerler; adım atlanamaz.
- **AC-11.2** Son işlemler listesinde her talep bir kez, son işlemiyle yer alır.
- **AC-11.3** Liste birime, duruma, kategoriye ve aramaya göre süzülür.
- **AC-11.4** Yönetici yalnızca kendi biriminin taleplerini görür, atar ve onaylar.

## Kapsam Dışı

Kişiye görev atama (atama birim ekibine yapılır), öncelik puanı, toplu işlem.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-11.1 | `lib/providers/operations_store.dart` |
| P-11.2 | `lib/screens/staff/staff_shell.dart`, `lib/screens/staff/operation_widgets.dart` |
| P-11.3 | `lib/screens/manager/unit_manager_panel.dart`, `lib/screens/manager/manager_records_page.dart` |
| P-11.4 | `lib/screens/manager/manager_ticket_detail.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/operations_activity_test.dart`

- AC-11.2 Yeni işlem geçmişi son hareketleri en yeni önce tutar
- AC-11.2 Son İşlemler her talebi bir kez, son işlemiyle gösterir
- AC-11.2 Aynı birime yeniden atama kayıt oluşturmaz
- AC-11.2 Vatandaşın formda girdiği alanlar personele ulaşır

`test/operations_store_test.dart`

- AC-11.1 Vatandaşın bildirimi atanır, yapılır ve onaylanır
- AC-11.1 Durum değiştikçe bildirimin sahibine bildirim gider
- AC-11.1 Yönetici incelemeden görevi açıklamayla sahaya döndürebilir
- AC-11.1 Kaydedilemeyen işlem durumu değiştirmez ve nedenini bildirir
- AC-11.1 Personel yalnızca yetkisinin olduğu bildirimleri izler
- AC-11.1 Vatandaşın iptal ettiği bildirim personel listelerinden kalkar
- AC-11.1 Okuma hatası bildirilir, tekrar denenince talepler gelir

`test/ticket_records_test.dart`

- AC-11.3 Yönetici kategoriden önerilen birimi değiştirebilir
- AC-11.3 Atama sonrası bilgi verilir ve düğme ekibi değiştirmeye döner
- AC-11.3 Yönetici saha notunu görür ve tamamlanmayı onaylar
- AC-11.3 Kayıt aramasında Türkçe harf farkı gözetilmez ve ekip adı da aranır
- AC-11.3 Kayıt sayfasında yalnızca arama bulunur
- AC-11.3 Durum listesi işlemler ilerledikçe güncellenir
- AC-11.3 Vatandaş arıza ayrıntısındaki kaydedilen alanlar görünür

`test/unit_manager_panel_test.dart`

- AC-11.4 Birim Yöneticisi adıyla selamlanır, birimi ve marka görünür
- AC-11.4 Bekleyen işler kartı sayıyı gösterir ve atama listesini açar
- AC-11.4 İstatistik yetkisi kapalıysa birim durumu sayıları çıkmaz
- AC-11.4 Birim durumu kutuları ilgili listeyi açar
- AC-11.4 Talepler sekmesi yalnızca birimin taleplerini listeler, tür seçimi göstermez
- AC-11.4 Son işlemlerden talep detayı açılır, tüm talepler sekmeye gider
- AC-11.4 Hesabım sekmesi rolün yetkilerini gösterir ve çıkış yapar
- AC-11.4 Panel küçük ekranlarda ve büyük yazıda taşmaz
