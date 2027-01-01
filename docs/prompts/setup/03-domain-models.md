# 03 – Veri Modelleri

**Amaç:** Uygulamanın kavramlarını (kullanıcı, bildirim, talep, cenaze, ulaşım, şehir içeriği) değişmez Dart sınıflarıyla tanımlamak.

**Bağlam:** P-1.5 yardımcıları ve [04 – Veritabanı Tasarımı](../../04-database-design.md). Modeller Firestore paketini bilmez; belge ↔ model çevirisi depolardadır.

## Promptlar

Bütün sınıflar değişmezdir (immutable): alanlar final, kurucular const ve adlandırılmış parametrelidir. Türü yazılmayan alan metindir (String); türünün sonunda `?` olan alan boş olabilir. Varsayılanı yazılmayan ve boş olamayan alan zorunludur (required).

### P-3.1 – Kullanıcı, rol ve yetki

```text
lib/models/user_role.dart içinde iki enum yaz.

UserRole: her değerin label ve description metni vardır. roles koleksiyonunun belge kimlikleri bu adlarla aynıdır.
| değer | label | description |
| systemAdmin | Sistem Yöneticisi | Kullanıcı, rol ve birim yönetimi; tüm talepler |
| unitManager | Birim Yöneticisi | Yalnızca kendi biriminin taleplerini yönetir |
| fieldTeam | Saha Ekibi | Yalnızca kendi ekibine atanan görevleri yürütür |
| citizen | Vatandaş | Talep oluşturur, destekler, kendi kayıtlarını görür |
| observer | Gözlemci | Rapor ve istatistikleri okur, değişiklik yapamaz |
- needsDepartment getter'ı: unitManager ve fieldTeam için doğru; bu roller bir birime bağlı olmak zorundadır.

Permission: işlem bazında yetkiler; her değerin label ve group metni vardır. Ekranlar ve OperationsStore yalnızca bu listeye
bakarak karar verir, rol adına göre dağınık denetim yapılmaz.
| değer | label | group |
| viewAllTickets | Tüm talepleri görüntüleme | Talepler |
| viewDepartmentTickets | Kendi biriminin taleplerini görüntüleme | Talepler |
| viewTeamTasks | Kendi ekibine atanan görevleri görüntüleme | Talepler |
| assignTickets | Talebi ekibe atama | Talepler |
| reviewTickets | Tamamlanmayı onaylama / ekibe geri gönderme | Talepler |
| workOnTasks | Görevi başlatma / onaya gönderme | Talepler |
| createRequests | Arıza ve vefat bildirimi yapma | Vatandaş işlemleri |
| supportReports | Bildirimi destekleme | Vatandaş işlemleri |
| viewStatistics | Operasyon özeti ve istatistikleri görüntüleme | Raporlama |
| manageUsers | Kullanıcı yönetimi | Yönetim |
| manageRoles | Rol ve yetki yönetimi | Yönetim |
| manageDepartments | Birim ve ekip yönetimi | Yönetim |
| manageNotices | Cenaze duyurularını kaldırma | Yönetim |

lib/models/app_user.dart içinde oturum açmış ya da yönetim ekranında listelenen kullanıcıyı anlatan AppUser sınıfını yaz;
dosya user_role.dart'ı da dışa aktarsın.
Alanlar: id, name, email, role (UserRole), department (String?: Birim Yöneticisinin yönettiği birim, Saha Ekibinin bağlı
olduğu ekip; birimi olmayan saha görevlisi bütün ekiplerin görevlerini görür), active (bool, varsayılan true).
- copyWith (id hariç tüm alanlar); birimi boşaltmak için ayrıca clearDepartment (bool, varsayılan false) alır.

lib/models/department.dart içinde belediye birimini anlatan Department sınıfını yaz.
Alanlar: id (departments belgesinin kimliği), name, order (int, varsayılan 0: listelenme sırası). Her birimin tek bir saha
ekibi vardır ve ekip birimin adını taşır.
- departmentSlug(name) → String: birim adından belge kimliği üretir. Türkçe harfleri sadeleştirip küçültür, sözcükleri "-"
  ile birleştirir, "ve" sözcüğünü atlar: "Su ve Kanalizasyon" → su-kanalizasyon. Hiçbir şey kalmazsa "birim" döner.

lib/models/profile_details.dart içinde bildirim konularını ve profildeki ek bilgileri yaz.
NotificationTopic enum'u; her değerin title ve description metni vardır:
| değer | title | description | varsayılan |
| requestStatus | Talep durumu | Başvuru ve taleplerinizle ilgili durum güncellemeleri. | açık |
| announcements | Duyuru ve kesintiler | Önemli duyurular, planlı çalışmalar ve kesintiler. | açık |
| events | Etkinlikler | Belediyenin düzenlediği etkinlikler ve faaliyetler. | kapalı |
| nearby | Yakınımdaki gelişmeler | Çevrenizdeki belediye çalışmaları ve gelişmeler. | açık |
ProfileDetails: kullanıcının users belgesindeki ek bilgiler; ad ve e-posta oturumdaki kullanıcıda durur.
Alanlar: phone (varsayılan boş), district (varsayılan boş), notifications (her konu için açık/kapalı, Map<NotificationTopic,
bool>; varsayılanı tablodaki değerleri tutan static defaultNotifications).
- isOn(NotificationTopic topic) → bool: konu açık mı; kayıtta yoksa kapalı sayılır.
- enabledCount getter'ı: açık konu sayısı.
- copyWith (tüm alanlar).
```

