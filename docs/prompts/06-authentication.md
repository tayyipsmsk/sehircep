# 06 – Kimlik Doğrulama ve Yetki

**Amaç:** Kayıt, giriş, oturumun geri yüklenmesi, misafir kullanımı ve işlem bazında yetki denetimini kurmak.

**Bağlam:** P-3.1 modelleri, P-4.3 kuralları ve [06 – Kimlik ve Yetki](../06-authentication-authorization.md). Gereksinimler: FR-1.1 – FR-1.7.

## Promptlar

### P-6.1 – Kimlik doğrulama servisi

```text
// lib/services/auth_service.dart
// dışa aktarır (export): core/app_failure.dart
// Kimlik doğrulama işlemleri. Uygulama Firebase Authentication kullanır; testler [instance] yerine internete
// bağlanmayan sahte bir servis koyar.
abstract class AuthService {
  static AuthService instance = FirebaseAuthService();
  // Oturumu açık kullanıcının kimliği; oturum yoksa `null`.
  String? get currentUserId;
  // Uygulama açılırken önceki oturumun geri yüklenmesini bekler ve oturumu açık kullanıcının kimliğini döner.
  // Web'de bu işlem birkaç an sürer.
  Future<String?> restoreSession();
  // Başarılı girişte kullanıcı kimliğini döner.
  Future<String> signIn({required String email, required String password});
  // Yeni hesap açar ve oturumu açar; kullanıcı kimliğini döner.
  Future<String> register({required String email, required String password});
  Future<void> sendPasswordReset(String email);
  // Mevcut şifre doğrulandıktan sonra şifreyi değiştirir.
  Future<void> changePassword({required String currentPassword, required String newPassword});
  // Sistem Yöneticisinin eklediği personel için hesap açar ve kişiye şifresini belirlemesi için e-posta
  // gönderir; yöneticinin oturumu açık kalır. [onCreated] kullanıcı belgesini yazar; yazılamazsa açılan hesap
  // geri silinir ve hata fırlatılır. Yeni hesabın kimliğini döner.
  Future<String> createStaffAccount({required String email, required Future<void> Function(String uid)
      onCreated});
  // Kayıt yarıda kalırsa (profil belgesi yazılamazsa) açılan hesabı siler.
  Future<void> deleteCurrentAccount();
  Future<void> signOut();
}

FirebaseAuthService:
- restoreSession: currentUser yoksa authStateChanges'in ilk olayını bekler.
- sendPasswordReset: dil kodu 'tr' ile sıfırlama e-postası.
- changePassword: önce mevcut şifreyle yeniden doğrular; yanlışsa "Mevcut şifreniz hatalı."; oturum yoksa
  "Oturumunuz kapanmış. Lütfen yeniden giriş yapın."
- createStaffAccount: yöneticinin oturumu kapanmasın diye 'personel-hesabi' adlı ikinci bir Firebase uygulaması
  kullanır. Hesap, Random.secure ile üretilen 32 karakterlik geçici şifreyle açılır, onCreated(uid) çağrılır,
  sıfırlama e-postası gönderilir, ikinci oturum kapatılır. onCreated hata verirse hesap silinir; e-posta gönderilemezse
  hesap kalır, hata yukarı iletilir. E-posta kayıtlıysa
  "Bu e-posta adresiyle açılmış bir hesap var. Kişiyi listeden bulup rolünü değiştirebilirsiniz."

Hata kodlarının Türkçesi:
- wrong-password, invalid-credential, user-not-found, invalid-login-credentials → "E-posta adresi veya şifre hatalı."
- invalid-email → "Geçerli bir e-posta adresi girin."
- user-disabled → "Bu hesap kapatılmış. Sistem yöneticinizle görüşün."
- email-already-in-use → "Bu e-posta adresiyle kayıtlı bir hesap var. Giriş yapmayı deneyin."
- weak-password → "Şifre çok zayıf. Harf ve rakam içeren daha uzun bir şifre seçin."
- too-many-requests → "Çok sayıda deneme yapıldı. Lütfen biraz sonra tekrar deneyin."
- network-request-failed → "İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin."
- requires-recent-login → "Güvenliğiniz için yeniden giriş yapıp tekrar deneyin."
- diğer → "İşlem tamamlanamadı. Lütfen tekrar deneyin."
Personel için geçici şifre 32 karakterdir ve Random.secure ile şu harflerden seçilir (karışan l, I, O, 0, 1 yoktur):
ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#%

Personel hesabı ikinci bir Firebase uygulaması örneğiyle açılır; geçici şifre Random.secure ile 32 karakterdir
(birbirine karışan harf ve rakamlar kullanılmaz) ve hiçbir yerde gösterilmez. İkinci örneğin adı "personel-hesabi";
öykünücü açıkken o da öykünücüye bağlanır.
```

