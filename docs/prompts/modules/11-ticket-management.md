# 11 – Talep Yönetimi (Birim Yöneticisi)

**Amaç:** Birim Yöneticisinin kendi birimine gelen talepleri görmesini, ekip atamasını, biten işi onaylamasını ya da geri göndermesini sağlamak; bütün personel panellerinin ortak iskeletini kurmak.

**Bağlam:** P-3.2 süreç adımları, P-6.3 yetkiler, P-9.2 depoları. Gereksinimler: FR-4.1 – FR-4.5, BR-3, BR-4.

## Promptlar

### P-11.1 – Ortak talep havuzu

```text
// lib/providers/operations_store.dart
// dışa aktarır (export): models/operation_ticket.dart
// Personel panellerinin ortak talep havuzu. Arıza bildirimleri ve işlem geçmişi Firestore'dan canlı izlenir;
// durum değişiklikleri oraya yazılır ve talebin sahibine bildirim olarak gider.
class OperationsStore extends ChangeNotifier {
  static final OperationsStore instance = OperationsStore._();
  // Talepler ilk kez yükleniyor.
  bool get loading => _reports?.loading ?? false;
  // Talepler ya da işlem geçmişi okunamadıysa açıklaması.
  String? get error;
  // Hatadan sonra yeniden bağlanır.
  void retry();
  // Oturum açan personelin görebildiği talepleri izlemeye başlar: tüm talepleri görme yetkisi olan
  // herkesinkini, diğerleri kendi birimininkini izler.
  void connect(AppUser user);
  // Oturum kapanınca izlemeyi bitirir.
  void disconnect();
  // Arıza bildirimleri, yeniden eskiye.
  List<OperationTicket> get tickets => _tickets;
  // Son işlemler, yeniden eskiye.
  List<OperationActivity> get activities => _activities;
  // Panellerin "Son İşlemler" listesi: [tickets] içinden en son işlem görenler, yeniden eskiye. Her talep bir
  // kez, son işlemiyle yer alır.
  List<OperationActivity> recentActivities(Iterable<OperationTicket> tickets, { int limit = 5});
  // Kullanıcının görebildiği talepler.
  List<OperationTicket> ticketsFor(AppUser user) => _tickets.where((t) => canViewTicket(user,
      t)).toList(growable: false);
  // Silinmiş kayıtlar için `null` döner.
  OperationTicket? ticketById(String id);
  // Arıza bildirimini [team] birimine atar. Başarılıysa `null`, değilse kullanıcıya gösterilecek açıklama
  // döner; diğer işlemler de aynı şekilde çalışır. [by] verilirse yetkisi ve talebi görme hakkı burada da
  // kontrol edilir; asıl denetim Firestore güvenlik kurallarındadır.
  Future<String?> assign(String id, String team, {AppUser? by});
  Future<String?> start(String id, {AppUser? by});
  // Çalışma notunu ve varsa çalışma sonrası fotoğrafı yöneticiye gönderir.
  Future<String?> submitForApproval(String id, String note, { AppUser? by, Uint8List? afterPhoto});
  // Çalışmayı onaylayıp talebi kapatır; ekibin notu vatandaşa gösterilir.
  Future<String?> approve(String id, {AppUser? by});
  Future<String?> returnForWork(String id, String note, {AppUser? by});
}

- connect: viewAllTickets → bütün bildirimler; kendi birimi ya da ekibi yetkisi → yalnızca birimininkiler; diğerlerinde
  hiçbir şey izlenmez. Vatandaşta boş kalır.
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
  verilmezse yetki denetlenmez ve actorId boş yazılır; ekranlar her zaman by: user verir. approve, ekibin notunu
  resolutionNote olarak vatandaşa açar. Atama düğmesi ekranda yalnızca received ve assigned durumunda görünür (P-11.4).
- Redler: "Talep bulunamadı.", "Bu işlem için yetkiniz yok.", "Talebin durumu değişti; güncel durumu kontrol edin.",
  "Birim bulunamadı.", "Talep zaten {birim} biriminde.", "Lütfen yapılan iş için kısa bir not ekleyin.", "Düzeltme notu
  girin."
- Vatandaşa giden bildirim metinleri P-13.1 tablosundadır.
connect: birimi bulunamayan kullanıcı (viewAllTickets yetkisi yoksa) hiçbir bildirimi izlemez.
ReportTransition.from, tablodaki "önceki durum" sütunudur; iptal edilen bildirimler depodan gelmez (P-9.2).
Birim adı OrganizationStore.departmentNames'ten bulunur; bulunamazsa boş metindir. "Talep zaten …" denetimi: assignedTeam == ad. retry yalnızca hatası olan akışları
yeniler. Kendi birimine atama sınırı burada denetlenmez; ekrandaki birim listesi ve Security Rules sağlar.
connect: viewAllTickets yetkisi varsa watchAll ve bütün işlemler; yoksa birimi bulunan ve viewDepartmentTickets ya da viewTeamTasks
yetkisi olan kişi için watchDepartment ve o birimin işlemleri; ikisi de değilse hiçbir şey izlenmez.

Bildirim metinleri: "Saha ekibi atandı" / "{başlık} ({adres}) için {birim} birimi görevlendirildi."; "Çalışma başladı" / "Ekip
{başlık} ({adres}) için çalışmaya başladı."; "Bildiriminiz çözüldü" / "{başlık} ({adres}) tamamlandı. Yapılan çalışmayı
bildirimin ayrıntısında görebilirsiniz."
```