### P-3.2 – Bildirim ve talep

```text
Aynı kayıt iki açıdan modellenir: vatandaş için Report, personel için OperationTicket.

lib/models/operation_ticket.dart
- OperationStatus enum'u: received, assigned, inProgress, awaitingApproval, completed, cancelled. cancelled, vatandaşın
  ekip atanmadan iptal ettiği bildirimdir; yalnızca kendi İşlemlerim listesinde kalır, haritada ve personel ekranlarında
  bulunmaz. Static process listesi, personelin yürüttüğü ilk beş adımı sırasıyla verir.
- OperationActivity: panellerdeki "Son İşlemler" listesinin bir satırı. Alanlar: ticketId, label, time (DateTime).
- OperationTicket: bildirimin personel ekranlarındaki görünümü. Alanlar: id, title, category, address, description,
  createdAt (DateTime), status (OperationStatus), assignedTeam, staffNote, managerNote, previousReportTitle (String?),
  department (varsayılan boş: kategorinin bağlı olduğu ya da talebin atandığı birimin adı), location (LatLng?), hasPhoto
  (bool, varsayılan false), hasAfterPhoto (bool, varsayılan false).

lib/models/ticket_activity.dart – her işlem ticket_activities koleksiyonuna bir kayıt ekler; kayıt değişmez ve silinmez.
- TicketActivityType enum'u: received, assigned, started, submitted, approved, returned, cancelled (bildirimi yapan
  vatandaş vazgeçti).
- TicketActivity. Alanlar: id, ticketId, type (TicketActivityType), departmentId (işlem yapıldığında sorumlu olan birim),
  actorId, note (varsayılan boş: ekibin çalışma notu ya da yöneticinin düzeltme notu, yalnızca personel okur), createdAt
  (DateTime).

lib/models/report.dart – dosya LatLng'yi (latlong2) ve OperationStatus'u da dışa aktarsın.
- ReportCategory: report_categories belgesi. Alanlar: id, name, description, departmentId (bu kategorideki bildirimlerin
  iletildiği birim), order (int, varsayılan 0).
- ReportStage enum'u: vatandaşın gördüğü aşama; label metinleriyle open "Açık", inProgress "İnceleniyor", resolved
  "Çözüldü", cancelled "İptal Edildi". Static onMap listesi haritada gösterilen ilk üç aşamadır.
- ReactionKind enum'u: support (açık bildirime destek), like (çözülen bildirime beğeni). Her kişi her tepkiyi bir kez verir.
- ReportPhotoKind enum'u: before (vatandaşın bildirimi), after (ekibin çalışması).
- Report: reports belgesi. Haritada herkese açık olduğundan vatandaşın adı, telefonu ve personelin iç notları tutulmaz.
  Alanlar: id, ownerId (bildirimi yapan vatandaş), categoryId, category, title, address, location (LatLng), departmentId
  (önce kategorinin birimi, atamadan sonra atanan birim), note (varsayılan boş), status (OperationStatus, varsayılan
  received), supportCount ve likeCount (int, varsayılan 0), hasPhoto ve hasAfterPhoto (bool, varsayılan false),
  resolutionNote (varsayılan boş: yönetici onaylayınca vatandaşa gösterilen ekip notu), previousReportTitle (String?),
  createdAt (DateTime), completedAt (DateTime?).
  · stage getter'ı ve statusLabel({bool own}) → String. Bildirimi yapan kişi (own) sürecin ayrıntısını da görür; own false
    ise stage.label yazılır:
    | status | stage | statusLabel (own: true) |
    | received | open | "Alındı" |
    | assigned | inProgress | "Saha ekibine atandı" |
    | inProgress, awaitingApproval | inProgress | "İnceleniyor" |
    | completed | resolved | "Çözüldü" |
    | cancelled | cancelled | "İptal Edildi" |
  · isResolved: durum completed; isCancelled: durum cancelled.
  · canCancel: durum received; kişi, ekip atanana kadar vazgeçebilir.
  · reaction getter'ı: çözülen bildirimde like, diğerlerinde support.
  · countOf(ReactionKind kind) → int: like için likeCount, support için supportCount.
- ReportDraft: bildirim formunun gönderdiği bilgiler. Alanlar: categoryId, address, location (LatLng), photo (Uint8List:
  P-9.1 ile küçültülmüş JPEG), note (varsayılan boş), previousReportTitle (String?). Kategori adı ve sorumlu birim kayıt
  sırasında report_categories belgesinden alınır.

lib/models/report_transition.dart içinde bir bildirimdeki durum değişikliğini anlatan ReportTransition sınıfını yaz. Yeni
durum, işlem kaydı ve vatandaşa giden bildirim birlikte yazılır.
Alanlar: reportId, from (Set<OperationStatus>: işlemin yapılabildiği durumlar; kayıt başka bir duruma geçmişse işlem
uygulanmaz), to (OperationStatus), type (TicketActivityType), actorId, departmentId (String?: yalnızca atamada, yeni sorumlu
birim), note (varsayılan boş: personelin iç notu, yalnızca işlem kaydına yazılır), resolutionNote (String?: onayda vatandaşa
gösterilecek ekip notu), afterPhoto (Uint8List?: ekibin çalışma sonrası fotoğrafı), notice (isteğe bağlı kayıt: kind
NotificationKind, title, body; vatandaşa gidecek bildirim, null ise gönderilmez).
- İkinci kurucu ReportTransition.cancel({reportId, actorId}): vatandaşın iptali. from yalnızca received, to ve type
  cancelled; diğer alanlar boştur.

lib/models/app_notification.dart
- NotificationKind enum'u; her değerin label, icon (IconData) ve color (Color) alanı vardır:
  | değer | label | icon | color |
  | requestStatus | Talep | assignment_turned_in_outlined | 0xFF0C6E73 |
  | fieldTeam | Saha ekibi | engineering_outlined | 0xFFB7791F |
  | announcement | Duyuru | campaign_outlined | 0xFF2F6FB0 |
  relatesToRequest getter'ı: announcement dışındakiler kullanıcının kendi işlemleriyle ilgilidir.
- AppNotification: notifications belgesi, yalnızca alıcısı okur. Alanlar: id (varsayılan boş), kind (NotificationKind),
  title, body, createdAt (DateTime), reportId (String?: ilgili arıza kaydı), read (bool, varsayılan false).
```