### P-6.2 – Kullanıcı deposu

```text
// lib/repositories/user_repository.dart
// Kullanıcının hesap bilgileri ([user]) ile profilde girdiği ek bilgiler ([details]) ve gördüğü durumlar
// ([seenStories]: durum kimliği ve görülen içeriğin yayım zamanı); hepsi Firestore'da aynı `users` belgesinde
// durur.
typedef UserProfile = ({AppUser user, ProfileDetails details, Map<String, DateTime> seenStories});
// `users` koleksiyonu. Belge kimliği, Firebase Authentication'daki kullanıcı kimliğiyle (uid) aynıdır.
abstract class UserRepository {
  static UserRepository instance = FirestoreUserRepository();
  // Kullanıcı belgesi yoksa `null` döner. [departmentNames] belgedeki birim kimliğini görünen ada çevirir
  // (`departments` koleksiyonundan okunur).
  Future<UserProfile?> fetch(String uid, { Map<String, String> departmentNames = const {}});
  // Kayıt ekranından açılan hesap için belge oluşturur; rol her zaman Vatandaş'tır (güvenlik kuralları da başka
  // rolü kabul etmez).
  Future<void> createCitizen({required String uid, required String name, required String email, String phone =
      ''});
  // Kullanıcının kendi değiştirebildiği alanları kaydeder.
  Future<void> saveProfile(String uid, { required String name, required ProfileDetails details});
  Future<void> saveNotificationPrefs(String uid, Map<NotificationTopic, bool> prefs);
  // Görülen durumları hesaba kaydeder; başka telefonda da görülmüş sayılır.
  Future<void> saveSeenStories(String uid, Map<String, DateTime> seen);
}

- createCitizen: name, email, role 'citizen', departmentId null, active true, phone, district '',
  notificationPrefs (varsayılanlar), createdAt, updatedAt.
- saveProfile yalnızca name, phone, district, notificationPrefs, updatedAt alanlarını günceller.
- Bilinmeyen rol 'citizen' sayılır; eksik tercih varsayılan değerini, eksik active true değerini alır.
- Hata açıklamaları: yetki yok → "Bu işlem için yetkiniz yok."; bağlantı yok → "Sunucuya ulaşılamadı. İnternet
  bağlantınızı kontrol edip tekrar deneyin."; diğer → "Bilgiler kaydedilemedi. Lütfen tekrar deneyin."
```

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

### P-6.4 – Oturum

