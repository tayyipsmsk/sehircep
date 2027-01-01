# 06 – Yetkilendirme

**Amaç:** Rol, birim ve yetki tablosunu kurmak; her ekranı ve işlemi yetkiye göre açmak.

**Bağlam:** P-3.1 modelleri, P-4.3 kuralları ve [06 – Kimlik ve Yetki](../../06-authentication-authorization.md) (yetki matrisi). Gereksinimler: FR-1.6, FR-10.3. Bu küme iki dosyadır; diğer P-6.x promptları ve misafir kullanımının kriteri (AC-6.6) [Kimlik Doğrulama](06-authentication.md) dosyasındadır, promptlar numara sırasıyla çalıştırılır.

## Promptlar

### P-6.3 – Yetki tablosu, birimler ve roller

```text
lib/providers/access_control.dart içinde ChangeNotifier'dan türeyen, tek örnekli AccessControl sınıfını yaz. Merkezi rol–yetki
tablosunu bellekte tutar: oturum açılırken Firestore'daki roles koleksiyonundan yüklenir, Sistem Yöneticisi rol ekranından
değiştirir, tüm ekranlar değişikliği anında görür. Kaydetme işini OrganizationStore yapar.
- isLocked(UserRole role), static → bool: yalnızca systemAdmin için doğru; kimse yönetim erişimini kaybedip sistemi
  kilitleyemez.
- permissionsOf(UserRole role) → Set<Permission>: rolün şu anki yetkileri (değiştirilemez küme).
- defaultsOf(UserRole role), static → Set<Permission>: başlangıç verisindeki varsayılanlar (tool/firebase ile aynı).
- can(UserRole role, Permission permission) → bool.
- setPermission(UserRole role, Permission permission, bool enabled) → bool: kilitli rolde değişmez; bir şey değiştiyse true.
- load(Map<UserRole, Set<Permission>> table): Firestore'dan okunan tabloyu uygular. Tabloda olmayan rol varsayılan
  yetkileriyle kalır; Sistem Yöneticisi her zaman tam yetkilidir.
- reset(): varsayılanlara döner.
Varsayılan yetkiler (roles belgesi yoksa kullanılır):
- systemAdmin: viewAllTickets, assignTickets, reviewTickets, viewStatistics, manageUsers, manageRoles,
  manageDepartments, manageNotices (kilitli; Firestore'da kısılsa da tam yetkili)
- unitManager: viewDepartmentTickets, assignTickets, reviewTickets, viewStatistics
- fieldTeam: viewTeamTasks, workOnTasks
- citizen: createRequests, supportReports
- observer: viewAllTickets, viewStatistics

lib/core/access/access_rules.dart içinde yetki denetimini AccessControl tablosu üzerinden yapan işlevleri yaz; dosya
app_user.dart ve
access_control.dart'ı da dışa aktarsın.
- AppUser'a eklenen (UserPermissions adlı extension) can(Permission permission) → bool: kullanıcı aktifse ve rolünün
  yetkisi varsa.
- responsibleDepartment(OperationTicket ticket) → String: talebin sorumlu birimi.
- suggestedDepartment(OperationTicket ticket) → String: atama ekranında önerilen birim, kategorinin bağlı olduğu birimdir
  (ticket.department).
- canViewTicket(AppUser user, OperationTicket ticket) → bool: rol adına göre değil, görüntüleme yetkisine göre karar verir.
- canActOnTicket(AppUser user, OperationTicket ticket, Permission action) → bool: hem yetki hem talebi görme hakkı gerekir;
  böylece bir birim yöneticisi başka birimin talebinde işlem yapamaz.
Kurallar:
canViewTicket: pasif kullanıcı göremez; viewAllTickets hepsini; viewDepartmentTickets sorumlu birimi kendi birimi
olanı; viewTeamTasks yalnızca bir ekibe atanmış talepleri ve bunlardan kendi ekibininkini görür (department null ise bütün
ekiplerinkini). assignedTeam boş metinse talep atanmamıştır. responsibleDepartment: atanmış ekip varsa o, yoksa
kategorinin birimi.

lib/repositories/organization_repository.dart içinde soyut OrganizationRepository'yi ve FirestoreOrganizationRepository'yi yaz
(instance alanı, P-1.2). departments, roles ve yönetilen users belgelerini okur, yazar; yazmaya yalnızca aktif Sistem Yöneticisi
yetkilidir. Dosya department.dart'ı da dışa aktarsın.
- fetchDepartments() → Future<List<Department>>: order sırasıyla.
- addDepartment(Department department), removeDepartment(id) → Future.
- fetchRolePermissions() → Future<Map<UserRole, Set<Permission>>>: belgesi olmayan rol tabloda yer almaz.
- saveRolePermissions(UserRole role, Set<Permission> permissions) → Future.
- fetchUsers({Map<String, String> departmentNames}) → Future<List<AppUser>>: tüm kullanıcılar; departmentNames birim kimliğini
  görünen ada çevirir.
- createUser(AppUser user, {String? departmentId}) → Future: yeni personelin belgesi; hesap Authentication'da açılmıştır.
- updateUser(AppUser user, {String? departmentId}) → Future: ad, rol, birim ve aktiflik değişiklikleri.

lib/providers/organization_store.dart içinde ChangeNotifier'dan türeyen, tek örnekli OrganizationStore sınıfını yaz.
Birimleri, rol
yetkilerini ve (Sistem Yöneticisi için) kullanıcıları tutar. Değişiklik önce Firestore'a yazılır, başarılı olursa ekranlara
yansır. Kaydeden metotlar Future<String?> döner: başarılıysa null, değilse ekranda gösterilecek Türkçe açıklama; hata olursa
hiçbir şey değişmez.
- users (List<AppUser>, değiştirilemez), departments (List<String>: birim adları, listelenme sırasıyla), departmentNames
  (Map<String, String>: birim kimliği → görünen ad) getter'ları.
- departmentIdOf(String? name) → String?, userById(id) → AppUser?, userByEmail(email) → AppUser?.
- load() → Future: oturum açılırken birimleri ve rol yetkilerini okur; hata olursa AppFailure fırlatır.
- loadUsers() → Future: yönetim ekranları için tüm kullanıcıları okur. clearUsers(): oturum kapanınca listeyi bellekten siler.
- validateUser(AppUser user, {String? excludingId}) → String?: doğrulama hatasının açıklaması, hata yoksa null.
- addUser(AppUser draft): hesap açılır (createStaffAccount), users belgesi yazılır, kişiye şifre e-postası gider.
- updateUser(AppUser updated): ad, rol, birim ve aktiflik. E-posta giriş adresi olduğundan burada değişmez.
- addDepartment(name) ve removeDepartment(name, {bool hasTickets}): bağlı kullanıcısı, talebi ya da bildirim kategorisi olan
  birim silinemez.
- setPermission(UserRole role, Permission permission, bool enabled): değişiklik ekranlara hemen yansır.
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
lib/core/auth_gate.dart içinde giriş ya da yetki gerektiren işlemleri koruyan işlevi ve gerekçe metinlerini yaz.
- requireSignIn(context, {reason, action, Permission? permission}): misafire neden giriş istendiğini (reason) anlatır. permission
  verilmişse ve kişinin rolünde kapalıysa işlemin kapalı olduğunu söyler; böylece doldurduğu form en sonda reddedilmez. Diğer
  durumlarda parametresiz action işlevini çalıştırır.
- SignInReason: yalnızca static metin sabitlerinden oluşur.
  | ad | metin |
  | report | Arıza bildirimi oluşturmak ve sürecini takip etmek için hesabınızla giriş yapmanız gerekir. |
  | requests | Bildirim ve taleplerinizi görmek için hesabınızla giriş yapın. |
  | profile | Profil ve hesap ayarlarınız için giriş yapmanız gerekir. |
  | notifications | Size özel bildirimleri görmek için hesabınızla giriş yapın. |
  | support | Bir bildirime destek vermek için hesabınızla giriş yapın. Böylece her kişi yalnızca bir kez destek verebilir. |
  | funeral | Vefat bildirimi yapmak için hesabınızla giriş yapmanız gerekir. Cenaze duyurularını ve mezar yeri aramasını giriş yapmadan kullanabilirsiniz. |
  | transitCard | Ulaşım kartınızı ve bakiyenizi görmek için hesabınızla giriş yapın. Hatları ve durakları giriş yapmadan kullanabilirsiniz. |

- Misafire alt pencere (showModalBottomSheet; ölçüler yerleşim dosyasında): lock_person_outlined 40, "Bu işlem için giriş
  yapın", gerekçe; "Giriş yap" (returnToLogin),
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
