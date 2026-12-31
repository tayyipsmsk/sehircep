# 03 – Veri Modelleri

**Amaç:** Uygulamanın kavramlarını (kullanıcı, bildirim, talep, cenaze, ulaşım, şehir içeriği) değişmez Dart sınıflarıyla tanımlamak.

**Bağlam:** P-1.5 yardımcıları ve [04 – Veritabanı Tasarımı](../../04-database-design.md). Modeller Firestore paketini bilmez; belge ↔ model çevirisi depolardadır.

## Promptlar

Aşağıdaki sözleşmelerde bütün alanlar `final`, sınıflar `@immutable` ve kurucular adlandırılmış parametrelidir. Varsayılanı yazılmayan ve boş olamayan alanlar `required`'dır.

### P-3.1 – Kullanıcı, rol ve yetki

```text
// lib/models/user_role.dart
// Uygulamadaki kullanıcı rolleri. `roles` koleksiyonunun belge kimlikleri bu adlarla aynıdır.
enum UserRole {
  systemAdmin('Sistem Yöneticisi', 'Kullanıcı, rol ve birim yönetimi; tüm talepler'),
  unitManager('Birim Yöneticisi', 'Yalnızca kendi biriminin taleplerini yönetir'),
  fieldTeam('Saha Ekibi', 'Yalnızca kendi ekibine atanan görevleri yürütür'),
  citizen('Vatandaş', 'Talep oluşturur, destekler, kendi kayıtlarını görür'),
  observer('Gözlemci', 'Rapor ve istatistikleri okur, değişiklik yapamaz');
  final String label;
  final String description;
  // Bu roldeki kullanıcının bir birime/ekibe bağlı olması zorunludur.
  bool get needsDepartment => this == UserRole.unitManager || this == UserRole.fieldTeam;
}
// İşlem bazında yetkiler. Ekranlar ve [OperationsStore] yalnızca bu listeye bakarak karar verir; rol adlarına
// göre dağınık kontrol yapılmaz.
enum Permission {
  viewAllTickets('Tüm talepleri görüntüleme', 'Talepler'),
  viewDepartmentTickets('Kendi biriminin taleplerini görüntüleme', 'Talepler'),
  viewTeamTasks('Kendi ekibine atanan görevleri görüntüleme', 'Talepler'),
  assignTickets('Talebi ekibe atama', 'Talepler'),
  reviewTickets('Tamamlanmayı onaylama / ekibe geri gönderme', 'Talepler'),
  workOnTasks('Görevi başlatma / onaya gönderme', 'Talepler'),
  createRequests('Arıza ve vefat bildirimi yapma', 'Vatandaş işlemleri'),
  supportReports('Bildirimi destekleme', 'Vatandaş işlemleri'),
  viewStatistics('Operasyon özeti ve istatistikleri görüntüleme', 'Raporlama'),
  manageUsers('Kullanıcı yönetimi', 'Yönetim'),
  manageRoles('Rol ve yetki yönetimi', 'Yönetim'),
  manageDepartments('Birim ve ekip yönetimi', 'Yönetim'),
  manageNotices('Cenaze duyurularını kaldırma', 'Yönetim');
  final String label;
  final String group;
}
// lib/models/app_user.dart
// dışa aktarır (export): models/user_role.dart
// Uygulamada oturum açmış (veya yönetim ekranında listelenen) kullanıcı.
class AppUser {
  const AppUser({required this.id, required this.name, required this.email, required this.role, this.department,
      this.active = true});
  final String id;
  final String name;
  final String email;
  final UserRole role;
  // Birim Yöneticisi için yönettiği birim, Saha Ekibi için bağlı olduğu ekip. Birimi olmayan saha görevlisi
  // bütün ekiplerin görevlerini görür.
  final String? department;
  final bool active;  // varsayılan: true
  AppUser copyWith({String? name, String? email, UserRole? role, String? department, bool clearDepartment =
      false, bool? active});
}
// lib/models/department.dart
// Belediye birimi. Firestore'daki `departments` koleksiyonunda belge kimliği [id], görünen adı [name] alanıdır;
// birimler [order] sırasıyla listelenir. Her birimin tek bir saha ekibi vardır ve ekip birimin adını taşır.
class Department {
  const Department({required this.id, required this.name, this.order = 0});
  final String id;
  final String name;
  final int order;  // varsayılan: 0
}
// Birim adından belge kimliği üretir: Türkçe harfler sadeleşir, "ve" bağlacı atlanır. Örnek: "Su ve
// Kanalizasyon" → `su-kanalizasyon`.
String departmentSlug(String name);
departmentSlug: Türkçe harfleri sadeleştirip küçültür, sözcükleri "-" ile birleştirir, "ve" sözcüğünü atlar;
hiçbir şey kalmazsa "birim" döner.

// lib/models/profile_details.dart
// Vatandaşın bildirim almak isteyebileceği konular.
enum NotificationTopic {
  requestStatus('Talep durumu', 'Başvuru ve taleplerinizle ilgili durum güncellemeleri.'),
  announcements('Duyuru ve kesintiler', 'Önemli duyurular, planlı çalışmalar ve kesintiler.'),
  events('Etkinlikler', 'Belediyenin düzenlediği etkinlikler ve faaliyetler.'),
  nearby('Yakınımdaki gelişmeler', 'Çevrenizdeki belediye çalışmaları ve gelişmeler.');
  final String title;
  final String description;
}
// Profilde girilen ek bilgiler; Firestore'da kullanıcının `users` belgesinde durur. Ad ve e-posta oturumdaki
// kullanıcıda (SessionStore) tutulur.
class ProfileDetails {
  const ProfileDetails({this.phone = '', this.district = '', this.notifications = defaultNotifications});
  static const defaultNotifications = <NotificationTopic, bool>{ NotificationTopic.requestStatus: true,
      NotificationTopic.announcements: true, NotificationTopic.events: false, NotificationTopic.nearby: true };
  final String phone;  // varsayılan: ''
  final String district;  // varsayılan: ''
  final Map<NotificationTopic, bool> notifications;  // varsayılan: defaultNotifications
  bool isOn(NotificationTopic topic) => notifications[topic] ?? false;
  int get enabledCount => NotificationTopic.values.where(isOn).length;
  ProfileDetails copyWith({String? phone, String? district, Map<NotificationTopic, bool>? notifications});
}
Varsayılan tercihler: requestStatus, announcements ve nearby açık; events kapalı.
```

