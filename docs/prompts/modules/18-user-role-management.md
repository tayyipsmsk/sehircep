# 18 – Kullanıcı, Rol ve Birim Yönetimi (Sistem Yöneticisi)

**Amaç:** Sistem Yöneticisinin personel hesaplarını, rollerin işlem bazında yetkilerini ve belediye birimlerini uygulamadan yönetmesini sağlamak.

**Bağlam:** P-6.3 OrganizationStore ve AccessControl, P-11.2 personel iskeleti, P-11.3 talep listesi. Gereksinimler: FR-6.7, FR-10.1 – FR-10.4, BR-10, BR-11. Sistem Yöneticisi şehir içeriğini değiştirmez.

## Promptlar

### P-18.1 – Yönetici paneli ve ortak bileşenler

```text
lib/screens/admin/admin_panel.dart – AdminPanel({user, onLogout}). Kullanıcı kaydı OrganizationStore'dan canlı okunur: kendi
adını değiştirince selamlama da değişir. Sekmeler: "Ana sayfa" (home_rounded), "Talepler" (format_list_bulleted_rounded,
rozet atama bekleyen; "Tüm birimlerdeki vatandaş talepleri"), "Yönetim" (admin_panel_settings_outlined), "Hesabım".

Ana sayfa:
- StaffGreeting; rozet admin_panel_settings_outlined "Tüm birimler" / "Yetki alanınız".
- StaffHighlightCard (location_city_rounded) "Belediye genelinde {n} açık talep" (yoksa "Açık talep bulunmuyor") / "Tüm
  birimlerdeki vatandaş talepleri"; kutular "Atama Bekleyen" ve "Onay Bekleyen".
- "Birimlere göre açık talepler" kartı: açık talebi olan birimler çoktan aza, ilk 4'ü (kısa ekranda 3); ad 13/w600, 8
  kalınlıkta çubuk (primary, zemin softTint), sayı 14/w800. Satır birimin açık taleplerini açar; sağda "Birimler" ya da
  "Tümü (+{n})" birim ekranını açar. Boşken "Açık talebi olan birim yok."
- "Son İşlemler" ve "Tüm Talepler"; boşken "Henüz işlem bulunmuyor." Kısa ekran eşiği 800, davranış P-11.3 gibi.

lib/screens/admin/admin_widgets.dart
- AdminTag(label, color, filled): 11/w700, yarıçap 20; dolu ise rengin %10'u zemin, değilse %35 kenar. RoleBadge(role): rol
  renginde dolu etiket.
- AdminIcon(icon, color, size 44): yarıçap size*.3, simge size*.52. AdminCard(icon, title, subtitle, onTap, trailing):
  yarıçap 16, dolgu 14,14,8,14, başlık 15/w800, alt yazı 12.5.
- AdminIntro 13 muted; AdminSectionTitle 15/w800; AdminEmptyNotice; AdminPrimaryButton (52, yarıçap 18, meşgul göstergesi);
  AdminAddButton (geniş yüzen düğme, primaryDark, yarıçap 18); adminDialogTitle.
- NoPermissionView: lock_outline_rounded, "Bu bölüme erişim yetkiniz yok." / "Yetkiler Sistem Yöneticisi tarafından rol
  ekranından verilir."

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/admin/admin_panel.dart
- AdminPanel({required AppUser user, required ValueChanged<BuildContext> onLogout}) → Sistem Yöneticisinin paneli.
lib/screens/admin/admin_widgets.dart
- RoleBadge(UserRole role) → Yönetim ekranlarının ortak parçaları.
- AdminTag(String label, {Color color = AppBrand.primaryDark, bool filled = false}) → Küçük, yuvarlak etiket (birim
  adı, "Pasif" gibi).
- AdminCard({required IconData icon, required String title, required String subtitle, VoidCallback? onTap, Widget?
  trailing, Color iconColor = AppBrand.primaryDark}) → Yönetim ekranlarında beyaz, ince kenarlı, dokunulabilir kart.
- AdminIcon(IconData icon, {Color color = AppBrand.primaryDark, double size = 44}) → Renkli, yumuşak zeminli kare ikon
  (rol renkleri için).
- AdminIntro(String text) → Ekran başındaki kısa açıklama yazısı.
- AdminSectionTitle(String text) → Bölüm başlığı (ör. yetki grupları, form bölümleri).
- NoPermissionView() → Yetkisi olmayan kullanıcı bir yönetim ekranına ulaşırsa gösterilir.
- AdminEmptyNotice({required IconData icon, required String title, required String message}) → Liste boşken gösterilen
  kart.
- AdminPrimaryButton({required String label, required VoidCallback onPressed, IconData? icon, bool busy = false}) →
  Yönetim ekranlarındaki ana düğme (Kaydet, Oluştur).
        busy: Kayıt sürerken düğme kapanır ve yerinde ilerleme göstergesi döner.
- AdminAddButton({required IconData icon, required String label, required VoidCallback onPressed}) → Yönetim
  ekranlarındaki "yeni ekle" düğmesi.
- Text adminDialogTitle(String text) → Yönetim ekranlarındaki onay ve giriş pencereleri için ortak başlık stili.
```