### P-3.3 – Cenaze

```text
lib/models/cemetery.dart – dosya LatLng'yi (latlong2) de dışa aktarsın.
- Cemetery: cemeteries belgesi. Alanlar: id, name, address (varsayılan boş), location (LatLng).
  · Static reach sabiti 3000 metre: mezarlığın merkezinden sınırlarına kadar kabul edilen uzaklık.
  · contains(LatLng point) → bool: nokta merkeze en çok reach kadar uzaksa doğru. Şehrin başka bir yerinin yanlışlıkla mezar
    yeri olarak kaydedilmesini önler.
  · graveProblem(LatLng point) → String?: seçilen yerin neden mezar yeri olamayacağı; uygunsa null. Mezarlığın dışındaysa
    "Seçtiğiniz yer {name} dışında görünüyor."; merkezin 1 metre yakınındaysa (iğne hiç oynatılmamışsa) "Burası mezarlığın
    orta noktası. İğneyi mezarın üzerine getirin."
- Grave: graves belgesi. Alanlar: id, name, cemeteryId, cemetery (mezarlığın adı), burialDate (DateTime), location (LatLng).
  Yakınlık, telefon ya da kimlik numarası tutulmaz.

lib/models/funeral_plan.dart – dosya cemetery.dart'ı da dışa aktarsın.
- funeralPrayers sabiti: "Sabah", "Öğle", "Cuma", "İkindi", "Akşam", "Yatsı".
- FuneralPlan: cenaze programı. Alanlar: at (DateTime: namazın günü ve saati), prayer, mosque, cemetery (Cemetery: defin yeri).
  · prayerText getter'ı: "İkindi namazı · Merkez Camii" biçiminde.
  · dayReached(DateTime now) → bool: cenaze günü (saatine bakılmadan) gelmiş mi; mezar yeri daha önce kaydedilemez.

lib/models/death_notice.dart – dosya funeral_plan.dart'ı da dışa aktarsın.
- NoticeStage enum'u, label metinleriyle: planPending "Program Bekleniyor", announced "Duyuru Yayında", graveSaved "Mezar
  Yeri Kayıtlı".
- DeathNoticeDraft: formda girilen bilgiler. Alanlar: name (vefat edenin adı soyadı), plan (FuneralPlan?: henüz belli değilse
  null), condolence (varsayılan boş: taziye adresi, isteğe bağlı).
- DeathNotice: DeathNoticeDraft'tan türer; death_notices belgesi ve herkese açık cenaze duyurusudur, bu yüzden bildirenin adı
  ve telefonu bulunmaz. Ek alanlar: id, ownerId (bildiren vatandaş; programı ve mezar yerini yalnızca o ekler), createdAt
  (DateTime), graveLocation (LatLng?: mezarın işaretlenen yeri).
  · stage getter'ı: mezar yeri varsa graveSaved, yoksa program varsa announced, ikisi de yoksa planPending.
  · canSaveGrave(DateTime now) → bool: program belliyse ve cenaze günü geldiyse doğru.
- currentNotices(List<DeathNotice> all, DateTime now) → List<DeathNotice>: bugünün başından itibaren olan programlı duyurular
  tarihe göre artan sırada, ardından programı olmayanlar geldikleri sırayla. Geçmiş törenler alınmaz.
```