### P-3.2 – Bildirim ve talep

```text
Aynı kayıt iki açıdan modellenir: vatandaş için Report, personel için OperationTicket.

// lib/models/operation_ticket.dart
enum OperationStatus {
  received,
  assigned,
  inProgress,
  awaitingApproval,
  completed,
  // Vatandaşın, ekip atanmadan iptal ettiği bildirim. Yalnızca kendi İşlemlerim listesinde kalır; haritada ve
  // personel ekranlarında bulunmaz.
  cancelled;
  // Personelin yürüttüğü sürecin adımları, sırasıyla.
  static const process = [received, assigned, inProgress, awaitingApproval, completed];
}
// Panellerdeki "Son İşlemler" listesinin bir satırı.
class OperationActivity {
  const OperationActivity({required this.ticketId, required this.label, required this.time});
  final String ticketId;
  final String label;
  final DateTime time;
}
// Vatandaşın bildirim ya da talebinin personel ekranlarındaki görünümü.
class OperationTicket {
  const OperationTicket({required this.id, required this.title, required this.category, required this.address,
      required this.description, required this.createdAt, required this.status, required this.assignedTeam,
      required this.staffNote, required this.managerNote, this.previousReportTitle, this.department = '',
      this.location, this.hasPhoto = false, this.hasAfterPhoto = false});
  final String id;
  final String title;
  final String category;
  final String address;
  final String description;
  final DateTime createdAt;
  final OperationStatus status;
  final String assignedTeam;
  final String staffNote;
  final String managerNote;
  final String? previousReportTitle;
  // Kategorinin bağlı olduğu ya da talebin atandığı birimin adı.
  final String department;  // varsayılan: ''
  // Bildirimin haritadaki yeri.
  final LatLng? location;
  final bool hasPhoto;  // varsayılan: false
  final bool hasAfterPhoto;  // varsayılan: false
}
// lib/models/ticket_activity.dart
// Talep sürecindeki işlemler. Her işlem `ticket_activities` koleksiyonuna bir kayıt ekler; kayıtlar
// değiştirilmez ve silinmez.
enum TicketActivityType {
  received,
  assigned,
  started,
  submitted,
  approved,
  returned,
  // Bildirimi yapan vatandaş vazgeçti.
  cancelled;
}
class TicketActivity {
  const TicketActivity({required this.id, required this.ticketId, required this.type, required
      this.departmentId, required this.actorId, required this.createdAt, this.note = ''});
  final String id;
  final String ticketId;
  final TicketActivityType type;
  // İşlem yapıldığında talepten sorumlu olan birim.
  final String departmentId;
  final String actorId;
  // Ekibin çalışma notu ya da yöneticinin düzeltme notu; yalnızca personel okur.
  final String note;  // varsayılan: ''
  final DateTime createdAt;
}
// lib/models/report.dart
// dışa aktarır (export): package:latlong2/latlong.dart show LatLng, models/operation_ticket.dart show OperationStatus
// Arıza bildirimi kategorisi (`report_categories`). [departmentId], bu kategorideki bildirimlerin iletildiği
// birimdir.
class ReportCategory {
  const ReportCategory({required this.id, required this.name, required this.description, required
      this.departmentId, this.order = 0});
  final String id;
  final String name;
  final String description;
  final String departmentId;
  final int order;  // varsayılan: 0
}
// Vatandaşın gördüğü aşamalar: personelin beş adımlı sürecinin özeti ve vatandaşın kendi iptali.
enum ReportStage {
  open('Açık'),
  inProgress('İnceleniyor'),
  resolved('Çözüldü'),
  cancelled('İptal Edildi');
  final String label;
  // Haritada gösterilen aşamalar; iptal edilen bildirim haritadan kalkar.
  static const onMap = [open, inProgress, resolved];
}
// Vatandaşın bildirime verdiği tepki: açık bildirime destek, çözülen bildirime beğeni. Her kişi her tepkiyi bir
// kez verebilir.
enum ReactionKind {
  support,
  like;
}
// Fotoğrafın çekildiği an: vatandaşın bildirimi ya da ekibin çalışması.
enum ReportPhotoKind {
  before,
  after;
}
// `reports` belgesi. Haritada herkese açıktır; bu yüzden vatandaşın adı, telefonu ve personelin iç notları
// burada tutulmaz.
class Report {
  const Report({required this.id, required this.ownerId, required this.categoryId, required this.category,
      required this.title, required this.address, required this.location, required this.departmentId, required
      this.createdAt, this.note = '', this.status = OperationStatus.received, this.supportCount = 0,
      this.likeCount = 0, this.hasPhoto = false, this.hasAfterPhoto = false, this.resolutionNote = '',
      this.previousReportTitle, this.completedAt});
  final String id;
  // Bildirimi oluşturan vatandaşın kullanıcı kimliği.
  final String ownerId;
  final String categoryId;
  final String category;
  final String title;
  final String address;
  final LatLng location;
  // Sorumlu birim: önce kategorinin birimi, atamadan sonra atanan birim.
  final String departmentId;
  final String note;  // varsayılan: ''
  final OperationStatus status;  // varsayılan: OperationStatus.received
  final int supportCount;  // varsayılan: 0
  final int likeCount;  // varsayılan: 0
  final bool hasPhoto;  // varsayılan: false
  final bool hasAfterPhoto;  // varsayılan: false
  // Yönetici onaylayınca vatandaşa gösterilen ekip notu.
  final String resolutionNote;  // varsayılan: ''
  final String? previousReportTitle;
  final DateTime createdAt;
  final DateTime? completedAt;
  ReportStage get stage;
  bool get isResolved => status == OperationStatus.completed;
  bool get isCancelled => status == OperationStatus.cancelled;
  // Bildirimi yapan kişi, ekip atanana kadar vazgeçebilir.
  bool get canCancel => status == OperationStatus.received;
  // Bildirimi yapan kişi sürecin ayrıntısını da görür ("Alındı", "Saha ekibine atandı"); haritadaki herkese üç
  // aşamalı durum gösterilir.
  String statusLabel({required bool own});
  int countOf(ReactionKind kind) => kind == ReactionKind.like ? likeCount : supportCount;
  // Bu aşamada verilebilen tepki.
  ReactionKind get reaction => isResolved ? ReactionKind.like : ReactionKind.support;
}
// Bildirim formunun gönderdiği bilgiler. Kategori adı ve sorumlu birim, kayıt sırasında `report_categories`
// belgesinden alınır.
class ReportDraft {
  const ReportDraft({required this.categoryId, required this.address, required this.location, required
      this.photo, this.note = '', this.previousReportTitle});
  final String categoryId;
  final String address;
  final LatLng location;
  // Küçültülmüş JPEG (bkz. PhotoService).
  final Uint8List photo;
  final String note;  // varsayılan: ''
  final String? previousReportTitle;
}
stage ve statusLabel:
| status | stage | statusLabel(own: true) |
| received | open "Açık" | "Alındı" |
| assigned | inProgress "İnceleniyor" | "Saha ekibine atandı" |
| inProgress, awaitingApproval | inProgress "İnceleniyor" | "İnceleniyor" |
| completed | resolved "Çözüldü" | "Çözüldü" |
| cancelled | cancelled "İptal Edildi" | "İptal Edildi" |
own: false ise stage.label yazılır.

// lib/models/report_transition.dart
// Bir bildirimdeki durum değişikliği: personelin adımları ya da vatandaşın iptali. Yeni durum, işlem kaydı ve
// vatandaşa giden bildirim birlikte yazılır.
class ReportTransition {
  const ReportTransition({required this.reportId, required this.from, required this.to, required this.type,
      required this.actorId, this.departmentId, this.note = '', this.resolutionNote, this.afterPhoto,
      this.notice});
  // Vatandaşın kendi bildirimini iptali; yalnızca ekip atanana kadar yapılır.
  const ReportTransition.cancel({required this.reportId, required this.actorId}) : from = const
      {OperationStatus.received}, to = OperationStatus.cancelled, type = TicketActivityType.cancelled,
      departmentId = null, note = '', resolutionNote = null, afterPhoto = null, notice = null;
  final String reportId;
  // İşlemin yapılabildiği durumlar; kayıt o sırada başka bir duruma geçmişse işlem uygulanmaz.
  final Set<OperationStatus> from;
  final OperationStatus to;
  final TicketActivityType type;
  final String actorId;
  // Yalnızca atamada verilir: talebin yeni sorumlu birimi.
  final String? departmentId;
  // Personelin iç notu; yalnızca işlem kaydına yazılır.
  final String note;  // varsayılan: ''
  // Onayda verilir: vatandaşa gösterilecek ekip notu.
  final String? resolutionNote;
  // Ekibin çalışma sonrası çektiği fotoğraf (isteğe bağlı).
  final Uint8List? afterPhoto;
  // Bildirimi yapan vatandaşa gidecek bildirim; `null` ise gönderilmez.
  final ({NotificationKind kind, String title, String body})? notice;
}
// lib/models/app_notification.dart
// Vatandaşa gönderilen bildirimin türü; simgesi ve rengi buna göre seçilir.
enum NotificationKind {
  requestStatus('Talep', Icons.assignment_turned_in_outlined, Color(0xFF0C6E73)),
  fieldTeam('Saha ekibi', Icons.engineering_outlined, Color(0xFFB7791F)),
  announcement('Duyuru', Icons.campaign_outlined, Color(0xFF2F6FB0));
  final String label;
  final IconData icon;
  final Color color;
  // Talep ve saha ekibi bildirimleri kullanıcının kendi işlemleriyle ilgilidir.
  bool get relatesToRequest => this != announcement;
}
// `notifications` belgesi; yalnızca bildirimin sahibi okur.
class AppNotification {
  const AppNotification({this.id = '', required this.kind, required this.title, required this.body, required
      this.createdAt, this.reportId, this.read = false});
  final String id;  // varsayılan: ''
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  // Bildirimin ilgili olduğu arıza kaydı.
  final String? reportId;
  final bool read;  // varsayılan: false
}
```

