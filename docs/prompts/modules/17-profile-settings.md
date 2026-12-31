# 17 – Profil ve Ayarlar

**Amaç:** Kullanıcının bilgilerini, bildirim tercihlerini, şifresini ve profil fotoğrafını yönetmesini; yardım ve yasal metinlere ulaşmasını sağlamak.

**Bağlam:** P-3.1 ProfileDetails, P-6.4 SessionStore, P-9.1 fotoğraf servisi. Gereksinimler: FR-9.3 – FR-9.6. Profil bileşenlerini personel "Hesabım" sekmesi de kullanır (P-11.2).

## Promptlar

### P-17.1 – Profil deposu

```text
// lib/providers/profile_store.dart
// dışa aktarır (export): models/profile_details.dart
// Kullanıcı başına profil bilgileri. Girişte Firestore'daki `users` belgesinden yüklenir; değişiklikler aynı
// belgeye yazılır.
class ProfileStore extends ChangeNotifier {
  static final instance = ProfileStore._();
  ProfileDetails detailsOf(String userId) => _details[userId] ?? const ProfileDetails();
  // Firestore'dan okunan ya da kaydedilmiş bilgileri ekrana yansıtır.
  void load(String userId, ProfileDetails details);
  // Bildirim tercihini hemen gösterir ve Firestore'a yazar. Yazılamazsa eski değere döner ve [AppFailure]
  // fırlatır.
  Future<void> setNotification(String userId, NotificationTopic topic, bool enabled);
  Uint8List? photoOf(String userId) => userId == _photoOwner ? _photo : null;
  // Girişten sonra fotoğrafı okur. Okunamazsa baş harf görünmeye devam eder.
  Future<void> loadPhoto(String userId);
  // Fotoğrafı kaydeder; kaydedilemezse eskisi kalır ve [AppFailure] fırlatır.
  Future<void> savePhoto(String userId, Uint8List bytes);
  Future<void> removePhoto(String userId);
  // Çıkışta fotoğrafı bellekten siler.
  void forgetPhoto();
  void clear();
}

// lib/repositories/profile_photo_repository.dart
// Profil fotoğrafları. `users` belgesinden ayrı, `profile_photos` koleksiyonunda durur; böylece Sistem
// Yöneticisinin kullanıcı listesi fotoğrafları indirmez. Belge kimliği kullanıcınınkiyle (uid) aynıdır ve
// fotoğrafı yalnızca sahibi görür.
abstract class ProfilePhotoRepository {
  static ProfilePhotoRepository instance = FirestoreProfilePhotoRepository();
  // Fotoğrafın JPEG verisi; yoksa `null`.
  Future<Uint8List?> fetch(String userId);
  // Fotoğrafı ekler ya da var olanın yerine koyar.
  Future<void> save(String userId, Uint8List bytes);
  Future<void> remove(String userId);
}

- Fotoğraf profile_photos/{uid} belgesinde bytes olarak durur; yalnızca sahibi okur ve yazar.
- savePhoto ve removePhoto önce depoya yazar, başarılıysa ekrana yansıtır. loadPhoto hatayı yutar: baş harf görünmeye
  devam eder. Çıkıştan sonra gelen okuma sonucu gösterilmez ve bellekte tutulmaz.
setNotification seçimi hemen gösterir, kaydeder; AppFailure gelirse önceki tercihlere döner ve hatayı çağırana iletir. clear,
bilgileri ve fotoğrafı bellekten siler (kayıtlı belgeye dokunmaz).

Belge: contentType "image/jpeg", data (Blob), updatedAt. Okunamazsa "Fotoğraf yüklenemedi."
```

### P-17.2 – Profil ve Ayarlar ekranı

