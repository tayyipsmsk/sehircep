# 06 – Kimlik Doğrulama

**Amaç:** Kayıt, giriş, oturumun geri yüklenmesi, şifre yenileme ve misafir kullanımını kurmak.

**Bağlam:** P-3.1 modelleri, P-4.3 kuralları ve [06 – Kimlik ve Yetki](../../06-authentication-authorization.md). Gereksinimler: FR-1.1 – FR-1.7. Bu küme iki dosyadır; P-6.3 ve P-6.8 [Yetkilendirme](06-authorization.md) dosyasındadır ve promptlar numara sırasıyla çalıştırılır.

## Promptlar

### P-6.1 – Kimlik doğrulama servisi

```text
lib/services/auth_service.dart içinde soyut AuthService sınıfını ve Firebase Authentication ile çalışan FirebaseAuthService'i yaz.
Örneğine instance alanıyla ulaşılır (P-1.2); testler internete bağlanmayan sahte bir servis koyar. Dosya core/app_failure.dart'ı
da dışa aktarsın.
- currentUserId getter'ı (String?): oturumu açık kullanıcının kimliği, oturum yoksa null.
- restoreSession() → Future<String?>: uygulama açılırken önceki oturumun geri yüklenmesini bekler ve kullanıcının kimliğini
  döner.
- signIn({email, password}) → Future<String>: giriş yapar, kullanıcı kimliğini döner.
- register({email, password}) → Future<String>: yeni hesap ve oturum açar, kimliğini döner.
- sendPasswordReset(email) → Future.
- changePassword({currentPassword, newPassword}) → Future: mevcut şifre doğrulandıktan sonra şifreyi değiştirir.
- createStaffAccount({email, onCreated}) → Future<String>: Sistem Yöneticisinin eklediği personele hesap açar, şifresini
  belirlemesi için e-posta gönderir; yöneticinin oturumu açık kalır. onCreated(uid), kullanıcı belgesini yazan ve Future
  döndüren işlevdir; yazılamazsa açılan hesap geri silinir ve hata fırlatılır. Yeni hesabın kimliğini döner.
- deleteCurrentAccount() → Future: kayıt yarıda kalırsa (profil belgesi yazılamazsa) açılan hesabı siler.
- signOut() → Future.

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
lib/repositories/user_repository.dart içinde soyut UserRepository sınıfını ve Firestore ile çalışan FirestoreUserRepository'yi yaz
(instance alanı, P-1.2). users koleksiyonunda belge kimliği, Authentication'daki kullanıcı kimliğiyle (uid) aynıdır.
- UserProfile: aynı users belgesinden okunan üç bilgi; adlı alanlı kayıttır (record): user (AppUser), details (ProfileDetails),
  seenStories (Map<String, DateTime>: durum kimliği ve görülen içeriğin yayım zamanı).
- fetch(uid, {Map<String, String> departmentNames}) → Future<UserProfile?>: kullanıcı belgesi yoksa null. departmentNames
  (varsayılan boş) belgedeki birim kimliğini görünen ada çevirir.
- createCitizen({uid, name, email, phone}) → Future: kayıt ekranından açılan hesabın belgesi; phone varsayılan boş. Rol her
  zaman Vatandaş'tır, güvenlik kuralları da başka rolü kabul etmez.
- saveProfile(uid, {name, ProfileDetails details}) → Future: kullanıcının kendi değiştirebildiği alanlar.
- saveNotificationPrefs(uid, Map<NotificationTopic, bool> prefs) → Future.
- saveSeenStories(uid, Map<String, DateTime> seen) → Future: görülen durumlar başka telefonda da görülmüş sayılır.
Belge ayrıntıları:
- createCitizen: name, email, role 'citizen', departmentId null, active true, phone, district '',
  notificationPrefs (varsayılanlar), createdAt, updatedAt.
- saveProfile yalnızca name, phone, district, notificationPrefs, updatedAt alanlarını günceller.
- Bilinmeyen rol 'citizen' sayılır; eksik tercih varsayılan değerini, eksik active true değerini alır.
- Hata açıklamaları: yetki yok → "Bu işlem için yetkiniz yok."; bağlantı yok → "Sunucuya ulaşılamadı. İnternet
  bağlantınızı kontrol edip tekrar deneyin."; diğer → "Bilgiler kaydedilemedi. Lütfen tekrar deneyin."
```