### P-18.2 – Yönetim sekmesi ve kullanıcılar

```text
lib/screens/admin/admin_management_view.dart – AdminManagementView({user, title}): "Kullanıcıları, rollerin yetkilerini,
belediye birimlerini ve cenaze duyurularını tek yerden yönetin." Yalnızca yetkisi olan bölümler görünür:
| yetki | başlık | alt yazı | simge |
| manageUsers | Kullanıcılar | {n} kullanıcı · pasif hesap yok / {n} pasif | group_outlined |
| manageRoles | Roller ve Yetkiler | 5 rol · işlem bazında yetkiler | verified_user_outlined |
| manageDepartments | Birimler ve Ekipler | {n} birim · {n} açık talep | account_tree_outlined |
| manageNotices | Cenaze Duyuruları | Yanlış ya da uygunsuz duyuruyu kaldırma | feed_outlined |
Son satır P-14.4 listesini yönetim kipinde açar. Not: "Kullanıcı, rol ve birim değişiklikleri kaydedilir; kişiler yeni
yetkilerini bir sonraki girişlerinde kullanır." Hiç yetki yoksa NoPermissionView.

lib/screens/admin/user_management_screen.dart
- Kullanıcı listesi oturum açılırken yüklenir (P-6.4); ekran yeniden okumaz. Formda seçili birim artık listede yoksa seçim
  boşaltılır.
- UserManagementScreen "Kullanıcılar": arama "Ad, e-posta veya birim ara"; sayılı rol süzgeci ("Tümü (12)", …); "{n}
  kullanıcı"; satırda rol simgesi, ad 15/w800 (pasifse muted), e-posta, etiketler: rol, birim, "Pasif" (0xFFB3261E).
  "Yeni Kullanıcı" düğmesi. Boşken "Kullanıcı bulunamadı" / "Aramayı veya rol seçimini değiştirmeyi deneyin."
- UserFormScreen "Yeni Kullanıcı" / "Kullanıcıyı Düzenle" (en çok 560 genişlik): özet kartı ("Yeni hesap" / "Rolüne göre
  yetkileri otomatik belirlenir.").
  "Kişi bilgileri": "Ad soyad" ("Ad soyad girin."), "E-posta adresi" ("Geçerli bir e-posta adresi girin."; yeni hesapta
  "Kişi bu adrese gelen bağlantıyla şifresini belirler.", düzenlemede kilitli ve "Giriş adresi değiştirilemez.").
  "Rol ve birim": "Rol" (yeni hesapta Saha Ekibi seçili); birim gereken rolde "Yönettiği birim" (Birim Yöneticisi) ya da
  "Bağlı olduğu ekip", boşsa "Birim seçin."; altında rolün açıklaması rol renginde kutuda.
  "Hesap durumu": "Hesap aktif" anahtarı, "Pasif kullanıcılar uygulamaya giriş yapamaz." Kişi kendi rolünü ve durumunu
  değiştiremez: "Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz."
- "Kullanıcı Oluştur" → OrganizationStore.addUser → "Kullanıcı oluşturuldu. Şifresini belirlemesi için {e-posta} adresine
  e-posta gönderildi."; "Kaydet" → "Kullanıcı bilgileri güncellendi."; "Şifre belirleme bağlantısı gönder" → "{e-posta}
  adresine şifre belirleme bağlantısı gönderildi."
- Notlar: "Hesap açılınca kişiye şifresini belirlemesi için e-posta gider; yönetici şifreyi görmez." / "Değişiklikler
  kaydedilir ve kişinin bir sonraki girişinde geçerli olur."

Simgeler: person_add_alt_1_rounded (yeni kullanıcı), check_rounded (kaydet), person_search_outlined (sonuç yok), search_rounded,
"Aramayı temizle" close_rounded, bağlantı mark_email_read_outlined.
Alan simgeleri: ad person_outline_rounded, e-posta mail_outline_rounded, rol verified_user_outlined, birim account_tree_outlined.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/admin/admin_management_view.dart
- AdminManagementView({required AppUser user, String? title}) → Kullanıcılar, roller, birimler ve cenaze duyuruları
  bölümlerine giriş.
        title: Verilirse en üstte büyük başlık olarak gösterilir (sekme).
lib/screens/admin/user_management_screen.dart
- UserManagementScreen({required AppUser user}) → Kullanıcı listesi: arama, role göre filtre, yeni kullanıcı ekleme.
- UserFormScreen({required AppUser actor, AppUser? editing}) → Kullanıcı ekleme ve düzenleme formu: ad, e-posta, rol,
  birim, aktiflik.
```