### P-3.4 – Ulaşım

```text
lib/models/transit.dart – dosya LatLng'yi (latlong2) de dışa aktarsın. Saatler günün dakikası olarak tutulur (06.30 → 390).

- TransitStop: transit_stops belgesi. Alanlar: id, name, location (LatLng). Kimliği aynı olan iki durak eşittir.
- LineStop: hattın bir durağı ve kalkıştan kaç dakika sonra oraya varıldığı; adlı alanlı kayıttır (record): stop
  (TransitStop), minutes (int).
- TransitLine: transit_lines belgesi. Alanlar: id, number, name, route (List<LineStop>: gidiş yönündeki en az iki durak),
  firstDeparture ve lastDeparture (int: kalkış durağından ilk ve son sefer, iki yönde aynı), headwayMinutes (int: seferler
  arası dakika).
  · stopsFor({bool returnTrip}) → List<TransitStop>: seçilen yöndeki durak sırası; dönüşte ters çevrilir.
  · directionLabel({bool returnTrip}) → String: aracın gittiği son durak, ör. "Bahçelievler yönü".
  · departuresByHour getter'ı (Map<int, List<int>>): ilk seferden son sefere headwayMinutes aralığıyla kalkışlar, saate göre
    gruplu: 6 → 30, 45; 7 → 0, 15 … Saat, dakikanın 60'a tam bölümüdür; gece yarısından sonrası 24, 25 … olarak kalır.
  · nextArrivals(TransitStop stop, {bool returnTrip, DateTime now, int count, bool includeLastStop}) → List<DateTime>: aracın
    durağa now ve sonrasındaki ilk count (varsayılan 2) gelişi. Dün, bugün ve yarının kalkışları hesaba katılır (gece
    yarısını geçen sefer kaçmasın). Dönüşte süre, toplam süreden durağın gidiş süresi çıkarılarak bulunur. Hat duraktan
    geçmiyorsa liste boştur. Son durakta otobüse binilemediğinden oraya geliş yalnızca includeLastStop (varsayılan false)
    ile yazılır.
  · busesAt(DateTime now, {bool returnTrip}) → List<MovingBus>: o anda bu yönde yolda olan bütün otobüsler, en öndekinden
    başlayarak. Araçlarda konum cihazı olmadığından yerleri sefer saatlerinden hesaplanır: kalkışı ile son durağa varışı
    arasındaki her sefer bir otobüstür; yeri, içinde bulunduğu iki durağın arasında geçen süreyle orantılıdır. Kalkış anı
    dahil, son durağa varış anı hariçtir. Tam duraktayken sıradaki durak bir sonrakidir.
- MovingBus: yoldaki otobüs. Alanlar: line (TransitLine), returnTrip (bool), departure (DateTime: kalkış), nextIndex (int:
  sıradaki durağın gidilen yöndeki sırası, en az 1), nextStop (TransitStop), location (LatLng).
  · id getter'ı: hattın kimliği, yönü ve kalkış saati "-" ile birleşir; otobüsü öbürlerinden ayırır.
  · arrivalAt(TransitStop stop) → DateTime: durağa varış saati.
- StopArrival: bir durağa gelen hat; adlı alanlı kayıttır: line (TransitLine), returnTrip (bool), times (List<DateTime>).
- TransitNetwork: şehrin bütün durakları ve hatları. Alanlar: stops (List<TransitStop>), lines (List<TransitLine>).
  · stopsMatching(query) → List<TransitStop>: adında aranan geçen duraklar; Türkçe harf farkı aranmaz (searchKey).
  · linesMatching(query) → List<TransitLine>: numarası, adı ya da duraklarından biri eşleşen hatlar.
  · linesAt(TransitStop stop) → List<TransitLine>: duraktan geçen hatlar.
  · nearestTo(LatLng point): kuş uçuşu en yakın durak ve uzaklığı (stop, meters double); durak yoksa null.
  · arrivalsAt(TransitStop from, {TransitStop? to, DateTime now}) → List<StopArrival>: durağa gelen hatlar, en yakın varıştan
    başlayarak; to verilirse yalnızca o durağa giden yön kalır. from hattın son durağıysa o yön listeye girmez.
  · busesTowards(TransitStop from, {TransitStop? to, DateTime now}) → List<MovingBus>: arrivalsAt sırasındaki hatların, durağa
    yaklaşan ve orayı henüz geçmemiş bütün otobüsleri (nextIndex, biniş durağının sırasından büyük değil); yeniden
    sıralanmaz. to verilirse yalnızca o durağa gidenler.
- clockLabel(int minutes) → String: "06.30" biçiminde sefer saati; 24.00 ve sonrası günün başından yazılır.

lib/models/transit_card.dart – tutarlar kuruştur.
- TransitCard: transit_cards belgesi. Alanlar: id, ownerId, number, balance (int).
  · Static sabitler: numberLength 10 (yanlışlıkla 16 haneli banka kartı numarası girilemesin diye ondan kısadır), maxBalance
    500000, minTopUp 1000, maxTopUp 100000.
  · maskedNumber getter'ı: numaranın yalnızca son dört hanesi, "•••• 1234".
  · topUpProblem(int amount) → String?: yüklenemiyorsa nedeni, yüklenebiliyorsa null. Sınır dışı tutarda "Bir seferde 10 ₺
    ile 1.000 ₺ arasında yükleyebilirsiniz."; bakiye 5.000 ₺ üstüne çıkıyorsa "Kart bakiyesi en fazla 5.000 ₺ olabilir."
- CardTransactionType enum'u: topUp, ride.
- CardTransaction: card_transactions belgesi. Alanlar: id, type (CardTransactionType), amount (int: her zaman artı, bakiyeye
  etkisini type belirler), line (varsayılan boş: binişte hattın adı, ör. "101 · Ulus – Bahçelievler"), createdAt (DateTime).
```