### P-6.4 – Oturum

```text
lib/providers/session_store.dart içinde ChangeNotifier'dan türeyen, tek örnekli SessionStore sınıfını yaz. Oturumu tutar: giriş
yapmış kullanıcı ya da misafir. Misafir duyuru, ulaşım ve harita gibi herkese açık bilgileri görür; bildirim, talep, destek ve
kişisel ekranlar için giriş gerekir.
- user getter'ı (AppUser?) ve isGuest (bool: user yoksa doğru).
- signInWithEmail({email, password}) → Future<AppUser>: hata olursa AppFailure fırlatılır ve oturum açık kalmaz.
- registerCitizen({name, email, phone, password}) → Future<AppUser>: hesap açılır, users belgesi yazılır, oturum açılır.
- restoreSession() → Future<AppUser?>: uygulama açılırken önceki oturumu geri yükler; oturum yoksa null.
- saveProfile({name, ProfileDetails details}) → Future: Kişisel Bilgiler ekranında değişenleri kaydeder; başarısızsa AppFailure
  fırlatılır ve bilgiler değişmez.
- signIn(AppUser user), signOut(), continueAsGuest() (signOut ile aynı işi yapar).
- initialsOf(name) → String, sınıfın dışındadır: avatarda ve menü başlığında kullanılan baş harf.

Oturum açma sırası (giriş, kayıt ve geri yükleme için ortak):
1. OrganizationStore.load() → birimler ve rol yetkileri
2. UserRepository.fetch(uid). Belge yoksa çıkış yap ve "Hesap bilgileriniz bulunamadı. Sistem yöneticinizle
   görüşün."; hesap pasifse çıkış yap ve "Bu hesap pasif durumda. Sistem yöneticinizle görüşün."
3. manageUsers yetkisi varsa kullanıcı listesini yükle
4. Profil bilgilerini, görülen durumları ve (beklemeden) profil fotoğrafını yükle
5. user'ı ayarla; OperationsStore ve CitizenFeedStore'u bu kullanıcıya bağla
Sıra, gizli bir openSession(uid) metodunda tek yerdedir. 1–3. adımlarda AppFailure gelirse (bağlantı hatası dahil) Authentication
oturumu da kapatılır ve hata çağırana iletilir. signIn(user) yalnızca bellekteki kullanıcıyı ayarlar ve dinleyenlere haber
verir; mağazaları openSession bağlar.

- E-posta kırpılıp küçük harfe çevrilir. Kayıtta kullanıcı belgesi yazılamazsa açılan hesap silinir.
- signOut: kullanıcıyı, görülen durumları, fotoğrafı ve kullanıcı listesini bellekten siler, canlı izlemeleri
  kapatır, Authentication oturumunu kapatır.
- initialsOf: adın ilk harfi, Türkçe büyük harfle (i → İ); ad boşsa "?".

ProfileStore (P-17.1), CityStoryStore (P-7.2), CitizenFeedStore (P-10.1) ve OperationsStore (P-11.1) kendi kümelerinde
yazılır; metot adları o promptlardadır.

lib/core/navigation.dart içinde returnToLogin(context) işlevini yaz: oturumu kapatır, bütün ekran yığınını temizleyip
giriş ekranını
açar.
SessionStore.signInCitizen({email, String? name}): yalnızca testler içindir (@visibleForTesting). Firebase'e gitmeden vatandaş
rolünde (kimliği 'citizen-{email}') oturum açar ve CitizenFeedStore'u bağlar.
```

### P-6.5 – Açılış ekranı