### P-18.3 – Roller ve yetkiler

```text
lib/screens/admin/role_management_screen.dart
- RoleManagementScreen "Roller ve Yetkiler": "Bir role dokunarak hangi işlemleri yapabileceğini belirleyin. Değişiklik
  kaydedilir ve o roldeki kullanıcılara bir sonraki girişlerinde uygulanır."; her rol için kart "{n} kullanıcı · {n}
  yetki" (Sistem Yöneticisinde " · kilitli").
- RolePermissionsScreen(role), başlık rolün adı: özet kartı (simge 48, açıklama 14/w700, "{n} kullanıcı · {açık} / {toplam}
  yetki açık"); Permission.group başlıkları altında her yetki için anahtar (P-3.1 adları, 14). Değişiklik
  OrganizationStore.setPermission ile kaydedilir; yazılamazsa anahtar geri döner ve nedeni yazar.
- Sistem Yöneticisinin yetkileri kilitlidir: "Sistem Yöneticisi yetkileri kilitlidir; yönetim erişiminin kaybedilmesini
  önlemek için değiştirilemez."
- Not: "Değişiklik kaydedilir; o roldeki kullanıcılar yeni yetkileri bir sonraki girişlerinde kullanır."

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/admin/role_management_screen.dart
- RoleManagementScreen({required AppUser user}) → Rollerin listesi; her rolün işlem bazında yetkileri buradan
  yönetilir.
- RolePermissionsScreen({required AppUser user, required UserRole role}) → Tek bir rolün yetki anahtarları, gruplara
  ayrılmış hâlde.
```

### P-18.4 – Birimler ve ekipler