### P-3.3 – Cenaze

```text
// lib/models/cemetery.dart
// dışa aktarır (export): package:latlong2/latlong.dart show LatLng
// `cemeteries` belgesi: belediyenin mezarlığı ve haritadaki yeri.
class Cemetery {
  const Cemetery({required this.id, required this.name, required this.location, this.address = ''});
  final String id;
  final String name;
  final String address;  // varsayılan: ''
  final LatLng location;
  // Mezarlığın merkezinden sınırlarına kadar kabul edilen uzaklık (metre).
  static const reach = 3000.0;
  // [point] bu mezarlığın içinde olabilir mi? Yanlışlıkla şehrin başka bir yerinin mezar yeri olarak
  // kaydedilmesini önler.
  bool contains(LatLng point) => const Distance().as(LengthUnit.Meter, location, point) <= reach;
  // Seçilen yerin neden mezar yeri olamayacağı; uygunsa `null`.
  String? graveProblem(LatLng point);
}
// `graves` belgesi: bir mezar kaydı ve haritadaki yeri. Yakınlık, telefon ya da kimlik numarası gibi bilgiler
// tutulmaz.
class Grave {
  const Grave({required this.id, required this.name, required this.cemeteryId, required this.cemetery, required
      this.burialDate, required this.location});
  final String id;
  final String name;
  final String cemeteryId;
  // Mezarlığın adı.
  final String cemetery;
  final DateTime burialDate;
  // Mezarın haritadaki yeri.
  final LatLng location;
}
graveProblem: mezarlığın dışındaysa "Seçtiğiniz yer {name} dışında görünüyor."; merkezin 1 metre yakınındaysa
(iğne hiç oynatılmamışsa) "Burası mezarlığın orta noktası. İğneyi mezarın üzerine getirin."

// lib/models/funeral_plan.dart
// dışa aktarır (export): models/cemetery.dart
// Cenaze namazının kılınabileceği vakitler.
const funeralPrayers = ['Sabah', 'Öğle', 'Cuma', 'İkindi', 'Akşam', 'Yatsı'];
// Cenaze programı: namazın günü, saati ve camisi ile defin yeri. Vefatı bildiren kişi girer; bildirirken belli
// değilse sonradan ekler.
class FuneralPlan {
  const FuneralPlan({required this.at, required this.prayer, required this.mosque, required this.cemetery});
  // Cenaze namazının günü ve saati.
  final DateTime at;
  final String prayer;
  final String mosque;
  // Defin yeri.
  final Cemetery cemetery;
  // Örnek: "İkindi namazı · Merkez Camii".
  String get prayerText => '$prayer namazı · $mosque';
  // Cenaze günü geldi mi? Mezar yeri daha önce kaydedilemez.
  bool dayReached(DateTime now) => !now.isBefore(DateTime(at.year, at.month, at.day));
}
// lib/models/death_notice.dart
// dışa aktarır (export): models/funeral_plan.dart
// Vefat bildiriminin, bildiren kişiye gösterilen aşaması.
enum NoticeStage {
  planPending('Program Bekleniyor'),
  announced('Duyuru Yayında'),
  graveSaved('Mezar Yeri Kayıtlı');
  final String label;
}
// Vatandaşın "Vefat Bildir" formunda girdiği bilgiler.
class DeathNoticeDraft {
  const DeathNoticeDraft({required this.name, this.plan, this.condolence = ''});
  // Vefat edenin adı soyadı.
  final String name;
  // Cenaze programı; henüz belli değilse `null`.
  final FuneralPlan? plan;
  // Taziyelerin kabul edileceği adres; isteğe bağlıdır.
  final String condolence;  // varsayılan: ''
}
// `death_notices` belgesi: vatandaşın vefat bildirimi, aynı zamanda herkese açık cenaze duyurusu. Bu yüzden
// bildirenin adı ve telefonu burada bulunmaz.
class DeathNotice extends DeathNoticeDraft {
  const DeathNotice({required this.id, required this.ownerId, required super.name, required this.createdAt,
      super.plan, super.condolence, this.graveLocation});
  final String id;
  // Vefatı bildiren vatandaş; programı ve mezar yerini yalnızca o ekler.
  final String ownerId;
  final DateTime createdAt;
  // Mezarın haritada işaretlenen yeri; kaydedilene kadar `null`.
  final LatLng? graveLocation;
  NoticeStage get stage => graveLocation != null ? NoticeStage.graveSaved : plan != null ? NoticeStage.announced
      : NoticeStage.planPending;
  // Program belliyse ve cenaze günü geldiyse mezar yeri kaydedilebilir.
  bool canSaveGrave(DateTime now) => plan?.dayReached(now) ?? false;
}
// Bugünkü ve yaklaşan törenler yakından uzağa, ardından programı beklenen duyurular.
List<DeathNotice> currentNotices(List<DeathNotice> all, DateTime now);
currentNotices: bugünün başından itibaren olan programlı duyurular tarihe göre artan sırada, ardından programı
olmayanlar geldikleri sırayla. Geçmiş törenler alınmaz.
```