### P-3.5 – Şehir içeriği

```text
lib/models/city_content.dart
- ContentDetail: haberdeki ya da durumdaki bilgi satırı, ör. "Saat: 09.00 – 12.00"; adlı alanlı kayıttır (record): label, value.
- ContentPlace: durumda listelenen yer, ör. nöbetçi eczane; adlı alanlı kayıttır: name, address, location (LatLng?), phone
  (String?). Yeri ya da telefonu yazılmamışsa null'dır.
- placesByDistance(List<ContentPlace> places, LatLng? from): her yeri (place) ve from noktasına metre cinsinden kuş uçuşu
  uzaklığını (meters, double?) yakından uzağa verir. Konumu olmayanlar sonda ve uzaklıksızdır; from yoksa sıra değişmez.
- NewsCategory enum'u, label metinleriyle: project "Şehir Projesi", event "Etkinlik", transport "Ulaşım", environment "Çevre".
  Kesinti ve yol çalışması haber değildir; kısa süreli durumlar halkalarda bildirilir.
- NewsItem: news belgesi, şehrin olumlu gelişmeleri; süresi dolmaz. Alanlar: id, title, category (NewsCategory), publishedAt
  (DateTime), summary (varsayılan boş: kısa açıklama), body (varsayılan boş: paragraflar boş satırla ayrılır), image (String?:
  hazır görselin adı; yoksa kategoriye özgü çizim), details (List<ContentDetail>, varsayılan boş), sample (bool, varsayılan
  false: kurgusal örnek içerik, ekranda böyle belirtilir).
- StoryChannel enum'u: ana sayfadaki halkalar, gösterim sırasıyla ve label metinleriyle: outage "Su Kesintisi", power "Elektrik
  Kesintisi", pharmacy "Nöbetçi Eczane", assembly "Toplanma", roadwork "Yol Çalışması", notices "Cenaze Duyuruları". Yayında
  durumu olmayan halka görünmez.
- CityStory: bir halkanın içindeki tek durum. Kesinti, yol çalışması ve toplanma yerleri city_stories belgesidir; nöbetçi
  eczaneler DutyRoster çizelgesinden, cenaze duyuruları vefat bildirimlerinden hazırlanır.
  Alanlar: id, channel (StoryChannel), headline, description (varsayılan boş), details (List<ContentDetail>, varsayılan boş),
  places (List<ContentPlace>, varsayılan boş), publishedAt (DateTime), expiresAt (DateTime?: bir günden farklı sürecekse
  kalkacağı an), noticeId (String?: cenaze duyurusunun kimliği), sample (bool, varsayılan false).
  · Static lifetime sabiti 1 gün: bitişi yazılmamış durum bu kadar yayında kalır.
  · isLive(DateTime now) → bool: publishedAt geldiyse ve expiresAt (yoksa publishedAt + lifetime) henüz gelmediyse doğru.
- Pharmacy: pharmacies belgesi. Alanlar: id, place (ContentPlace), opensAt ve closesAt (int: günün dakikası, 09.00 için 540,
  19.00 için 1140), weekdays (Set<int>: 1 pazartesi, 7 pazar), sample (bool, varsayılan false).
  · isOpen(DateTime now) → bool: gün weekdays içindeyse ve dakika opensAt ile closesAt arasındaysa (closesAt hariç) açık.
- DutyRoster: duty_pharmacies belgesi; haftanın bir gününün nöbetçileri, çizelge her hafta tekrarlanır. Alanlar: weekday
  (int: 1 pazartesi, 7 pazar), startsAt (int: nöbetin başladığı dakika, 19.00 için 1140), endsAt (int: ertesi sabah bittiği
  dakika, 09.00 için 540), pharmacies (List<ContentPlace>), sample (bool, varsayılan false).
  · shiftOn(DateTime day): o gün başlayan nöbetin başlangıç ve bitiş zamanı (iki DateTime'lık kayıt); başlangıç o gün startsAt,
    bitiş ertesi gün endsAt.
- HelpArticle: help_articles belgesi. Alanlar: id, question, answer.

lib/models/city_place.dart – dosya LatLng'yi (latlong2) de dışa aktarsın.
- PlaceGroup enum'u, label metinleriyle: sight "Görülecek Yerler", facility "Tesisler".
- PlaceType enum'u; her değerin label ve group (PlaceGroup) alanı vardır. sight grubunda historic "Tarihi Yer", museum "Müze",
  park "Park"; facility grubunda library "Kütüphane", sports "Spor Tesisi", culture "Kültür Merkezi", youth "Gençlik Merkezi".
- CityPlace: city_places belgesi. Alanlar: id, name, type (PlaceType), location (LatLng), district (varsayılan boş: mahalle ve
  ilçe, ör. "Kale Mahallesi, Altındağ"), summary (varsayılan boş), body (varsayılan boş: paragraflar boş satırla ayrılır),
  image (String?: yoksa türünün simgesi), details (List<ContentDetail>, varsayılan boş), sample (bool, varsayılan false).
  group getter'ı türün grubudur.

lib/models/city_weather.dart
- WeatherKind enum'u, label metinleriyle: clear "Açık", fewClouds "Az bulutlu", partlyCloudy "Parçalı bulutlu", cloudy
  "Bulutlu", fog "Sisli", drizzle "Çiseleme", rain "Yağmurlu", showers "Sağanak yağışlı", snow "Kar yağışlı", storm "Gök
  gürültülü fırtına".
  Static fromCode(int code) → WeatherKind, Dünya Meteoroloji Örgütü (WMO) hava kodunu çevirir: 0 açık, 1 az bulutlu, 2 parçalı
  bulutlu, 3 bulutlu, 48'e kadar sisli, 57'ye kadar çiseleme, 67'ye kadar yağmurlu, 77'ye kadar kar, 82'ye kadar sağanak,
  86'ya kadar kar, üstü fırtına.
- DayForecast: bir günün tahmini; adlı alanlı kayıttır: day (DateTime), kind (WeatherKind), low ve high (int, santigrat derece).
- CityWeather: şehrin o anki havası. Alanlar: time (DateTime: ölçümün şehirdeki saati), temperature ve feelsLike (int), kind
  (WeatherKind), isDay (bool: yanlışsa açık havada güneş yerine ay gösterilir), days (List<DayForecast>, varsayılan boş:
  bugünden başlayarak günlük tahminler).

lib/models/market_rates.dart içinde döviz ve değerli maden fiyatlarını tutan MarketRates sınıfını yaz.
Alanlar: date (DateTime: fiyatların ait olduğu gün), usd, eur, goldGram, silverGram (int, kuruş).
```

