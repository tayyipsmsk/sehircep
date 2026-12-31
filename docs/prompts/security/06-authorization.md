# 06 – Yetkilendirme

**Amaç:** Rol, birim ve yetki tablosunu kurmak; her ekranı ve işlemi yetkiye göre açmak.

**Bağlam:** P-3.1 modelleri, P-4.3 kuralları ve [06 – Kimlik ve Yetki](../../06-authentication-authorization.md) (yetki matrisi). Gereksinimler: FR-1.6, FR-10.3. Bu küme iki dosyadır; diğer P-6.x promptları ve misafir kullanımının kriteri (AC-6.6) [Kimlik Doğrulama](06-authentication.md) dosyasındadır, promptlar numara sırasıyla çalıştırılır.

## Promptlar

### P-6.3 – Yetki tablosu, birimler ve roller

```text
// lib/providers/access_control.dart
// Merkezi rol–yetki tablosu. Oturum açılırken Firestore'daki `roles` koleksiyonundan yüklenir; Sistem
// Yöneticisi rol ekranından değiştirir ve tüm ekranlar değişikliği anında görür. Kaydetme işini
// [OrganizationStore] yapar; bu sınıf yalnızca bellekteki tabloyu tutar.
class AccessControl extends ChangeNotifier {
  static final AccessControl instance = AccessControl._();
  // Sistem Yöneticisinin yetkileri kilitlidir; kimse yönetim erişimini kaybedip sistemi kilitleyemez.
  static bool isLocked(UserRole role) => role == UserRole.systemAdmin;
  Set<Permission> permissionsOf(UserRole role) => Set.unmodifiable(_permissions[role] ?? const <Permission>{});
  // Başlangıç verisindeki varsayılan yetkiler (`tool/firebase` ile aynı).
  static Set<Permission> defaultsOf(UserRole role) => Set.unmodifiable(_defaultPermissions[role] ?? const
      <Permission>{});
  bool can(UserRole role, Permission permission) => _permissions[role]?.contains(permission) ?? false;
  bool setPermission(UserRole role, Permission permission, bool enabled);
  // Firestore'dan okunan tabloyu uygular. Tabloda olmayan roller varsayılan yetkileriyle kalır; kilitli Sistem
  // Yöneticisi her zaman tam yetkilidir.
  void load(Map<UserRole, Set<Permission>> table);
  void reset();
}
Varsayılan yetkiler (roles belgesi yoksa kullanılır):
- systemAdmin: viewAllTickets, assignTickets, reviewTickets, viewStatistics, manageUsers, manageRoles,
  manageDepartments, manageNotices (kilitli; Firestore'da kısılsa da tam yetkili)
- unitManager: viewDepartmentTickets, assignTickets, reviewTickets, viewStatistics
- fieldTeam: viewTeamTasks, workOnTasks
- citizen: createRequests, supportReports
- observer: viewAllTickets, viewStatistics

// lib/core/access/access_rules.dart
// dışa aktarır (export): models/app_user.dart, providers/access_control.dart
// Yetki kontrolü merkezi [AccessControl] tablosu üzerinden yapılır.
extension UserPermissions on AppUser {
  bool can(Permission permission) => active && AccessControl.instance.can(role, permission);
}
// Talebin sorumlu birimi. Atama yapıldıysa atanan birim esastır.
String responsibleDepartment(OperationTicket ticket);
// Yönetici atama ekranında önerilen birim: kategorinin bağlı olduğu birim (`report_categories`).
String suggestedDepartment(OperationTicket ticket) => ticket.department;
// Kullanıcının bir talebi görüp göremeyeceği. Görünürlük rol adına göre değil, rolün sahip olduğu görüntüleme
// yetkisine göre belirlenir.
bool canViewTicket(AppUser user, OperationTicket ticket);
// İşlem yetkisi: hem yetki hem de talebi görme hakkı gerekir. Böylece bir birim yöneticisi başka birimin
// talebinde işlem yapamaz.
bool canActOnTicket(AppUser user, OperationTicket ticket, Permission action) => user.can(action) &&
    canViewTicket(user, ticket);
canViewTicket: pasif kullanıcı göremez; viewAllTickets hepsini; viewDepartmentTickets sorumlu birimi kendi birimi
olanı; viewTeamTasks yalnızca bir ekibe atanmış talepleri ve bunlardan kendi ekibininkini görür (department null ise bütün
ekiplerinkini). assignedTeam boş metinse talep atanmamıştır. responsibleDepartment: atanmış ekip varsa o, yoksa
kategorinin birimi.

// lib/repositories/organization_repository.dart
// dışa aktarır (export): models/department.dart
// Kimlik ve yetki verisi: `departments`, `roles` ve Sistem Yöneticisinin yönettiği `users` belgeleri. Güvenlik
// kuralları yazmayı yalnızca aktif Sistem Yöneticisine izin verir.
abstract class OrganizationRepository {
  static OrganizationRepository instance = FirestoreOrganizationRepository();
  // Birimler, [Department.order] sırasıyla.
  Future<List<Department>> fetchDepartments();
  Future<void> addDepartment(Department department);
  Future<void> removeDepartment(String id);
  // `roles` koleksiyonundaki yetki tablosu. Belgesi olmayan rol tabloda yer almaz; uygulama o rol için
  // varsayılan yetkileri kullanır.
  Future<Map<UserRole, Set<Permission>>> fetchRolePermissions();
  Future<void> saveRolePermissions(UserRole role, Set<Permission> permissions);
  // Tüm kullanıcılar (yalnızca Sistem Yöneticisi okuyabilir). [departmentNames] birim kimliğini görünen ada
  // çevirir.
  Future<List<AppUser>> fetchUsers({required Map<String, String> departmentNames});
  // Yeni personelin belgesini yazar; hesap Authentication'da açılmıştır.
  Future<void> createUser(AppUser user, {required String? departmentId});
  // Ad, rol, birim ve aktiflik değişikliklerini kaydeder.
  Future<void> updateUser(AppUser user, {required String? departmentId});
}

// lib/providers/organization_store.dart
// Birimler, rol yetkileri ve (Sistem Yöneticisi için) kullanıcılar. Veriler Firestore'dan okunur; değişiklikler
// önce Firestore'a yazılır, başarılı olursa ekranlara yansır. Hata olursa ekranda gösterilecek Türkçe açıklama
// döner ve hiçbir şey değişmez.
class OrganizationStore extends ChangeNotifier {
  static final OrganizationStore instance = OrganizationStore._();
  List<AppUser> get users => List.unmodifiable(_users);
  // Birim adları, listelenme sırasıyla.
  List<String> get departments => [for (final d in _departments) d.name];
  // Birim kimliği → görünen ad.
  Map<String, String> get departmentNames => { for (final d in _departments) d.id: d.name };
  String? departmentIdOf(String? name);
  AppUser? userById(String id);
  AppUser? userByEmail(String email);
  // Oturum açılırken birimleri ve rol yetkilerini okur. Hata olursa [AppFailure] fırlatılır.
  Future<void> load();
  // Sistem Yöneticisinin yönetim ekranları için tüm kullanıcıları okur.
  Future<void> loadUsers();
  // Oturum kapanınca kullanıcı listesi bellekte kalmaz.
  void clearUsers();
  // Doğrulama hatası varsa açıklamasını döner; başarılıysa `null`.
  String? validateUser(AppUser user, {String? excludingId});
  // Yeni personel: Authentication'da hesap açılır, `users` belgesi yazılır ve kişiye şifresini belirlemesi için
  // e-posta gönderilir.
  Future<String?> addUser(AppUser draft);
  // Ad, rol, birim ve aktiflik değişikliği. E-posta giriş adresi olduğundan burada değiştirilmez.
  Future<String?> updateUser(AppUser updated);
  Future<String?> addDepartment(String name);
  // Bağlı kullanıcısı, talebi veya bildirim kategorisi olan birim silinemez (veri bütünlüğü).
  Future<String?> removeDepartment(String name, { required bool hasTickets});
  // Rol yetkisini açar ya da kapatır. Değişiklik ekranlara hemen yansır; kaydedilemezse geri alınır ve hata
  // açıklaması döner.
  Future<String?> setPermission(UserRole role, Permission permission, bool enabled);
}
Doğrulama açıklamaları: "Ad soyad girin.", "Geçerli bir e-posta adresi girin.", "Bu e-posta adresiyle kayıtlı bir
kullanıcı var.", "{rol} için birim seçin.", "Kullanıcı bulunamadı.", "Sistemde en az bir aktif Sistem Yöneticisi
kalmalıdır.", "Birim adı girin.", "Bu adla bir birim zaten var.", "Birim bulunamadı.", "Bu birime bağlı kullanıcılar
var; önce onları başka birime taşıyın.", "Bu birime ait talepler var; birim silinemez.", "Arıza bildirimi kategorileri
bu birime bağlı; birim silinemez."
addDepartment: ad kırpılır; kimlik departmentSlug(ad). Kimliği ya da küçük harfe çevrilmiş adı aynı olan birim varsa "zaten var".
removeDepartment sırası: birim yok, bağlı kullanıcı, hasTickets, sonra ReportRepository.instance.fetchCategories ile kategori.
Yeni birimin order değeri en büyük değerin bir fazlasıdır. setPermission yazılamazsa değişikliği geri alır.
OrganizationStore.reset(): yalnızca testler için (@visibleForTesting). Kullanıcı listesini boşaltır, birimleri P-5.2'deki altı
belediye birimine döndürür.
validateUser sırası: ad kırpılınca 2 harften kısaysa "Ad soyad girin.", @ içermeyen e-posta, aynı e-posta, eksik birim.
setPermission: kilitli ya da değişmeyen yetkide bir şey kaydetmeden null döner; kayıt başarısızsa yetki eski haline alınır.

OrganizationStore'un Firestore'dan önceki varsayılan birimleri P-5.2 listesiyle aynıdır: Fen İşleri, Elektrik ve Aydınlatma,
Temizlik İşleri, Su ve Kanalizasyon, Park ve Bahçeler, Veteriner İşleri. Yazma hataları: permission-denied "Bu işlem için
yetkiniz yok.", unavailable bağlantı metni, diğerleri "İşlem kaydedilemedi. Lütfen tekrar deneyin."
```