### P-3.4 – Ulaşım

```text
// lib/models/transit.dart
// dışa aktarır (export): package:latlong2/latlong.dart show LatLng
// `transit_stops` belgesi: bir otobüs durağı ve haritadaki yeri.
class TransitStop {
  const TransitStop({required this.id, required this.name, required this.location});
  final String id;
  final String name;
  final LatLng location;
  bool operator ==(Object other);  // eşitlik: other is TransitStop && other.id == id
}
// Hattın bir durağı ve kalkıştan kaç dakika sonra oraya varıldığı.
typedef LineStop = ({TransitStop stop, int minutes});
// `transit_lines` belgesi: bir otobüs hattı, durakları ve sefer saatleri.
class TransitLine {
  const TransitLine({required this.id, required this.number, required this.name, required this.route, required
      this.firstDeparture, required this.lastDeparture, required this.headwayMinutes});
  final String id;
  final String number;
  final String name;
  // Gidiş yönündeki duraklar; en az iki tanedir.
  final List<LineStop> route;
  // Kalkış durağından ilk ve son sefer, dakika cinsinden (06.30 → 390). İki yönde de aynıdır.
  final int firstDeparture;
  final int lastDeparture;
  // Seferler arası süre (dakika).
  final int headwayMinutes;
  // Seçilen yöndeki durak sırası.
  List<TransitStop> stopsFor({required bool returnTrip});
  // Yön adı: aracın gittiği son durak, ör. "Bahçelievler yönü".
  String directionLabel({required bool returnTrip}) => '${stopsFor(returnTrip: returnTrip).last.name} yönü';
  // Kalkış saatleri, saate göre gruplanmış: {6: [30, 45], 7: [0, 15, ...]}.
  Map<int, List<int>> get departuresByHour;
  // Aracın [stop] durağına [now] ve sonrasındaki ilk [count] gelişi. Sefer saatlerinden hesaplanır; bugünkü
  // seferler bittiyse yarınkiler gelir. Hat duraktan geçmiyorsa boştur; son durakta otobüse binilemediğinden,
  // orası yalnızca [includeLastStop] ile sorulunca yazılır.
  List<DateTime> nextArrivals(TransitStop stop, { required bool returnTrip, required DateTime now, int count =
      2, bool includeLastStop = false});
  // [now] anında bu yönde yolda olan bütün otobüsler, en öndekinden başlayarak. Araçlarda konum cihazı
  // olmadığından yerleri sefer saatlerinden hesaplanır: otobüs iki durak arasında sabit hızla ilerler.
  List<MovingBus> busesAt(DateTime now, {required bool returnTrip});
}
// Yoldaki bir otobüs ve [TransitLine.busesAt] ile hesaplanan yeri.
class MovingBus {
  const MovingBus({required this.line, required this.returnTrip, required this.departure, required
      this.nextIndex, required this.nextStop, required this.location});
  final TransitLine line;
  final bool returnTrip;
  // Kalkış saati.
  final DateTime departure;
  // Sıradaki durağın, gidilen yöndeki sırası (en az 1).
  final int nextIndex;
  final TransitStop nextStop;
  final LatLng location;
  // Otobüsü öbürlerinden ayıran ad: hattı, yönü ve kalkış saati.
  String get id => '${line.id}-$returnTrip-${departure.toIso8601String()}';
  // Hattın [stop] durağına varış saati.
  DateTime arrivalAt(TransitStop stop);
}
// Bir durağa gelen hat: yönü ve en yakın geliş saatleri.
typedef StopArrival = ({TransitLine line, bool returnTrip, List<DateTime> times});
// Şehrin tüm durakları ve hatları.
class TransitNetwork {
  const TransitNetwork({required this.stops, required this.lines});
  final List<TransitStop> stops;
  final List<TransitLine> lines;
  // Adında [query] geçen duraklar; Türkçe harf farkı aranmaz.
  List<TransitStop> stopsMatching(String query) => [for (final stop in stops) if
      (searchKey(stop.name).contains(searchKey(query))) stop];
  // [stop] durağından geçen hatlar.
  List<TransitLine> linesAt(TransitStop stop) => [for (final line in lines) if (line.route.any((item) =>
      item.stop == stop)) line];
  // Numarası, adı ya da duraklarından biri [query] ile eşleşen hatlar.
  List<TransitLine> linesMatching(String query);
  // [point] noktasına en yakın durak ve metre cinsinden uzaklığı.
  ({TransitStop stop, double meters})? nearestTo(LatLng point);
  // [from] durağına gelen hatlar, en yakın varıştan başlayarak. [to] verilirse yalnızca o durağa giden yön
  // listelenir.
  List<StopArrival> arrivalsAt(TransitStop from, { TransitStop? to, required DateTime now});
  // [from] durağına yaklaşan, orayı henüz geçmemiş bütün otobüsler. [to] verilirse yalnızca o durağa gidenler.
  List<MovingBus> busesTowards(TransitStop from, { TransitStop? to, required DateTime now});
}
// "06.30" biçiminde sefer saati.
String clockLabel(int minutes) => '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}.${(minutes %
    60).toString().padLeft(2, '0')}';
Hesaplama kuralları:
- departuresByHour: ilk seferden son sefere headwayMinutes aralığıyla kalkışlar.
- Dönüşte duraklar ters sıradadır; süre, toplam süreden durağın gidiş süresi çıkarılarak bulunur.
- nextArrivals: dün, bugün ve yarının kalkışları hesaba katılır (gece yarısını geçen sefer kaçmasın). Son durağa
  geliş yalnızca includeLastStop ile yazılır.
- busesAt: kalkışı ile son durağa varışı arasındaki her sefer bir otobüstür. Yeri, içinde bulunduğu iki durağın
  arasında geçen süreyle orantılıdır.
- nearestTo: kuş uçuşu en yakın durak; durak yoksa null.
  Kalkış anı dahil, son durağa varış anı hariçtir. Tam duraktayken sıradaki durak bir sonrakidir (minutes > geçen süre).
- MovingBus.nextIndex en az 1'dir. busesTowards: arrivalsAt sırasındaki hatların, nextIndex'i biniş durağının sırasından
  büyük olmayan otobüsleri; kendi içinde yeniden sıralanmaz. from hattın son durağıysa o yön listeye girmez.
- arrivalsAt: hatlar en yakın varışa göre sıralanır; to verilirse yalnızca o durağa giden yön kalır.

// lib/models/transit_card.dart
// `transit_cards` belgesi: vatandaşın hesabına eklediği ulaşım kartı. Tutarlar kuruştur.
class TransitCard {
  const TransitCard({required this.id, required this.ownerId, required this.number, required this.balance});
  // Kartın üzerindeki numaranın uzunluğu. Yanlışlıkla banka kartı numarası (16 hane) girilemesin diye ondan
  // kısadır.
  static const numberLength = 10;
  // Kartta bulunabilecek en yüksek bakiye.
  static const maxBalance = 500000;
  // Bir seferde yüklenebilen en düşük ve en yüksek tutar.
  static const minTopUp = 1000;
  static const maxTopUp = 100000;
  final String id;
  final String ownerId;
  final String number;
  final int balance;
  // Ekranda numaranın yalnızca sonu görünür: "•••• 1234".
  String get maskedNumber => '•••• ${number.length > 4 ? number.substring(number.length - 4) : number}';
  // [amount] yüklenemiyorsa nedeni; yüklenebiliyorsa `null`.
  String? topUpProblem(int amount);
}
enum CardTransactionType {
  topUp,
  ride;
}
// `card_transactions` belgesi: karttaki bir yükleme ya da biniş.
class CardTransaction {
  const CardTransaction({required this.id, required this.type, required this.amount, required this.createdAt,
      this.line = ''});
  final String id;
  final CardTransactionType type;
  // Her zaman artıdır; bakiyeye etkisini [type] belirler.
  final int amount;
  // Binişte hattın adı, ör. "101 · Ulus – Bahçelievler".
  final String line;  // varsayılan: ''
  final DateTime createdAt;
}
topUpProblem: sınır dışı tutarda "Bir seferde 10 ₺ ile 1.000 ₺ arasında yükleyebilirsiniz.", yükleme bakiyeyi
5.000 ₺ üstüne çıkarıyorsa "Kart bakiyesi en fazla 5.000 ₺ olabilir."
departuresByHour anahtarı dakika ~/ 60'tır (24.00 sonrası 24, 25 … olarak kalır), değeri dakikaların listesidir.
```