```text
// lib/providers/session_store.dart
// Uygulamadaki oturum: giriş yapmış kullanıcı ya da misafir. Misafir; duyuru, ulaşım, harita gibi herkese açık
// bilgileri görebilir, ancak bildirim, talep, destek ve kişisel ekranlar için giriş yapmalıdır. Giriş ve kayıt
// Firebase Authentication ile yapılır; kullanıcının adı, rolü ve birimi Firestore'daki `users` belgesinden,
// birimler ve rol yetkileri `departments` ve `roles` koleksiyonlarından okunur.
class SessionStore extends ChangeNotifier {
  static final instance = SessionStore._();
  AppUser? get user => _user;
  bool get isGuest => _user == null;
  // Oturumdaki kullanıcıyı ayarlar (giriş sonrası ve testlerde).
  void signIn(AppUser user);
  // E-posta ve şifreyle giriş. Hata olursa ekranda gösterilecek [AppFailure] fırlatılır ve oturum açık kalmaz.
  Future<AppUser> signInWithEmail({required String email, required String password});
  // Vatandaş kaydı: hesap açılır, `users` belgesi yazılır ve oturum açılır.
  Future<AppUser> registerCitizen({required String name, required String email, required String phone, required
      String password});
  // Uygulama açılırken önceki oturumu geri yükler; oturum yoksa `null`.
  Future<AppUser?> restoreSession();
  // Kişisel Bilgiler ekranında değiştirilen ad ve ek bilgileri kaydeder. Kayıt başarısız olursa [AppFailure]
  // fırlatılır, bilgiler değişmez.
  Future<void> saveProfile({required String name, required ProfileDetails details});
  void continueAsGuest() => signOut();
  void signOut();
}
// Ad soyadın baş harfi; avatar ve menü başlığında kullanılır.
String initialsOf(String name);

Oturum açma sırası (giriş, kayıt ve geri yükleme için ortak):
1. OrganizationStore.load() → birimler ve rol yetkileri
2. UserRepository.fetch(uid). Belge yoksa çıkış yap ve "Hesap bilgileriniz bulunamadı. Sistem yöneticinizle
   görüşün."; hesap pasifse çıkış yap ve "Bu hesap pasif durumda. Sistem yöneticinizle görüşün."
3. manageUsers yetkisi varsa kullanıcı listesini yükle
4. Profil bilgilerini, görülen durumları ve (beklemeden) profil fotoğrafını yükle
5. user'ı ayarla; OperationsStore ve CitizenFeedStore'u bu kullanıcıya bağla
Sıra _openSession(uid) içinde tek yerdedir. 1–3. adımlarda AppFailure gelirse (bağlantı hatası dahil) Authentication
oturumu da kapatılır ve hata çağırana iletilir. signIn(user) yalnızca bellekteki kullanıcıyı ayarlar ve dinleyenlere haber
verir; mağazaları _openSession bağlar.

- E-posta kırpılıp küçük harfe çevrilir. Kayıtta kullanıcı belgesi yazılamazsa açılan hesap silinir.
- signOut: kullanıcıyı, görülen durumları, fotoğrafı ve kullanıcı listesini bellekten siler, canlı izlemeleri
  kapatır, Authentication oturumunu kapatır.
- initialsOf: adın ilk harfi, Türkçe büyük harfle (i → İ); ad boşsa "?".

ProfileStore (P-17.1), CityStoryStore (P-7.2), CitizenFeedStore (P-10.1) ve OperationsStore (P-11.1) kendi kümelerinde
yazılır; imzaları o kümelerdeki sözleşmelerdir.

lib/core/navigation.dart – returnToLogin(context): oturumu kapatır, bütün ekran yığınını temizleyip giriş ekranını
açar.
SessionStore.signInCitizen({required String email, String? name}): yalnızca testler için (@visibleForTesting). Firebase'e gitmeden vatandaş
rolünde (kimliği 'citizen-{email}') oturum açar ve CitizenFeedStore'u bağlar.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/core/navigation.dart
- void returnToLogin(BuildContext context) → Oturumu kapatıp tüm ekran yığınını temizleyerek giriş ekranına döner.
```

### P-6.5 – Açılış ekranı

```text
lib/screens/auth/startup_screen.dart – StartupScreen. Uygulama açılırken oturumu geri yükler ve markayı tanıtır.

- 1600 ms'lik animasyon: SmartCityLogo (144) ortada başlar; adı ve sloganı sağında açılır. Açılma .10–.45
  (easeInOutCubic, SizeTransition yatay), belirme .25–.55 (easeOut). Uygulama adı 36/w800 SmartCityLogo.ink, harf
  aralığı −.4; slogan 14, 0xFF51647A; logodan 22 uzakta. Yazı ölçeğinden etkilenmez; sığmazsa küçülür (FittedBox).
- Column: Spacer, marka, Expanded(durum alanı). Logo böylece tam ortada kalır, durum alanı altındadır. Animasyon bittiğinde oturum hâlâ açılıyorsa 28'lik gösterge ve
  "Oturumunuz açılıyor…".
- Oturum varsa homeForUser(user), yoksa LoginScreen; animasyon bitmeden geçilmez.
- Hata: cloud_off_rounded 36, açıklama, "Tekrar dene" (FilledButton, 50 yükseklik) ve "Giriş ekranına git"
  (yalnızca LoginScreen'i gösterir).

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/auth/startup_screen.dart
- StartupScreen() → Uygulamanın açılış ekranı.
```

### P-6.6 – Giriş ekranı