```text
lib/screens/profile/profile_widgets.dart
- SettingsGroupLabel: 13/w700 muted, harf aralığı .2, dolgu 4,14,4,8.
- SettingsGroup(children, dividerIndent 68): card, yarıçap 18, cardBorder; aralarında 1 px çizgi.
- SettingsTile: TintedIcon 40, başlık 15/w700, açıklama 12.5 muted, sağda chevron_right_rounded ya da verilen simge;
  dolgu 14,11,10,11.
- ProfileSubmitButton(label, busy): 54 yükseklik, yarıçap 22, 16/w700; meşgulken 22'lik gösterge.
- ProfileHeaderCard(userId, name, email, roleLabel, initials, role): AppPanel dolgu 14; solda ProfilePhotoButton, ad
  18/w800, e-posta 13 muted, rol etiketi (rol renginin %10'u zemin, simge 14, yazı 12/w700, yarıçap 99).
- LogoutButton: 52 yükseklik, yarıçap 18, yazı ve simge 0xFFB3261E, zemin card; "Çıkış Yap" (logout_rounded).
- showProfileInfo(context, message): önceki bildirimi kapatıp SnackBar gösterir.

lib/screens/profile/profile_screen.dart – ProfileScreen({name, roleLabel, initials}), başlık "Profil ve Ayarlar", en çok
600 genişlik, liste dolgusu 20,4,20,16. Ad ve bilgiler SessionStore ile ProfileStore'dan canlı okunur; kaydedilen ad ana
sayfaya ve menüye hemen yansır.
| grup | satır | açıklama | simge |
| Hesap | Kişisel Bilgiler | Ad, e-posta, telefon ve mahalle | person_outline_rounded |
| Hesap | Şifre Değiştir | Hesabınızın güvenliği için | lock_outline_rounded |
| Tercihler | Bildirim Tercihleri | "Tüm bildirimler açık" / "Tüm bildirimler kapalı" / "{n} bildirim türü açık" | notifications_none_rounded |
| Tercihler | Gizlilik ve İzinler | Uygulama izinleri ve yasal metinler | shield_outlined |
| Destek | Yardım ve Destek | Sık sorulan sorular ve iletişim | help_outline_rounded |
En altta LogoutButton (returnToLogin). roleLabel "Vatandaş hesabı" ise ana sayfadakiyle aynı alt çubuk, "Profil" seçili.

Kişisel Bilgiler: "Bilgilerinizin güncel olması, talepleriniz hakkında size doğru şekilde ulaşmamızı sağlar."
- "Ad ve soyad" (boşsa "Ad ve soyad girin."); "E-posta adresi" salt okunur, "Giriş için kullandığınız adres
  değiştirilemez."; "Telefon numarası" (TurkishPhoneFormatter, ipucu "0 5XX XXX XX XX", boş bırakılabilir, yanlışsa "0 5XX
  XXX XX XX biçiminde bir cep telefonu girin."); "Mahalle" (ipucu "Örn. Cumhuriyet Mahallesi").
- "Değişiklikleri Kaydet" → SessionStore.saveProfile; başarıda sayfa kapanır, "Bilgileriniz güncellendi."

Bildirim Tercihleri: "Hangi konularda bildirim almak istediğinizi seçin."; her NotificationTopic için anahtar (başlık ve
açıklama P-3.1; simgeler requestStatus assignment_turned_in_outlined, announcements campaign_outlined, events
event_outlined, nearby location_on_outlined). Değişiklik hemen kaydedilir. Not: "Kapattığınız konuların bildirimleri,
Bildirimler ekranında gösterilmez."
Alt çubuk: Harita ve İşlemlerim push ile, Arıza Bildir requireSignIn(SignInReason.report, createRequests) ile push edilir; seçili
"Profil" dokununca bir şey yapmaz. Çubuktaki "Arıza Bildir" düğmesinde yalnızca daire dokunulur.

Simgeler: telefon phone_outlined, mahalle home_work_outlined, e-posta mail_outline_rounded; alt çubuk home_outlined, map_outlined,
add_rounded, person_rounded.
Alt çubukta "İşlemlerim" simgesi format_list_bulleted_rounded.
Alt çubuk düğmesi 52x52, add_rounded 34.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/profile/profile_screen.dart
- ProfileScreen({required String name, required String roleLabel, required String initials})
lib/screens/profile/profile_widgets.dart
- SettingsGroupLabel(String title) → Profil ve ayar ekranlarında ortak kullanılan parçalar.
- SettingsGroup({required List<Widget> children, double dividerIndent = 68}) → Satırları ince çizgilerle ayrılmış tek
  bir beyaz kart.
        dividerIndent: Ayırıcı çizginin soldan boşluğu; ikonsuz satırlarda daha küçük verilir.
- SettingsTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap,
  Widget? trailing}) → İkon, başlık, kısa açıklama ve ok işaretinden oluşan ayar satırı.
        trailing: Verilmezse sağda ok işareti gösterilir.
- ProfileSubmitButton({required String label, required VoidCallback onPressed, bool busy = false}) → Kaydet / Güncelle
  gibi formların ana düğmesi.
        busy: Kayıt sürerken düğme kilitlenir ve yükleniyor göstergesi çıkar.
- void showProfileInfo(BuildContext context, String message) → Profil ekranlarında kısa bilgi ya da hata mesajı.
- ProfileHeaderCard({required String userId, required String name, required String email, required String roleLabel,
  required String initials, required UserRole role}) → Profil ve Hesabım ekranlarının üstündeki kişi kartı: profil
  fotoğrafı ya da baş harf, ad, e-posta ve rol etiketi.
        role: Baş harfin ve unvanın rengi bu türden gelir.
- LogoutButton({required VoidCallback onPressed}) → Diğer seçeneklerden ayrı duran kırmızı yazılı çıkış düğmesi.
```

### P-17.3 – Profil fotoğrafı