### P-11.2 – Personel iskeleti ve talep bileşenleri

```text
lib/screens/staff/staff_shell.dart – vatandaş ekranıyla aynı görünüm dili; dört personel rolü de bunu kullanır.
- StaffTab({icon, label, builder(context, select), badge}); StaffShell({user, tabs}): üstte logo 32, uygulama adı 20/w800,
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
onLogout türü ValueChanged<BuildContext>'tir (returnToLogin verilir). Üst çubuktaki profil düğmesi "Hesabım" sekmesini açar.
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

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/staff/staff_shell.dart
- StaffTab({required IconData icon, required String label, required Widget Function(BuildContext context,
  ValueChanged<int> select) builder, int badge = 0}) → Personel panellerinin (Birim Yöneticisi, Saha Ekibi, Sistem
  Yöneticisi, Gözlemci) ortak iskeleti.
        badge: Sıfırdan büyükse ikonun üstünde sayı olarak gösterilir.
- StaffShell({required AppUser user, required List<StaffTab> tabs})
        tabs: Son sekme her zaman "Hesabım" olmalıdır; üstteki profil düğmesi onu açar.
- StaffGreeting({required AppUser user, required Widget badge, bool showDate = true}) → Vatandaş ana sayfasındaki gibi
  günün saatine göre selamlama ve tarih; sağda rolün kısa bilgi kartı (ör. birim adı).
- StaffInfoBadge({required IconData icon, required String title, required String subtitle}) → Selamlamanın yanındaki
  küçük bilgi kartı (Vatandaş'taki hava durumu kartıyla aynı biçim).
- StaffSectionHeading(String title, {String? action, VoidCallback? onAction}) → Ana sayfalardaki bölüm başlığı; isteğe
  bağlı sağda bir bağlantı.
- StaffHighlightCard({required IconData icon, required String title, required String subtitle, required
  List<StaffHighlightTile> tiles, bool compact = false}) → Ana sayfanın en üstündeki koyu yeşil kart: rolün sizden
  beklenen asıl işini sayılarla gösterir; kutulara dokununca ilgili liste açılır.
- StaffHighlightTile({required Key key, required int count, required String label, required VoidCallback onTap}) →
  StaffHighlightCard içindeki sayı kutusu.
- StaffStatusStrip({required String title, required List<StaffStatusItem> items, bool compact = false}) → Ana
  sayfalardaki sayı şeridi; Vatandaş ana sayfasındaki döviz şeridi düzeninde, ince çizgilerle ayrılmış ve
  dokunulabilir değerler.
        compact: Kısa ekranda başlık gizlenir ve boşluklar daralır.
- StaffStatusItem({required Key key, required String label, required int value, required Color color, required
  VoidCallback onTap}) → StaffStatusStrip içindeki bir değer.
- StaffAccountView({required AppUser user, required ValueChanged<BuildContext> onLogout}) → Tüm personel rollerinin
  "Hesabım" sekmesi: kişi kartı, rolün yetkileri, şifre ve gizlilik ayarları, çıkış.
lib/screens/staff/operation_widgets.dart
- String operationStatusLabel(OperationStatus status) → Personel panellerinin talep ve görev ekranlarında ortak
  kullanılan parçalar: durum adı ve rengi, kartlar, detay bölümleri, fotoğraf ve harita, işlem düğmeleri.
- Color operationStatusColor(OperationStatus status) → Her durumun panelde, listede ve detayda aynı kalan rengi.
- IconData operationIcon(OperationTicket ticket) → Talebin kategorisine göre ikon.
- String operationDate(DateTime date) → "01.01.2026 · 09.00" biçiminde tarih ve saat.
- OperationStatusBadge(OperationStatus status) → Renkli, yuvarlak durum etiketi.
- OperationCard({required Widget child, VoidCallback? onTap, EdgeInsetsGeometry padding = const EdgeInsets.all(14)}) →
  Beyaz, ince kenarlı ve dokunulabilir kart.
- OperationEmptyNotice(String text) → Panel ve listelerdeki boş durum yazısı.
- OperationActivityCard({required OperationActivity activity, required OperationTicket? ticket, required VoidCallback
  onTap}) → Son işlemler listesindeki kart: işlem adı, zamanı, talep ve adresi.
- List<Widget> operationDetailLines(OperationTicket ticket) → Arıza bildiriminin detay satırları.
- OperationMediaSection({required OperationTicket ticket}) → Bildirimin fotoğrafları ve haritadaki yeri; saha ekibi
  buradan yol tarifi alır.
- OperationTicketHeader({required OperationTicket ticket}) → Detay ekranlarının üstündeki başlık kartı: ikon, başlık,
  kategori, durum.
- OperationProcessSteps({required OperationStatus status}) → Süreç çizgisi: Alındı → Atandı → İşlemde → Onayda →
  Tamamlandı adımları.
- OperationSection({required String title, required List<Widget> children}) → Başlıklı beyaz detay bölümü.
- OperationInfoLine({required IconData icon, required String label, required String value}) → İkon, küçük etiket ve
  değerden oluşan detay satırı.
- OperationNotice({required IconData icon, required String text, String? title, Color? color}) → Detay ekranlarındaki
  bilgi kutusu: salt okunur uyarısı, yönetici notu, görevin durumu gibi.
- OperationActionBar({required List<Widget> children}) → Ekranın altında sabit duran işlem düğmeleri.
- OperationActionButton.filled({required IconData icon, required String label, required VoidCallback onPressed, bool
  busy = false}) | OperationActionButton.outlined({required IconData icon, required String label, required
  VoidCallback onPressed, bool busy = false}) → Alt işlem çubuğundaki dolu veya çerçeveli düğme.
        busy: İşlem kaydedilirken düğme kapanır ve gösterge döner.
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

lib/screens/manager/manager_records_page.dart – TicketRecordsView(user, status, onlyOpen, department, category, title,
intro) ve onu başlıkla saran ManagerRecordsPage. "Talep, kategori, adres veya ekip ara", "{n} talep", kart: kategori 12,
başlık 15/w800, adres, durum etiketi, ekip ("Ekip atanmadı"). Giriş yazısı: "{birim} birimine gelen vatandaş talepleri",
"Bu birimin sorumlu olduğu talepler", "Bu kategorideki talepler" ya da "Vatandaşların arıza bildirimleri". Boşken "Talep
bulunamadı" / "Bu listede kayıt yok ya da aramanıza uyan kayıt bulunmuyor."

Birimi olmayan yöneticide rozet "Birim atanmadı". Simgeler: bekleyen iş pending_actions_rounded, iş yokken task_alt_rounded;
arama search_rounded, "Aramayı temizle" close_rounded; ekip groups_outlined, boş liste inbox_outlined.
Kutulardan açılan listelerin başlıkları: "Atama Bekleyen", "Onay Bekleyen", "Açık Talepler", "İşlemde", "Tamamlanan".

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/manager/unit_manager_panel.dart
- UnitManagerPanel({required AppUser user, required ValueChanged<BuildContext> onLogout}) → Birim Yöneticisinin
  paneli.
lib/screens/manager/manager_records_page.dart
- ManagerRecordsPage({required String title, required OperationStatus? status, required bool onlyOpen, required
  AppUser user, String? department, String? category}) → Özet kutusundan açılan, yalnızca seçilen durumdaki kayıtları
  gösteren sayfa.
        department: Verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir.
        category: Verilirse yalnızca bu kategorideki talepler listelenir (raporlar).
- TicketRecordsView({required AppUser user, OperationStatus? status, bool onlyOpen = false, String? department,
  String? category, String? title, String? intro}) → Aranabilir talep listesi.
        department: Verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir.
        category: Verilirse yalnızca bu kategorideki talepler listelenir.
        title: Verilirse listenin en üstünde büyük başlık olarak gösterilir (sekmeler).
        intro: Verilmezse listenin süzgecine göre yazılır.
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
Pencerede seçili gelen birim sırası: assignedTeam, suggestedDepartment(ticket), listedeki ilk birim (listede olan ilki). Atama düğmesi
yalnızca atanabilecek başka bir birim varken çıkar. Sonuçlar ve hatalar SnackBar ile yazılır (önce hideCurrentSnackBar).

Simgeler: atama group_add_outlined, onay check_circle_outline, geri gönderme reply_outlined; görevli ekip groups_outlined, ekip notu
engineering_outlined, yönetici notu note_alt_outlined; salt okunur bilgisi visibility_outlined; bulunamadı
search_off_rounded.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/manager/manager_ticket_detail.dart
- ManagerTicketDetail({required String id, required AppUser user}) → Yönetici, birim yöneticisi ve gözlemcinin açtığı
  talep ayrıntısı.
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