```text
lib/screens/auth/login_screen.dart – LoginScreen. En çok 440 genişlikte, kaydırılabilir, dolgu 24,28,24,24.

Yukarıdan aşağıya: SmartCityLogo 100 · 10 · uygulama adı 28/w800 (SmartCityLogo.ink) · 4 · slogan 14 muted · 34 ·
"Hoş geldiniz" (headlineSmall, w800) · 4 · "Devam etmek için hesabınıza giriş yapın." 14 muted · 20 ·
"E-posta adresi" alanı (mail_outline_rounded) · 14 · "Şifre" alanı (lock_outline_rounded, göster/gizle düğmesi,
ipuçları "Şifreyi göster" / "Şifreyi gizle") · sağa yaslı "Şifremi unuttum" · "Giriş yap" (FilledButton, 54 yükseklik,
22 yarıçap, 16/w700) · 10 · "Misafir olarak devam et" (OutlinedButton, explore_outlined, 50 yükseklik) · 8 ·
"Hesabınız yok mu?" + "Kayıt olun".

Doğrulama: "E-posta adresinizi girin.", "@" yoksa "Geçerli bir e-posta adresi girin.", "Şifrenizi girin.", 6
karakterden kısaysa "Şifre en az 6 karakter olmalı."
Giriş başarılıysa homeForUser(user), bütün ekran yığınının yerine açılır (pushAndRemoveUntil). Kayıttan sonra da böyledir;
kayıtta ardından clearSnackBars çağrılır ve "Hesabınız oluşturuldu, hoş geldiniz!" yazılır.
Giriş sürerken düğmede gösterge döner ve ikinci istek gönderilmez. Hata SnackBar ile gösterilir.

homeForUser(user): citizen → CitizenHomeScreen, fieldTeam → FieldTeamPanel, unitManager → UnitManagerPanel,
systemAdmin → AdminPanel, observer → ObserverPanel. Personel panelleri onLogout olarak returnToLogin alır.

PasswordResetSheet (alt pencere): lock_reset_rounded 40, "Şifrenizi yenileyin", "Hesabınıza kayıtlı e-posta adresini
girin; şifre yenileme bağlantısını gönderelim.", e-posta alanı (giriş ekranındaki adresle dolu), "Bağlantı gönder".
Gönderilince mark_email_read_outlined, "E-postanızı kontrol edin", "{adres} adresine kayıtlı bir hesap varsa şifre
yenileme bağlantısı gönderildi. Gelen kutunuzu ve istenmeyen e-posta klasörünü kontrol edin.", "Giriş ekranına dön".
Hesabın var olup olmadığı söylenmez.

Simgeler: e-posta mail_outline_rounded, şifre lock_outline_rounded; göster/gizle visibility_outlined / visibility_off_outlined.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/auth/login_screen.dart
- LoginScreen()
- Widget homeForUser(AppUser user) → Rolün açılış ekranı.
- PasswordResetSheet({String initialEmail = ''}) → "Şifremi unuttum": e-posta adresine şifre yenileme bağlantısı
  gönderir.
```

### P-6.7 – Vatandaş kaydı