```text
lib/widgets/user_avatar.dart – UserAvatar({initials, role, userId, radius 18}): zemin rol renginin %10'u, baş harf rol
renginde; kişinin fotoğrafı yüklüyse fotoğraf. ProfileStore'u dinler.

lib/screens/profile/profile_photo.dart
- ProfilePhotoButton: 68'lik avatar, sağ altta 24'lük primaryDark kamera rozeti (photo_camera_rounded 12, card kenar 2).
  Erişilebilirlik adı "Profil fotoğrafı ekle" / "Profil fotoğrafını değiştir" / "Profil fotoğrafı kaydediliyor".
  Dokununca pickPhotoWithSheet (fotoğraf varsa kaldırma seçeneğiyle), sonra PhotoCropScreen, PhotoService.crop ve
  ProfileStore.savePhoto. Kaydederken üstü kararır ve gösterge döner. Sonuç "Profil fotoğrafınız güncellendi." /
  "Profil fotoğrafınız kaldırıldı."; hatada nedeni yazar, eski fotoğraf kalır.
- PhotoCropScreen(photo): siyah tam ekran, başlık "Fotoğrafı yerleştir", kapatma "Vazgeç". 320'lik kare çerçevede
  fotoğrafın kısa kenarı çerçeveye oturur ve ortadan başlar; InteractiveViewer 1–4 kat. Çemberin dışı 0xA6000000,
  çember çizgisi 2 beyaz. "Fotoğrafı sürükleyin, iki parmağınızla yakınlaştırın." ve "Profil fotoğrafınızı yalnızca siz
  görürsünüz."; "Kaydet" (54, yarıçap 22). Sonuç PhotoCrop: özgün fotoğrafın pikselleriyle sol, üst ve kenar uzunluğu.

Yerleştirme ekranının metni tek paragraftır, iki cümle satırla ayrılır. Kapatma close_rounded; fotoğrafın ekran okuyucu adı
"Seçtiğiniz fotoğraf".

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/profile/profile_photo.dart
- ProfilePhotoButton({required String userId, required String initials, required UserRole role}) → Kişi kartındaki
  profil dairesi.
- PhotoCropScreen({required Uint8List photo}) → Seçilen fotoğrafı profil dairesine yerleştirme ekranı.
lib/widgets/user_avatar.dart
- UserAvatar({required String initials, required UserRole role, String? userId, double radius = 18}) → Kullanıcının
  profil fotoğrafı; fotoğraf yoksa baş harfi, kendi türünün rengiyle.
        userId: Oturumdaki kullanıcının kimliği.
```

### P-17.4 – Şifre, gizlilik ve yardım