```text
lib/screens/admin/department_management_screen.dart – DepartmentManagementScreen "Birimler ve Ekipler": "Talepler kategoriye
göre ilgili birime yönlendirilir. Birime dokunarak taleplerini görebilirsiniz; kullanıcısı veya talebi olan birim
silinemez."
- Kart: birim adı, "{n} yönetici · {n} saha personeli · {n} açık talep"; dokununca birimin talepleri; sağda "Birimi sil".
- "Yeni Birim" penceresi: "Birim adı" ("Birim adı girin."), "Yeni birimin saha ekibi de aynı adı taşır.", "Vazgeç" / "Ekle"
  → "{birim} birimi eklendi."
- Silme penceresi "Birimi sil": "{birim} birimi silinsin mi? Kullanıcısı veya talebi olan birim silinemez.", "Sil"
  (0xFFB3261E) → "{birim} birimi silindi." Redleri OrganizationStore verir (P-6.3).
- Boşken "Henüz birim yok" / "Yeni Birim düğmesiyle ilk birimi ekleyin."
Karta dokununca ManagerRecordsPage(title: birim adı, department: birim adı, onlyOpen: false) açılır.
"Yeni Birim" ve kaldırma pencereleri kapandıktan sonra işlem yapılır; sonuç ya da hata SnackBar ile yazılır.

Simgeler: birim account_tree_outlined, ekle add_rounded, sil delete_outline_rounded.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/admin/department_management_screen.dart
- DepartmentManagementScreen({required AppUser user}) → Belediye birimleri ve her birimin yöneticisi, saha ekibi ve
  açık talepleri.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/18-user-role-management.md](../screens/18-user-role-management.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-18.1** Panel belediye genelini özetler; bütün birimlerin talepleri görülür ve açılır.
- **AC-18.2** Personel hesabı uygulamadan açılır, düzenlenir, pasif yapılır; pasif hesap giriş yapamaz.
- **AC-18.3** Yönetici kendi rolünü ve hesap durumunu değiştiremez.
- **AC-18.4** Rol yetkileri kaydedilir; Sistem Yöneticisinin yetkileri kilitlidir.
- **AC-18.5** Birim eklenir; bağlı kaydı olmayan birim silinir.
- **AC-18.6** Yanlış cenaze duyurusunu yalnızca Sistem Yöneticisi, mezar kaydıyla birlikte kaldırır.

## Kapsam Dışı

Yeni rol tanımlama, kullanıcıyı kalıcı silme (hesap pasif yapılır), şehir içeriğini uygulamadan düzenleme.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-18.1 | `lib/screens/admin/admin_panel.dart`, `lib/screens/admin/admin_widgets.dart` |
| P-18.2 | `lib/screens/admin/admin_management_view.dart`, `lib/screens/admin/user_management_screen.dart` |
| P-18.3 | `lib/screens/admin/role_management_screen.dart` |
| P-18.4 | `lib/screens/admin/department_management_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/access_control_test.dart`

- AC-18.2 Kullanıcı ve birim yönetimi: Aynı e-posta ile ikinci kullanıcı eklenemez
- AC-18.2 Kullanıcı ve birim yönetimi: Birimsiz saha personeli eklenemez, birimle eklenir
- AC-18.3 Kullanıcı ve birim yönetimi: Son aktif Sistem Yöneticisi rolünü kaybedemez
- AC-18.5 Kullanıcı ve birim yönetimi: Kullanıcısı olan birim silinemez, boş birim silinir

`test/admin_panel_test.dart`

- AC-18.1 Sistem Yöneticisi selamlanır, belediye geneli öne çıkar
- AC-18.1 Birimlere göre açık talepler en yoğun birimden sıralanır
- AC-18.1 Talepler sekmesi tüm birimleri gösterir
- AC-18.1 Son işlemlerden talep açılır, Tüm Talepler sekmeye gider
- AC-18.1 Hesabım sekmesi yönetim yetkilerini gösterir ve çıkış yapar
- AC-18.1 Panel ve yönetim ekranları küçük ekranda ve büyük yazıda taşmaz
- AC-18.2 Kullanıcılar aranır, role göre süzülür ve düzenlenir
- AC-18.2 Kendi adını değiştirince panel yeni adla selamlar
- AC-18.2 Yeni kullanıcı birimiyle birlikte oluşturulur
- AC-18.3 Yönetici kendi rolünü ve hesap durumunu değiştiremez
- AC-18.4 Rol yetkileri değiştirilir, Sistem Yöneticisi kilitli kalır
- AC-18.5 Birim eklenir, silinir ve taleplerine gidilir
- AC-18.6 Yanlış cenaze duyurusu mezar kaydıyla birlikte kaldırılır
- AC-18.6 Cenaze duyurularını kaldırma yetkisi yalnızca Sistem Yöneticisindedir

`test/organization_test.dart`

- AC-18.2 Personel yönetimi: yeni personele hesap açılır, belge yazılır ve e-posta gider
- AC-18.2 Personel yönetimi: belge yazılamazsa açılan hesap geri silinir
- AC-18.2 Personel yönetimi: pasif yapılan personel artık giriş yapamaz
- AC-18.2 Personel yönetimi: kaydedilemeyen değişiklik listeye yansımaz
- AC-18.2 Personel yönetimi: e-posta adresi düzenlemede değişmez
- AC-18.2 düzenlemede e-posta kilitlidir ve şifre bağlantısı gönderilir
- AC-18.4 Rol yetkileri ve birimler: yetki değişikliği kaydedilir
- AC-18.4 Rol yetkileri ve birimler: kaydedilemeyen yetki değişikliği geri alınır
- AC-18.5 Rol yetkileri ve birimler: yeni birim kalıcı kimlikle kaydedilir