### P-6.8 – Giriş ve yetki kapısı

```text
// lib/core/auth_gate.dart
// Giriş ya da yetki gerektiren bir işlemi korur. Misafire neden giriş istendiği anlatılır. [permission]
// verilmişse ve rolünde kapalıysa oturumu açık kişiye işlemin kapalı olduğu söylenir; böylece doldurduğu form
// en sonda reddedilmez. Diğer durumlarda [action] çalışır.
void requireSignIn(BuildContext context, { required String reason, required VoidCallback action, Permission?
    permission});
// Sık kullanılan giriş gerekçeleri; ekranlar arasında aynı dil korunur.
abstract final class SignInReason {
  static const report = 'Arıza bildirimi oluşturmak ve sürecini takip etmek için hesabınızla giriş yapmanız
      gerekir.';
  static const requests = 'Bildirim ve taleplerinizi görmek için hesabınızla giriş yapın.';
  static const profile = 'Profil ve hesap ayarlarınız için giriş yapmanız gerekir.';
  static const notifications = 'Size özel bildirimleri görmek için hesabınızla giriş yapın.';
  static const support = 'Bir bildirime destek vermek için hesabınızla giriş yapın. Böylece her kişi yalnızca
      bir kez destek verebilir.';
  static const funeral = 'Vefat bildirimi yapmak için hesabınızla giriş yapmanız gerekir. Cenaze duyurularını ve
      mezar yeri aramasını giriş yapmadan kullanabilirsiniz.';
  static const transitCard = 'Ulaşım kartınızı ve bakiyenizi görmek için hesabınızla giriş yapın. Hatları ve
      durakları giriş yapmadan kullanabilirsiniz.';
}

- Misafire alt pencere (showModalBottomSheet; ölçüler yerleşim dosyasında): lock_person_outlined 40, "Bu işlem için giriş yapın", gerekçe; "Giriş yap" (returnToLogin),
  "Hesap oluştur" (kayıt ekranı), "Şimdi değil".
- Yetkisi kapalı kişiye: block_rounded, "Bu işlem şu anda kapalı"; supportReports için "Bildirimlere destek verme ve
  beğenme şu anda hesabınıza kapalı.", diğerlerinde "Bildirim yapma ve bildirimlerinizi değiştirme şu anda hesabınıza
  kapalı. Önceki bildirimlerinizi İşlemlerim ekranında görebilirsiniz."; "Tamam".
- Form doldurulmadan önce, işlemi başlatan düğmede çağrılır.
Pencere: showDragHandle, isScrollControlled, zemin beyaz; SafeArea içinde SingleChildScrollView, dolgu 24,0,24,20, çapraz stretch.
simge 40 primary · 12 · başlık ortalı 19/w800 ink · 8 · gerekçe ortalı 14 muted satır 1.4 · 20 · düğmeler. "Giriş yap" ve
"Tamam" FilledButton (zemin primary, en az boy 50) · 8 · "Hesap oluştur" OutlinedButton (ön renk primary, en az boy 50) ·
"Şimdi değil" TextButton (muted). Her düğme önce pencereyi kapatır; "Hesap oluştur" kayıt ekranını push ile açar.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/06-authorization.md](../screens/06-authorization.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-6.8** Görünürlük ve işlem yetkisi role ve birime göre denetlenir.
- **AC-6.9** Rolden kaldırılan yetki anında uygulanır; Sistem Yöneticisinin yetkileri kilitlidir.
- **AC-6.10** Yetkisi kapatılan vatandaş form açamaz, destek veremez; nedeni açıklanır.

## Kapsam Dışı

Kişiye özel yetki. Yetkiler role verilir, kişiye değil.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-6.3 | `lib/repositories/organization_repository.dart`, `lib/providers/organization_store.dart`, `lib/providers/access_control.dart`, `lib/core/access/access_rules.dart` |
| P-6.8 | `lib/core/auth_gate.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/access_control_test.dart`

- AC-6.8 Görünürlük: Sistem Yöneticisi ve Gözlemci tüm talepleri görür
- AC-6.8 Görünürlük: Birim Yöneticisi yalnızca kendi biriminin taleplerini görür
- AC-6.8 Görünürlük: Saha Ekibi yalnızca kendi ekibine atanan görevleri görür
- AC-6.8 Görünürlük: Vatandaş operasyon taleplerini göremez
- AC-6.8 İşlem bazında yetki: Gözlemci atama ve onay yapamaz
- AC-6.8 İşlem bazında yetki: Birim Yöneticisi başka birimin talebinde işlem yapamaz
- AC-6.8 İşlem bazında yetki: Saha Ekibi başka ekibin görevini başlatamaz
- AC-6.8 İşlem bazında yetki: Pasif kullanıcı hiçbir işlem yapamaz
- AC-6.9 Merkezi rol yönetimi: Rolden kaldırılan yetki o roldeki kullanıcılara anında uygulanır
- AC-6.9 Merkezi rol yönetimi: Sistem Yöneticisi yetkileri değiştirilemez

`test/closed_permissions_test.dart`

- AC-6.10 Bildirim yapma kapalıyken: $name arıza formunu açmaz
- AC-6.10 Bildirim yapma kapalıyken: vefat bildirimi formu açılmaz
- AC-6.10 Bildirim yapma kapalıyken: kendi bildirimi iptal edilmez, duyurusu değişmez
- AC-6.10 Bildirim yapma kapalıyken: destekleme açık kalır
- AC-6.10 Destekleme kapalıyken: bildirim desteklenmez, sayı değişmez
- AC-6.10 Destekleme kapalıyken: benzer bildirim uyarısı desteklemeyi önermez

`test/organization_test.dart`

- AC-6.9 Oturum açılırken Firestore verisi: rol yetkileri ve birimler Firestore'dan okunur
- AC-6.9 Oturum açılırken Firestore verisi: Sistem Yöneticisi rolü Firestore'da kısılsa da tam yetkilidir