```text
lib/screens/profile/profile_support_screens.dart

ChangePasswordScreen "Şifre Değiştir": bilgi kartı "Güçlü bir şifre seçin" / "En az 8 karakter, harf ve rakam kullanın;
adınız veya doğum tarihiniz gibi kolay tahmin edilen bilgilerden kaçının." Alanlar "Mevcut şifre", "Yeni şifre" (yardım
"En az 8 karakter, harf ve rakam"), "Yeni şifre tekrar"; her birinde göster/gizle düğmesi. Doğrulama sırasıyla: "Mevcut
şifrenizi girin.", "Yeni şifreniz en az 8 karakter olmalı.", "Yeni şifreniz en az bir harf ve bir rakam içermeli.", "Yeni
şifre mevcut şifreden farklı olmalı.", "Yeni şifrenizi tekrar girin.", "Şifreler eşleşmiyor." "Şifreyi Güncelle" →
AuthService.changePassword → "Şifreniz güncellendi."

PrivacyPermissionsScreen "Gizlilik ve İzinler": "Uygulamanın hangi izinleri neden kullandığını görün, yasal metinlere
buradan ulaşın."
- "Uygulama izinleri": Konum ("Yakındaki hizmetleri göstermek ve bildirimlere konum eklemek için."), Kamera ("Arıza
  bildirimi ve profil fotoğrafı eklemek için."), Bildirimler ("Talep durumları ve önemli duyurular hakkında bilgilendirme
  için."). Dokununca "{izin} iznini telefonunuzun ayarlarından, {uygulama adı} uygulamasının izinler bölümünde
  değiştirebilirsiniz."
- "Yasal metinler": KVKK ("Kişisel verilerinizin nasıl işlendiği") ve Kullanım Koşulları ("Uygulamayı kullanırken uyulacak
  kurallar"); P-6.7 penceresini açar. Not: "Kayıt olurken onayladığınız metinlerin aynısıdır."

HelpSupportScreen "Yardım ve Destek": "Size nasıl yardımcı olabiliriz?", arama "Yardım konularında ara" (searchKey; soru ve
yanıtta).
- "Sık Sorulan Sorular": help_articles canlı izlenir, açılır satırlar (soru 14.5/w700). "Sorular yükleniyor…"; hatada
  tekrar deneme; hiç yoksa "Henüz soru eklenmedi" / "Sorunuz için aşağıdan bize ulaşabilirsiniz."; aramada yoksa "Sonuç
  bulunamadı" / "Farklı bir kelimeyle aramayı deneyin ya da aşağıdan bize ulaşın."
- "Bize ulaşın": "Belediye Çağrı Merkezi" 15.5/w800, "Sorunuzun yanıtını bulamadıysanız bizi arayın.", düğme "Çağrı
  Merkezini Ara (153)" (AppBrand.callCenter, P-2.6 callPhone).
Çağrı merkezi araması callPhone'a name olarak "Belediye Çağrı Merkezi" verir.

Simgeler: Konum location_on_outlined, Kamera camera_alt_outlined, Bildirimler notifications_none_rounded, izin satırında
open_in_new_rounded; KVKK privacy_tip_outlined, koşullar description_outlined; arama search_rounded, "Aramayı temizle"
close_rounded, sonuç yok search_off_rounded; çağrı merkezi support_agent_rounded ve call_rounded; şifre
lock_outline_rounded / lock_reset_rounded, göster/gizle visibility_outlined / visibility_off_outlined.
Şifre alanlarıyla düğme arasında 26 boşluk.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/profile/profile_support_screens.dart
- ChangePasswordScreen()
- PrivacyPermissionsScreen()
- HelpSupportScreen()
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/17-profile-settings.md](../screens/17-profile-settings.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-17.1** Kişisel bilgiler kaydedilir; değişen ad ana sayfaya ve menüye hemen yansır.
- **AC-17.2** Bildirim tercihleri kalıcıdır.
- **AC-17.3** Çıkış yapınca oturum kapanır ve giriş ekranı açılır.
- **AC-17.4** Yeni şifre kuralları denetlenir.
- **AC-17.5** Yasal metinler, yardım soruları ve çağrı merkezi çalışır.
- **AC-17.6** Profil fotoğrafı yerleştirilir, kaydedilir, kaldırılır; hata eskisini bozmaz ve girişi engellemez.
- **AC-17.7** Fotoğraf yoksa baş harf, rolün renginde görünür.

## Kapsam Dışı

E-posta adresini değiştirme, hesabı uygulamadan silme, karanlık tema, dil seçimi.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-17.1 | `lib/providers/profile_store.dart`, `lib/repositories/profile_photo_repository.dart` |
| P-17.2 | `lib/screens/profile/profile_screen.dart`, `lib/screens/profile/profile_widgets.dart` |
| P-17.3 | `lib/screens/profile/profile_photo.dart`, `lib/widgets/user_avatar.dart` |
| P-17.4 | `lib/screens/profile/profile_support_screens.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/auth_flow_test.dart`

- AC-17.2 Bildirim tercihi kaydedilemezse eski hâline döner
- AC-17.4 Şifre değiştirme mevcut şifreyi doğrular

`test/profile_photo_test.dart`

- AC-17.6 Galeriden seçilen fotoğraf yerleştirilip kaydedilir
- AC-17.6 Fotoğraf ortadan başlar; sürükleme ve yakınlaştırma kesilen kareyi değiştirir
- AC-17.6 Yerleştirmeden vazgeçilirse hiçbir şey değişmez
- AC-17.6 Fotoğraf kaldırılınca baş harf geri gelir
- AC-17.6 Kaydedilemezse eski fotoğraf kalır ve nedeni yazar
- AC-17.6 {rol}: kayıtlı fotoğraf üst çubukta da görünür
- AC-17.6 Personel fotoğrafını Hesabım sekmesinden ekler
- AC-17.6 Fotoğraf okunamazsa giriş engellenmez, baş harf görünür
- AC-17.6 Çıkıştan sonra gelen fotoğraf gösterilmez ve bellekte kalmaz

`test/profile_screen_test.dart`

- AC-17.1 Profil gruplu ayarları ve hesap bilgisini gösterir
- AC-17.1 Kişisel bilgiler kaydedilir ve hesaba yansır
- AC-17.1 Değişen ad ana sayfaya ve menüye hemen yansır
- AC-17.2 Bildirim tercihleri profilden çıkınca da korunur
- AC-17.3 Çıkış yapınca oturum kapanır ve giriş ekranı açılır
- AC-17.4 Şifre değiştirme yeni şifrenin farklı olmasını ister
- AC-17.5 Gizlilik ekranı yasal metinleri açar
- AC-17.5 Yardım soruları yüklenemezse yeniden denenir
- AC-17.5 Yardım araması Türkçe harf farkını önemsemez
- AC-17.5 Yardım ekranından belediyenin çağrı merkezi aranır