```text
lib/screens/auth/startup_screen.dart – StartupScreen. Uygulama açılırken oturumu geri yükler ve markayı tanıtır.

- 1600 ms'lik animasyon: SmartCityLogo (144) ortada başlar; adı ve sloganı sağında açılır. Açılma .10–.45
  (easeInOutCubic, SizeTransition yatay), belirme .25–.55 (easeOut). Uygulama adı 36/w800 SmartCityLogo.ink, harf
  aralığı −.4; slogan 14, 0xFF51647A; logodan 22 uzakta. Yazı ölçeğinden etkilenmez; sığmazsa küçülür (FittedBox).
- Column: Spacer, marka, Expanded(durum alanı). Logo böylece tam ortada kalır, durum alanı altındadır. Animasyon
  bittiğinde oturum hâlâ açılıyorsa 28'lik gösterge ve
  "Oturumunuz açılıyor…".
- Oturum varsa homeForUser(user), yoksa LoginScreen; animasyon bitmeden geçilmez.
- Hata: cloud_off_rounded 36, açıklama, "Tekrar dene" (FilledButton, 50 yükseklik) ve "Giriş ekranına git"
  (yalnızca LoginScreen'i gösterir).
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

Bileşenlerin ve işlevlerin parametreleri:
login_screen.dart:
- PasswordResetSheet({initialEmail}): initialEmail (varsayılan boş).
```

### P-6.7 – Vatandaş kaydı