## Kabul Kriterleri

- **AC-3.1** Durak saatleri: kalkıştan sonra geçen süre eklenir, dönüşte süre son duraktan sayılır, gece yarısını geçen sefer kaçmaz.
- **AC-3.2** Yoldaki bütün otobüsler, en öndekinden başlayarak ve zamanla orantılı yerleriyle bulunur.
- **AC-3.3** Kart tutarı kuruş olarak yazılır, yükleme sınırları modelde denetlenir.
- **AC-3.4** Eczane yalnızca çalıştığı gün ve saatlerde açık sayılır.
- **AC-3.5** Birim kimliği Türkçe harfler sadeleştirilerek üretilir.
- **AC-3.6** Hiçbir model dosyası Firestore paketini içe aktarmaz.

## Kapsam Dışı

JSON kod üretimi ve modellerin yerel veritabanında saklanması.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-3.1 | `lib/models/user_role.dart`, `lib/models/app_user.dart`, `lib/models/department.dart`, `lib/models/profile_details.dart` |
| P-3.2 | `lib/models/operation_ticket.dart`, `lib/models/ticket_activity.dart`, `lib/models/report.dart`, `lib/models/report_transition.dart`, `lib/models/app_notification.dart` |
| P-3.3 | `lib/models/cemetery.dart`, `lib/models/funeral_plan.dart`, `lib/models/death_notice.dart` |
| P-3.4 | `lib/models/transit.dart`, `lib/models/transit_card.dart` |
| P-3.5 | `lib/models/city_content.dart`, `lib/models/city_place.dart`, `lib/models/city_weather.dart`, `lib/models/market_rates.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/organization_test.dart`