### P-3.5 – Şehir içeriği

```text
// lib/models/city_content.dart
// Haberde ve durumda gösterilen bilgi satırı, ör. "Saat: 09.00 – 12.00".
typedef ContentDetail = ({String label, String value});
// Durumda listelenen yer, ör. nöbetçi eczane. Haritadaki yeri ya da telefonu yazılmamışsa [location] ve [phone]
// `null`'dır.
typedef ContentPlace = ({String name, String address, LatLng? location, String? phone});
// Yerler ve [from] noktasına metre cinsinden kuş uçuşu uzaklıkları, yakından uzağa. Yeri yazılmamış olanlar
// sona kalır; [from] bilinmiyorsa sıra değişmez.
List<({ContentPlace place, double? meters})> placesByDistance(List<ContentPlace> places, LatLng? from);
// Haber konuları. Kesinti ve yol çalışması gibi aksaklıklar haber değildir; kısa süreli durumlar [CityStory]
// ile halkalarda bildirilir.
enum NewsCategory {
  project('Şehir Projesi'),
  event('Etkinlik'),
  transport('Ulaşım'),
  environment('Çevre');
  final String label;
}
// `news` belgesi: şehrin olumlu gelişmeleri ve etkinlikleri, ör. açılan köprü, yenilenen park, konser. Süresi
// dolmaz.
class NewsItem {
  const NewsItem({required this.id, required this.title, required this.category, required this.publishedAt,
      this.summary = '', this.body = '', this.image, this.details = const [], this.sample = false});
  final String id;
  final String title;
  final NewsCategory category;
  final DateTime publishedAt;
  // Listede ve haberin başında gösterilen kısa açıklama.
  final String summary;  // varsayılan: ''
  // Haber metni; paragraflar boş satırla ayrılır.
  final String body;  // varsayılan: ''
  // Uygulamadaki hazır görselin adı; yoksa kategoriye özgü çizim gösterilir.
  final String? image;
  final List<ContentDetail> details;  // varsayılan: const []
  // Kurgusal örnek içerik; ekranda böyle belirtilir.
  final bool sample;  // varsayılan: false
}
// Ana sayfadaki halkalar, gösterim sırasıyla. Yayında durumu olmayan halka görünmez.
enum StoryChannel {
  outage('Su Kesintisi'),
  power('Elektrik Kesintisi'),
  pharmacy('Nöbetçi Eczane'),
  assembly('Toplanma'),
  roadwork('Yol Çalışması'),
  notices('Cenaze Duyuruları');
  final String label;
}
// Bir halkanın içindeki tek durum. Kesintiler, yol çalışmaları ve acil toplanma yerleri `city_stories`
// belgesidir; nöbetçi eczaneler [DutyRoster] çizelgesinden, cenaze duyuruları vefat bildirimlerinden
// hazırlanır.
class CityStory {
  const CityStory({required this.id, required this.channel, required this.headline, required this.publishedAt,
      this.description = '', this.details = const [], this.places = const [], this.expiresAt, this.noticeId,
      this.sample = false});
  // Bitişi ayrıca yazılmamış durum bu kadar yayında kalır.
  static const lifetime = Duration(days: 1);
  final String id;
  final StoryChannel channel;
  final String headline;
  final String description;  // varsayılan: ''
  final List<ContentDetail> details;  // varsayılan: const []
  final List<ContentPlace> places;  // varsayılan: const []
  final DateTime publishedAt;
  // Bir günden farklı sürecekse durumun kalkacağı an.
  final DateTime? expiresAt;
  // Cenaze duyurusunda vefat bildiriminin kimliği.
  final String? noticeId;
  final bool sample;  // varsayılan: false
  bool isLive(DateTime now) => !now.isBefore(publishedAt) && now.isBefore(expiresAt ??
      publishedAt.add(lifetime));
}
// `pharmacies` belgesi: eczane ve olağan çalışma saatleri. Gece ve tatil nöbetleri [DutyRoster]
// çizelgesindedir.
class Pharmacy {
  const Pharmacy({required this.id, required this.place, required this.opensAt, required this.closesAt, required
      this.weekdays, this.sample = false});
  final String id;
  final ContentPlace place;
  // Açılış ve kapanış dakikası, ör. 09.00 için 540, 19.00 için 1140.
  final int opensAt;
  final int closesAt;
  // Açık olduğu günler; 1 pazartesi, 7 pazar.
  final Set<int> weekdays;
  final bool sample;  // varsayılan: false
  bool isOpen(DateTime now);
}
// `duty_pharmacies` belgesi: haftanın bir gününde nöbetçi olan eczaneler. Çizelge her hafta kendiliğinden
// tekrarlanır.
class DutyRoster {
  const DutyRoster({required this.weekday, required this.startsAt, required this.endsAt, required
      this.pharmacies, this.sample = false});
  // 1 pazartesi, 7 pazar.
  final int weekday;
  // Mesainin bitip nöbetin başladığı dakika, ör. 19.00 için 1140.
  final int startsAt;
  // Nöbetin ertesi sabah bittiği dakika, ör. 09.00 için 540.
  final int endsAt;
  final List<ContentPlace> pharmacies;
  final bool sample;  // varsayılan: false
  // [day] günü başlayan nöbetin başlangıcı ve bitişi.
  (DateTime, DateTime) shiftOn(DateTime day);
}
// `help_articles` belgesi: Yardım ve Destek ekranındaki soru ve yanıtı.
class HelpArticle {
  const HelpArticle({required this.id, required this.question, required this.answer});
  final String id;
  final String question;
  final String answer;
}
- Pharmacy.isOpen: gün weekdays içinde ve opensAt ≤ dakika < closesAt ise açık.
- DutyRoster.shiftOn(day): başlangıç o gün startsAt, bitiş ertesi gün endsAt.
- placesByDistance: from yoksa sıra değişmez; konumu olmayanlar sonda ve uzaklıksızdır.

// lib/models/city_place.dart
// dışa aktarır (export): package:latlong2/latlong.dart show LatLng
// Kent Rehberi'ndeki iki bölüm.
enum PlaceGroup {
  sight('Görülecek Yerler'),
  facility('Tesisler');
  final String label;
}
// Yerin türü; hangi bölümde görüneceğini de belirler.
enum PlaceType {
  historic('Tarihi Yer', PlaceGroup.sight),
  museum('Müze', PlaceGroup.sight),
  park('Park', PlaceGroup.sight),
  library('Kütüphane', PlaceGroup.facility),
  sports('Spor Tesisi', PlaceGroup.facility),
  culture('Kültür Merkezi', PlaceGroup.facility),
  youth('Gençlik Merkezi', PlaceGroup.facility);
  final String label;
  final PlaceGroup group;
}
// `city_places` belgesi: şehrin görülecek yeri ya da belediye tesisi.
class CityPlace {
  const CityPlace({required this.id, required this.name, required this.type, required this.location,
      this.district = '', this.summary = '', this.body = '', this.image, this.details = const [], this.sample =
      false});
  final String id;
  final String name;
  final PlaceType type;
  final LatLng location;
  // Mahalle ve ilçe, ör. "Kale Mahallesi, Altındağ".
  final String district;  // varsayılan: ''
  // Listede ve ayrıntının başında gösterilen kısa tanıtım.
  final String summary;  // varsayılan: ''
  // Tanıtım metni; paragraflar boş satırla ayrılır.
  final String body;  // varsayılan: ''
  // Uygulamadaki hazır görselin adı; yoksa türünün simgesi gösterilir.
  final String? image;
  final List<ContentDetail> details;  // varsayılan: const []
  final bool sample;  // varsayılan: false
  PlaceGroup get group => type.group;
}
// lib/models/city_weather.dart
// Gökyüzünün durumu ve ekrandaki adı.
enum WeatherKind {
  clear('Açık'),
  fewClouds('Az bulutlu'),
  partlyCloudy('Parçalı bulutlu'),
  cloudy('Bulutlu'),
  fog('Sisli'),
  drizzle('Çiseleme'),
  rain('Yağmurlu'),
  showers('Sağanak yağışlı'),
  snow('Kar yağışlı'),
  storm('Gök gürültülü fırtına');
  final String label;
  // Dünya Meteoroloji Örgütü (WMO) hava kodunun karşılığı.
  static WeatherKind fromCode(int code);
}
// Bir günün hava tahmini; sıcaklıklar santigrat derecedir.
typedef DayForecast = ({DateTime day, WeatherKind kind, int low, int high});
// Şehrin o anki havası ve önündeki günlerin tahmini.
class CityWeather {
  const CityWeather({required this.time, required this.temperature, required this.feelsLike, required this.kind,
      required this.isDay, this.days = const []});
  // Ölçümün şehirdeki saati.
  final DateTime time;
  final int temperature;
  final int feelsLike;
  final WeatherKind kind;
  // Yanlışsa açık havada güneş yerine ay gösterilir.
  final bool isDay;
  // Bugünden başlayarak günlük tahminler.
  final List<DayForecast> days;  // varsayılan: const []
}
fromCode (WMO): 0 açık, 1 az bulutlu, 2 parçalı bulutlu, 3 bulutlu, 48'e kadar sisli, 57'ye kadar çiseleme,
67'ye kadar yağmurlu, 77'ye kadar kar, 82'ye kadar sağanak, 86'ya kadar kar, üstü fırtına.

// lib/models/market_rates.dart
// Döviz ve değerli maden fiyatları; tutarlar kuruştur.
class MarketRates {
  const MarketRates({required this.date, required this.usd, required this.eur, required this.goldGram, required
      this.silverGram});
  // Fiyatların ait olduğu gün.
  final DateTime date;
  final int usd;
  final int eur;
  final int goldGram;
  final int silverGram;
}

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/models/city_content.dart
- List<({ContentPlace place, double? meters})> placesByDistance(List<ContentPlace> places, LatLng? from) → Yerler ve
  from noktasına metre cinsinden kuş uçuşu uzaklıkları, yakından uzağa.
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