```text
lib/screens/auth/citizen_registration_screen.dart – CitizenRegistrationScreen. En çok 480 genişlik, dolgu 24,4,24,28.

"Hesap oluşturun" (headlineMedium, w800), "Vatandaş hesabınızla bildirimlerinizi oluşturabilir ve süreçlerini takip
edebilirsiniz.", ardından 14 aralıkla alanlar:
| alan | kural | açıklama |
| Ad ve soyad | en az iki sözcük | "Adınızı ve soyadınızı girin." / "Adınızı ve soyadınızı birlikte girin." |
| E-posta adresi (ipucu ornek@eposta.com) | ^[^@\s]+@[^@\s]+\.[A-Za-z]{2,}$ | "E-posta adresinizi girin." / "Geçerli bir e-posta adresi girin." |
| Telefon numarası (ipucu 0 5XX XXX XX XX) | ^05\d{9}$ | "Telefon numaranızı girin." / "0 5XX XXX XX XX biçiminde bir cep telefonu girin." |
| Şifre (yardım: "En az 8 karakter, harf ve rakam içermeli.") | ≥ 8, harf ve rakam | "Şifreniz en az 8 karakter olmalı." / "Şifreniz en az bir harf ve bir rakam içermeli." |
| Şifre (tekrar) | aynı | "Şifreler birbiriyle aynı değil." |
Onay kutusu: "KVKK Aydınlatma Metni’ni ve Kullanım Koşulları’nı okudum, onaylıyorum."; iki ad altı çizili bağlantıdır
ve metni açar. Onaysız gönderimde "Devam etmek için KVKK Aydınlatma Metni ve Kullanım Koşullarını onaylayın."
"Hesap oluştur" düğmesi; altında "Zaten hesabınız var mı?" + "Giriş yapın".
Başarıda ana sayfa açılır (geri dönülmez) ve "Hesabınız oluşturuldu, hoş geldiniz!" yazılır.

lib/widgets/turkish_phone_formatter.dart – TurkishPhoneFormatter: en çok 11 rakam, 1-3-3-2-2 gruplama
("0 532 123 45 67"). isTurkishMobile(value): rakamları ^05\d{9}$ ile eşleşir.

lib/widgets/legal_text_sheet.dart – showLegalTextSheet(context, LegalText.kvkk | LegalText.terms): kaydırılabilir alt
pencere (.62, en çok .92), başlık, paragraflar, "Anladım" düğmesi. Metinler:
kvkk – "KVKK Aydınlatma Metni"
  • Bu metin, 6698 sayılı Kişisel Verilerin Korunması Kanunu kapsamında, ŞehirCep uygulamasını kullanan vatandaşların kişisel verilerinin işlenmesine ilişkin bilgilendirme amacıyla hazırlanmıştır.
  • İşlenen veriler: ad soyad, e-posta adresi, telefon numarası, bildirim sırasında paylaştığınız fotoğraf ve konum bilgileri, eklerseniz yalnızca sizin gördüğünüz profil fotoğrafınız.
  • İşleme amacı: başvurularınızın ilgili belediye birimine iletilmesi, sürecin takibi ve size bilgilendirme yapılmasıdır. Verileriniz bu amaçlar dışında kullanılmaz ve üçüncü kişilerle paylaşılmaz.
  • Kanun’un 11. maddesi kapsamındaki haklarınızı kullanmak için belediyenin iletişim kanallarından başvurabilirsiniz.
terms – "Kullanım Koşulları"
  • ŞehirCep, belediye hizmetlerine ilişkin bildirim ve taleplerin iletilmesi için sunulan bir uygulamadır.
  • Bildirimlerde gerçeğe aykırı, yanıltıcı veya başkalarının haklarını ihlal eden içerik paylaşılmamalıdır. Bu tür bildirimler kapatılabilir ve hesap askıya alınabilir.
  • Bildirimlere eklediğiniz fotoğraflarda kişilerin yüzleri ve araç plakaları gibi kişisel bilgilerin görünmemesine özen gösterin.
  • Acil durumlarda uygulama yerine 112 Acil Çağrı Merkezi’ni arayın.
LegalText bir enum'dur: kvkk ve terms; alanları String title ve List<String> paragraphs. Metinler bu promptta verilir.

Simgeler: ad person_outline_rounded, e-posta mail_outline_rounded, telefon phone_outlined, şifre lock_outline_rounded, göster/gizle
visibility_outlined / visibility_off_outlined.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/auth/citizen_registration_screen.dart
- CitizenRegistrationScreen()
lib/widgets/legal_text_sheet.dart
- void showLegalTextSheet(BuildContext context, LegalText text) → Yasal metni alttan açılan, kaydırılabilir bir
  pencerede gösterir.
lib/widgets/turkish_phone_formatter.dart
- TurkishPhoneFormatter() · TextInputFormatter → Yazılırken numarayı "0 5XX XXX XX XX" biçimine getirir; yalnızca
  rakam alır.
        TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)
- bool isTurkishMobile(String value) → Biçimlendirilmiş ya da düz yazılmış numaranın "05XXXXXXXXX" cep telefonu olup
  olmadığını denetler.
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

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [layouts/06-authentication.md](layouts/06-authentication.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-6.1** Yanlış şifreyle girilemez ve nedeni yazılır; doğru şifre rolün ekranını açar.
- **AC-6.2** Kayıt hesap ve kullanıcı belgesi açar; belge yazılamazsa hesap silinir.
- **AC-6.3** Kayıt alanları doğrulanır, telefon biçimlenir, KVKK onayı olmadan kayıt tamamlanmaz.
- **AC-6.4** Şifre yenileme bağlantısı gönderilir.
- **AC-6.5** Önceki oturum açılışta hatırlanır; bağlantı hatası tekrar denenir.
- **AC-6.6** Misafir herkese açık bilgileri görür, kişisel işlemde giriş penceresiyle karşılaşır.
- **AC-6.7** Pasif hesap giremez; birimler okunamazsa oturum açılmaz.
- **AC-6.8** Görünürlük ve işlem yetkisi role ve birime göre denetlenir.
- **AC-6.9** Rolden kaldırılan yetki anında uygulanır; Sistem Yöneticisinin yetkileri kilitlidir.
- **AC-6.10** Yetkisi kapatılan vatandaş form açamaz, destek veremez; nedeni açıklanır.
- **AC-6.11** Çıkışta oturum, canlı izlemeler ve kişisel veriler kapanır.

## Kapsam Dışı

Sosyal medya hesabıyla giriş, SMS doğrulama ve iki aşamalı giriş.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-6.1 | `lib/services/auth_service.dart` |
| P-6.2 | `lib/repositories/user_repository.dart` |
| P-6.3 | `lib/repositories/organization_repository.dart`, `lib/providers/organization_store.dart`, `lib/providers/access_control.dart`, `lib/core/access/access_rules.dart` |
| P-6.4 | `lib/providers/session_store.dart`, `lib/core/navigation.dart` |
| P-6.5 | `lib/screens/auth/startup_screen.dart` |
| P-6.6 | `lib/screens/auth/login_screen.dart` |
| P-6.7 | `lib/screens/auth/citizen_registration_screen.dart`, `lib/widgets/legal_text_sheet.dart`, `lib/widgets/turkish_phone_formatter.dart` |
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

`test/auth_flow_test.dart`

- AC-6.1 Yanlış şifreyle giriş yapılamaz, hata mesajı görünür
- AC-6.1 Doğru şifreyle giriş rolün paneline açılır
- AC-6.2 Kayıt hesap ve kullanıcı belgesi açar, yeni şifreyle girilir
- AC-6.2 Kayıtlı e-postayla ikinci hesap açılamaz
- AC-6.2 Profil belgesi yazılamazsa yarım hesap silinir
- AC-6.4 Şifremi unuttum yenileme bağlantısı gönderir
- AC-6.5 Önceki oturum açılışta hatırlanır
- AC-6.5 Açılışta bağlantı hatası tekrar denenebilir

`test/closed_permissions_test.dart`

- AC-6.10 Bildirim yapma kapalıyken: $name arıza formunu açmaz
- AC-6.10 Bildirim yapma kapalıyken: vefat bildirimi formu açılmaz
- AC-6.10 Bildirim yapma kapalıyken: kendi bildirimi iptal edilmez, duyurusu değişmez
- AC-6.10 Bildirim yapma kapalıyken: destekleme açık kalır
- AC-6.10 Destekleme kapalıyken: bildirim desteklenmez, sayı değişmez
- AC-6.10 Destekleme kapalıyken: benzer bildirim uyarısı desteklemeyi önermez

`test/guest_mode_test.dart`

- AC-6.6 Misafir giriş yapmadan ana sayfaya girer
- AC-6.6 Misafir arıza bildirimi yapamaz, giriş penceresi açılır
- AC-6.6 Misafir İşlemlerim yerine giriş ekranına yönlendirilebilir
- AC-6.6 Giriş penceresinden kayıt ekranı açılır
- AC-6.6 Misafir herkese açık ulaşım bilgilerini görür, kartını göremez
- AC-6.6 Giriş yapan vatandaş korunan işlemleri doğrudan açar
- AC-6.11 Çıkış yapınca oturum kapanır

`test/organization_test.dart`

- AC-6.7 Oturum açılırken Firestore verisi: birimler okunamazsa oturum açılmaz
- AC-6.9 Oturum açılırken Firestore verisi: rol yetkileri ve birimler Firestore'dan okunur
- AC-6.9 Oturum açılırken Firestore verisi: Sistem Yöneticisi rolü Firestore'da kısılsa da tam yetkilidir
- AC-6.11 Oturum açılırken Firestore verisi: kullanıcı listesini yalnızca yönetici yükler, çıkışta silinir

`test/role_entry_test.dart`

- AC-6.1 Sistem Yöneticisi kendi panelini açar, yönetime girer ve çıkar
- AC-6.1 Birim Yöneticisi yalnızca kendi birimini görür, yönetime giremez
- AC-6.1 Saha Ekibi kendi panelini açar ve adıyla selamlanır
- AC-6.1 Gözlemci kendi salt okunur paneline girer
- AC-6.7 Pasif hesap e-postayla giriş yapamaz

`test/sign_out_test.dart`

- AC-6.11 Vatandaş çıkış yapınca talepleri personel tarafında kalır

`test/startup_screen_test.dart`

- AC-6.5 Küçük ekranda ve büyük yazıda hata bilgisi taşmaz

`test/widget_test.dart`

- AC-6.3 Vatandaş kaydı şifre görünürlüğünü ve onayı yönetir
- AC-6.3 Vatandaş kaydı alanları doğrular ve telefonu biçimlendirir
- AC-6.3 Vatandaş kaydı KVKK onayı olmadan tamamlanmaz