- AC-3.5 Rol yetkileri ve birimler: birim kimliği Türkçe harfleri sadeleştirir

`test/pharmacies_screen_test.dart`

- AC-3.4 Eczane yalnızca çalıştığı gün ve saatlerde açıktır

`test/transport_card_test.dart`

- AC-3.3 Tutar yazımı ve yükleme sınırları

`test/transport_screen_test.dart`

- AC-3.1 Geliş saatleri: kalkıştan sonra geçen süreyi ekler
- AC-3.1 Geliş saatleri: dönüşte süre son duraktan sayılır
- AC-3.1 Geliş saatleri: son seferden sonra yarınki ilk sefer gelir
- AC-3.1 Geliş saatleri: gece yarısını geçen dünkü sefer kaçırılmaz
- AC-3.1 Geliş saatleri: son durağa ve geçilmeyen durağa geliş yazılmaz
- AC-3.2 Yoldaki otobüsler: yolda olanların hepsi, en öndekinden başlayarak bulunur
- AC-3.2 Yoldaki otobüsler: otobüs iki durak arasında zamanla orantılı ilerler
- AC-3.2 Yoldaki otobüsler: dönüşte duraklar ters sırayla geçilir
- AC-3.2 Yoldaki otobüsler: ilk seferden önce ve son varıştan sonra yolda otobüs yoktur
- AC-3.2 Yoldaki otobüsler: durağa yalnızca yaklaşanlar sayılır, geçenler sayılmaz