```text
lib/screens/auth/citizen_registration_screen.dart – CitizenRegistrationScreen. En çok 480 genişlik, dolgu 24,4,24,28.

"Hesap oluşturun" (headlineMedium, w800), "Vatandaş hesabınızla bildirimlerinizi oluşturabilir ve süreçlerini takip
edebilirsiniz.", ardından 14 aralıkla alanlar:
| alan | kural | açıklama |
| Ad ve soyad | en az iki sözcük | "Adınızı ve soyadınızı girin." / "Adınızı ve soyadınızı birlikte girin." |
| E-posta adresi (ipucu ornek@eposta.com) | boşluksuz ad@alan.uzantı; uzantı en az iki harf | "E-posta adresinizi girin." / "Geçerli bir e-posta adresi girin." |
| Telefon numarası (ipucu 0 5XX XXX XX XX) | 05 ile başlayan 11 rakam | "Telefon numaranızı girin." / "0 5XX XXX XX XX biçiminde bir cep telefonu girin." |
| Şifre (yardım: "En az 8 karakter, harf ve rakam içermeli.") | en az 8 karakter, harf ve rakam | "Şifreniz en az 8 karakter olmalı." / "Şifreniz en az bir harf ve bir rakam içermeli." |
| Şifre (tekrar) | aynı | "Şifreler birbiriyle aynı değil." |
Onay kutusu: "KVKK Aydınlatma Metni’ni ve Kullanım Koşulları’nı okudum, onaylıyorum."; iki ad altı çizili bağlantıdır
ve metni açar. Onaysız gönderimde "Devam etmek için KVKK Aydınlatma Metni ve Kullanım Koşullarını onaylayın."
"Hesap oluştur" düğmesi; altında "Zaten hesabınız var mı?" + "Giriş yapın".
Başarıda ana sayfa açılır (geri dönülmez) ve "Hesabınız oluşturuldu, hoş geldiniz!" yazılır.

lib/widgets/turkish_phone_formatter.dart – TurkishPhoneFormatter: en çok 11 rakam, 1-3-3-2-2 gruplama
("0 532 123 45 67"). isTurkishMobile(value) → bool: rakamları 05 ile başlar ve 11 tanedir.

lib/widgets/legal_text_sheet.dart – showLegalTextSheet(context, LegalText text): kaydırılabilir alt
pencere (.62, en çok .92), başlık, paragraflar, "Anladım" düğmesi. Metinler:
kvkk – "KVKK Aydınlatma Metni"
  • Bu metin, 6698 sayılı Kişisel Verilerin Korunması Kanunu kapsamında, ŞehirCep uygulamasını kullanan vatandaşların
  kişisel verilerinin işlenmesine ilişkin bilgilendirme amacıyla hazırlanmıştır.
  • İşlenen veriler: ad soyad, e-posta adresi, telefon numarası, bildirim sırasında paylaştığınız fotoğraf ve konum
  bilgileri, eklerseniz yalnızca sizin gördüğünüz profil fotoğrafınız.
  • İşleme amacı: başvurularınızın ilgili belediye birimine iletilmesi, sürecin takibi ve size bilgilendirme
  yapılmasıdır. Verileriniz bu amaçlar dışında kullanılmaz ve üçüncü kişilerle paylaşılmaz.
  • Kanun’un 11. maddesi kapsamındaki haklarınızı kullanmak için belediyenin iletişim kanallarından başvurabilirsiniz.
terms – "Kullanım Koşulları"
  • ŞehirCep, belediye hizmetlerine ilişkin bildirim ve taleplerin iletilmesi için sunulan bir uygulamadır.
  • Bildirimlerde gerçeğe aykırı, yanıltıcı veya başkalarının haklarını ihlal eden içerik paylaşılmamalıdır. Bu tür
  bildirimler kapatılabilir ve hesap askıya alınabilir.
  • Bildirimlere eklediğiniz fotoğraflarda kişilerin yüzleri ve araç plakaları gibi kişisel bilgilerin görünmemesine özen
  gösterin.
  • Acil durumlarda uygulama yerine 112 Acil Çağrı Merkezi’ni arayın.
LegalText bir enum'dur: kvkk ve terms; alanları title ve paragraphs (List<String>). Metinler bu promptta verilir.

Simgeler: ad person_outline_rounded, e-posta mail_outline_rounded, telefon phone_outlined, şifre lock_outline_rounded,
göster/gizle
visibility_outlined / visibility_off_outlined.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/06-authentication.md](../screens/06-authentication.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-6.1** Yanlış şifreyle girilemez ve nedeni yazılır; doğru şifre rolün ekranını açar.
- **AC-6.2** Kayıt hesap ve kullanıcı belgesi açar; belge yazılamazsa hesap silinir.
- **AC-6.3** Kayıt alanları doğrulanır, telefon biçimlenir, KVKK onayı olmadan kayıt tamamlanmaz.
- **AC-6.4** Şifre yenileme bağlantısı gönderilir.
- **AC-6.5** Önceki oturum açılışta hatırlanır; bağlantı hatası tekrar denenir.
- **AC-6.6** Misafir herkese açık bilgileri görür, kişisel işlemde giriş penceresiyle karşılaşır.
- **AC-6.7** Pasif hesap giremez; birimler okunamazsa oturum açılmaz.
- **AC-6.11** Çıkışta oturum, canlı izlemeler ve kişisel veriler kapanır.

## Kapsam Dışı

Sosyal medya hesabıyla giriş, SMS doğrulama ve iki aşamalı giriş.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-6.1 | `lib/services/auth_service.dart` |
| P-6.2 | `lib/repositories/user_repository.dart` |
| P-6.4 | `lib/providers/session_store.dart`, `lib/core/navigation.dart` |
| P-6.5 | `lib/screens/auth/startup_screen.dart` |
| P-6.6 | `lib/screens/auth/login_screen.dart` |
| P-6.7 | `lib/screens/auth/citizen_registration_screen.dart`, `lib/widgets/legal_text_sheet.dart`, `lib/widgets/turkish_phone_formatter.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/auth_flow_test.dart`

- AC-6.1 Yanlış şifreyle giriş yapılamaz, hata mesajı görünür
- AC-6.1 Doğru şifreyle giriş rolün paneline açılır
- AC-6.2 Kayıt hesap ve kullanıcı belgesi açar, yeni şifreyle girilir
- AC-6.2 Kayıtlı e-postayla ikinci hesap açılamaz
- AC-6.2 Profil belgesi yazılamazsa yarım hesap silinir
- AC-6.4 Şifremi unuttum yenileme bağlantısı gönderir
- AC-6.5 Önceki oturum açılışta hatırlanır
- AC-6.5 Açılışta bağlantı hatası tekrar denenebilir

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
