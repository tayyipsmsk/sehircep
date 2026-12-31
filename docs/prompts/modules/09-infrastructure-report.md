# 09 – Arıza Bildirimi

**Amaç:** Vatandaşın fotoğraf, konum ve kategoriyle üç adımda arıza bildirmesini sağlamak; aynı sorunun iki kez kaydedilmesini azaltmak.

**Bağlam:** P-3.2 modelleri, P-4.4 kuralları, P-2.6 CityMap. Gereksinimler: FR-2.1 – FR-2.6, BR-1, BR-3, BR-4.

## Promptlar

### P-9.1 – Fotoğraf servisi

```text
// lib/services/photo_service.dart
// dışa aktarır (export): core/app_failure.dart
enum PhotoSource {
  camera,
  gallery;
}
// Kamera ve galeri. Seçilen fotoğraf küçültülmüş JPEG olarak döner.
abstract class PhotoService {
  static PhotoService instance = DevicePhotoService();
  // Bilgisayarda kamera ile çekim desteklenmez.
  bool get hasCamera;
  // Kullanıcı vazgeçerse `null` döner.
  Future<Uint8List?> pick(PhotoSource source);
  // Fotoğrafın seçilen karesini profil fotoğrafı boyutunda döner.
  Future<Uint8List> crop(PhotoCrop crop);
}
// Fotoğraftan alınacak kare; değerler pikseldir.
typedef PhotoCrop = ({Uint8List photo, int left, int top, int side});
// Kaydedilen fotoğrafın hedef üst sınırı.
const photoTargetBytes = 300 * 1024;
// Profil fotoğrafının en uzun kenarı (piksel) ve hedef üst sınırı.
const profilePhotoSide = 512;
const profilePhotoTargetBytes = 120 * 1024;
// Fotoğrafı en uzun kenarı 1280 piksel olacak şekilde küçültür ve yaklaşık [photoTargetBytes] altına indirir.
// Bildirimler herkese açık olduğundan çekim yeri gibi gizli fotoğraf bilgileri (EXIF) de silinir. Dosya
// fotoğraf değilse `null` döner.
Uint8List? compressPhoto(Uint8List source);
// Fotoğraftan seçilen kareyi keser ve profil fotoğrafı boyutuna indirir. Dosya fotoğraf değilse `null` döner.
Uint8List? cropPhoto(PhotoCrop crop);
// Fotoğrafın eni ve boyu; dosya fotoğraf değilse `null` döner.
({int width, int height})? photoSizeOf(Uint8List bytes);

- pick: image_picker, en çok 1600x1600, kalite 90, requestFullMetadata false; sonra compressPhoto ayrı iş parçacığında
  (compute) çalışır.
- compressPhoto: yön düzeltilir, uzun kenar 1280'e iner, EXIF silinir. JPEG kalitesi 82'den başlar, 12'şer düşer; 50'nin
  altında hâlâ büyükse uzun kenar 3/4'e iner ve yeniden denenir (uzun kenar 480 ya da altındaysa son hâli kalır). cropPhoto aynı yöntemi, aynı 480 sınırıyla kullanır; kareyi
  sınırların içinde tutar, profilePhotoSide'dan büyükse küçültür. İkisi de dosya fotoğraf değilse null döner.
- Hatalar: "Bu dosya fotoğraf olarak açılamadı. Başka bir fotoğraf seçin."; kamera izni kapalı → "Kamera izni kapalı.
  Telefonunuzun ayarlarından ŞehirCep için kamera iznini açabilir ya da galeriden fotoğraf seçebilirsiniz."; galeri izni
  → "Fotoğraflara erişim izni kapalı. Telefonunuzun ayarlarından ŞehirCep için izin verebilirsiniz."; kamera yok → "Bu
  cihazda kullanılabilir kamera bulunamadı."; diğer → "Fotoğraf alınamadı. Lütfen tekrar deneyin."

lib/widgets/photo_source_sheet.dart – pickPhotoWithSheet(context, {VoidCallback? onRemove}) → Future<Uint8List?>. Alt
pencerede "Fotoğraf çek" (kamera varsa), "Galeriden seç", onRemove verilirse kırmızı (0xFFB3261E) "Fotoğrafı kaldır".
Tek seçenek galeri ise pencere açılmadan galeri açılır. Kullanıcı vazgeçerse null döner, fotoğraf alınamazsa AppFailure
fırlatır (çağıran ekran gösterir). "Fotoğrafı kaldır" seçilince pencere kapandıktan sonra onRemove çağrılır ve null döner.
hasCamera: ImagePicker.supportsImageSource(ImageSource.camera).

Simgeler: photo_camera_outlined, photo_library_outlined, delete_outline_rounded. image_picker hata kodları: camera_access_denied,
camera_access_denied_without_prompt (kamera izni), photo_access_denied (galeri izni), no_available_camera.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/services/photo_service.dart (dışa aktarır: core/app_failure.dart)
- ({int width, int height})? photoSizeOf(Uint8List bytes) → Fotoğrafın eni ve boyu; dosya fotoğraf değilse `null`
  döner.
lib/widgets/photo_source_sheet.dart
- Future<Uint8List?> pickPhotoWithSheet(BuildContext context, { VoidCallback? onRemove}) → Kamera/galeri seçimini
  sorar ve seçilen fotoğrafı döner.
```

### P-9.2 – Bildirim ve fotoğraf depoları

```text
// lib/repositories/report_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/report.dart, models/report_transition.dart, models/ticket_activity.dart
// Vatandaşın verdiği tepkiyi gösteren anahtar; `report_supports` belgesinin kimliği de bununla başlar.
typedef Reaction = ({String reportId, ReactionKind kind});
// Arıza bildirimleri: `reports`, `report_categories`, `report_supports` ve `ticket_activities` koleksiyonları.
abstract class ReportRepository {
  static ReportRepository instance = FirestoreReportRepository();
  // Kategoriler, [ReportCategory.order] sırasıyla.
  Future<List<ReportCategory>> fetchCategories();
  // Tüm bildirimler, yeniden eskiye. Harita herkese açıktır; iptal edilenler gelmez.
  Stream<List<Report>> watchAll();
  // Bir birimin sorumlu olduğu bildirimler, yeniden eskiye; iptal edilenler gelmez.
  Stream<List<Report>> watchDepartment(String departmentId);
  // Vatandaşın iptal ettikleri dahil kendi bildirimleri, yeniden eskiye.
  Stream<List<Report>> watchOwned(String ownerId);
  // Tek bildirim; silinmişse `null`.
  Stream<Report?> watchOne(String id);
  // Kategorideki çözülmemiş bildirimler (benzer kayıt uyarısı için).
  Future<List<Report>> fetchUnresolved(String categoryId);
  // Bildirimi fotoğrafıyla birlikte kaydeder ve kimliğini döner.
  Future<String> create(ReportDraft draft, {required String ownerId});
  // Vatandaşın verdiği destek ve beğeniler.
  Stream<Set<Reaction>> watchReactions(String userId);
  // Desteği ya da beğeniyi verir veya geri alır; sayaç birlikte değişir.
  Future<void> setReaction(Reaction reaction, { required String userId, required bool on});
  // Personelin işlem geçmişi, yeniden eskiye. [departmentId] verilirse yalnızca o birimin işlemleri.
  Stream<List<TicketActivity>> watchActivities({String? departmentId});
  // Durum değişikliğini uygular.
  Future<void> apply(ReportTransition transition);
}
// `reports` belgesini uygulama modeline çevirir. Bilinmeyen durum, işlem yapılmamış sayılır.
Report reportFromDocument(String id, Map<String, dynamic> data);

// lib/repositories/report_photo_repository.dart
// Bildirim fotoğrafları. Ücretsiz planda Firebase Storage olmadığından küçültülmüş fotoğraflar `report_photos`
// koleksiyonunda, bildirimden ayrı belgelerde durur; böylece harita ve listeler fotoğrafları indirmez.
//
abstract class ReportPhotoRepository {
  static ReportPhotoRepository instance = FirestoreReportPhotoRepository();
  // Fotoğrafın JPEG verisi; yoksa `null`.
  Future<Uint8List?> fetch(String reportId, ReportPhotoKind kind);
}

FirestoreReportRepository:
- watchAll: createdAt azalan, limit 500; watchDepartment: departmentId eşit; watchOwned: ownerId eşit; watchActivities:
  createdAt azalan, limit 300. Eşitlikle süzülen listeler telefonda tarihe göre sıralanır, böylece ek dizin gerekmez; watchActivities
  bunun dışındadır: departmentId ve createdAt dizinini kullanır.
- fetchUnresolved: kategorideki tamamlanmamış ve iptal edilmemiş kayıtlar.
- create: işlem içinde kategori belgesini okur; başlık "{kategori} bildirimi", birim kategorinin birimi. Aynı işlemde
  reports, report_photos/{id}_before ve ilk ticket_activities (received) yazılır.
- apply(ReportTransition): bildirimi yeniden okur, önceki durum uymuyorsa AppFailure verir (başkası daha önce değiştirmiş
  olabilir); bildirimi, işlem kaydını, gerekiyorsa "sonrası" fotoğrafını ve vatandaşın bildirimini birlikte yazar.
- setReaction: report_supports belgesini oluşturur ya da siler, sayacı aynı işlemde 1 artırır ya da azaltır.
Fotoğraf deposu son 12 fotoğrafı bellekte tutar; "sonrası" fotoğrafı düzeltmeyle değişebildiği için tutulmaz.
apply: işlem kaydındaki departmentId, atamada yeni birim, diğer adımlarda bildirimin birimidir. hasAfterPhoto yalnızca yeni
fotoğraf gelince true yazılır, geri false yapılmaz. Durum bu sırada değiştiyse "Talebin durumu bu sırada değişti; güncel
durumu kontrol edin."
watchAll en yeni 500 bildirimi, watchActivities en yeni 300 işlemi izler. setReaction işlem (transaction) içinde destek belgesine
bakar: istenen durum zaten varsa hiçbir şey yazmaz, sayaç ikinci kez değişmez.

Diğer açıklamalar: "Seçtiğiniz kategori artık kullanılmıyor." ve "Talebin durumu bu sırada değişti; güncel durumu kontrol edin."
Kayıt yoksa "Bildirim bulunamadı."; fotoğraf okunamazsa "Fotoğraf yüklenemedi." report_photos: contentType "image/jpeg",
reportId, kind, uploadedBy, data (Blob), createdAt. reports: updatedAt ve son işlem kaydının kimliği lastActivityId her geçişte
yazılır.
```

### P-9.3 – Konum seçme ekranı

```text
lib/screens/citizen/location_picker_screen.dart – LocationPickerScreen({LatLng? initial, title 'Konumu Seçin', hint
'İğneyi sorunun olduğu yere getirin.', action 'Bu Konumu Kullan', zoom 17, showAddress true, String? Function(LatLng)?
check}). Sonuç PickedPlace = ({LatLng point, String? address}).

- Ortada sabit kırmızı iğne (MapPin 0xFFC44843, 42); harita altından kaydırılır. Sağ altta "Konumuma git".
- Harita durduktan 500 ms sonra adres aranır: "Adres aranıyor…", sonra kısa adres ya da hint.
- Altta TintedIcon 40 + adres (w700) ve onay düğmesi (52 yükseklik, StadiumBorder).
- check bir metin döndürürse kırmızı gösterilir ve ekran kapanmaz (mezar yeri seçiminde kullanılır).
Ekran açılınca ve "Konumuma git" sonrasında adres beklemeden aranır; yalnızca kaydırmada 500 ms beklenir. "Konumuma git" haritayı
ve seçili noktayı aynı anda bulunan konuma taşır; hata SnackBar ile yazılır. Onayda o ana kadar bulunan adres döner (yoksa null).
Bu ekranı açan her yer önce hideCurrentSnackBar çağırır; eski ileti onay ve konum düğmelerini örtmez.

Simgeler: my_location_rounded ("Konumuma git"), adres location_on_outlined.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/location_picker_screen.dart
- LocationPickerScreen({LatLng? initial, String title = 'Konumu Seçin', String hint = 'İğneyi sorunun olduğu yere
  getirin.', String action = 'Bu Konumu Kullan', double zoom = 17, bool showAddress = true, String? Function(LatLng
  point)? check}) → Haritada yer seçme ekranı: arızanın yeri ya da mezar yeri.
        initial: Haritanın açıldığı yer; verilmezse şehir merkezi.
        hint: Adres bulunana kadar gösterilen açıklama.
        action: Seçimi tamamlayan düğmenin adı.
        showAddress: `false` ise adres aranmaz, hep hint görünür.
        check: Seçilen yer uygun değilse nedenini döner; ekran açık kalır.
```

### P-9.4 – Arıza Bildir ekranı

```text
lib/screens/citizen/infrastructure_report.dart – InfrastructureReportScreen({Report? previous}), başlık "Arıza Bildir",
sağ üstte "Adım 1 / 3". Altta sabit düğme (54): "Devam Et", son adımda "Bildirimi Gönder". Geri tuşu önceki adıma döner.
Üstte numaralı adım çizgisi: "Fotoğraf & Konum", "Kategori", "Onay"; geçilen adımda onay işareti.

Adım 1 – "Fotoğraf ve Konum" / "Sorunun fotoğrafını ekleyin ve konumu kontrol edin."
- Fotoğraf alanı 210: "Sorunun fotoğrafını ekleyin", "Sorun net görünecek şekilde çekin.", "Fotoğraf Çek" ve "Galeriden
  Seç". Hazırlanırken "Fotoğraf hazırlanıyor…". Eklenince görsel, yeşil "Fotoğraf eklendi" etiketi ve "Değiştir".
- Konum kartı: açılışta konum istenir ("Konumunuz alınıyor…"). Bulununca "Sorunun yeri", harita önizlemesi (130), adres
  alanı (kendiliğinden dolar, düzenlenebilir; en çok 160) ve "Düzelt". Bulunamazsa "Konum seçilmedi", neden, "Konumumu
  Kullan" ya da izin kapalıysa "Ayarları Aç", ve "Haritadan Seç" (P-9.3).
- "Not (isteğe bağlı)", en çok 250; yardım: "Bildirimler haritada herkese açıktır; ad, telefon gibi kişisel bilgi
  yazmayın."
- Eksikse: "Devam etmek için bir fotoğraf ekleyin.", "Sorunun yerini haritadan seçin.", "Adresi ya da yakındaki bir yeri
  kısaca yazın."

Adım 2 – "Sorun Kategorisini Seçin" / "Bildiriminiz seçtiğiniz kategoriye göre ilgili birime iletilir."
- report_categories iki sütunlu kutularda (136 yükseklik): simge, ad, örnek sorunlar; seçilen primaryDark kenarlı.
  Simgeler (lib/widgets/report_category_icon.dart – reportCategoryIcon(id)): yol-kaldirim construction, aydinlatma
  lightbulb, cop-temizlik delete, su-kanal water_drop, park-bahce park, sokak-hayvani pets, diğer report_problem.
- Seçilmezse "Lütfen bir sorun kategorisi seçin."
- Devam edince aynı kategoride çözülmemiş ve 150 metre içindeki en yakın kayıt aranır ("Benzer kayıt aranıyor…"). Varsa
  "Yakınınızda benzer bildirim var" penceresi: kayıt özeti ve destek sayısı ile
  - başkasının kaydı: "Aynı sorun daha önce bildirilmiş olabilir. Mevcut bildirimi desteklemek çözümü hızlandırır." →
    "Mevcut Bildirimi Destekle" (destek verilir, ekran kapanır, "Mevcut bildirimi desteklediniz.")
  - kendi kaydı: "Bu sorunu daha önce bildirmiş olabilirsiniz. Durumunu İşlemlerim ekranından takip edebilirsiniz." →
    "Vazgeç"
  - destekleme kapalıysa: "Aynı sorun daha önce bildirilmiş olabilir. Durumunu haritadan takip edebilirsiniz."
  - "Yine de Yeni Bildirim Oluştur"
  Arama yapılamazsa bildirim engellenmez.

Adım 3 – "Bildirimi Onaylayın" / "Göndermeden önce bilgileri kontrol edin."
- Fotoğraf (170), Kategori, Konum, Not ("Not eklenmedi"). Bilgi: "Bildiriminiz ilgili birime iletilir ve adınız
  gösterilmeden haritada yer alır. Durumunu İşlemlerim ekranından takip edebilirsiniz."
- Gönderilirken "Gönderiliyor…". Başarıda pencere: "Bildiriminiz alındı", "Tamam" ve "İşlemlerime Git". Hata olursa form
  olduğu gibi kalır.

previous verilirse ("Sorun devam ediyorsa bildir"): iki adım. Adres, konum ve kategori önceki kayıttan gelir, not "Sorun
devam ediyor." ile başlar, üstte "Önceki çözülmüş bildirim" kartı görünür; previousReportTitle yazılır.
previous verilince adımlar "Fotoğraf & Konum" ve "Onay"dır; kategori adımı ve benzer kayıt araması atlanır. Adres, konum ve
kategori önceki bildirimden gelir, not "Sorun devam ediyor." ile başlar. Benzer kayıt araması yalnızca kategori adımından
Onay'a geçerken yapılır; okunamazsa sessizce geçilir. Bütün eksik alan ve hata açıklamaları SnackBar ile gösterilir.
Benzer bildirim penceresi: "Yine de Yeni Bildirim Oluştur" 3. adıma geçer; "Vazgeç" (kendi kaydı ya da destek yetkisi kapalı) bildirim
ekranını kapatır; dışına dokununca pencere kapanır, 2. adımda kalınır. Destek verilemezse açıklaması yazılır, ekran açık kalır.
Gönderim sonrası pencerede "Tamam" ya da dışına dokunma: Navigator.canPop() ise bildirim ekranı kapanır, değilse açık kalır.

Kategori simgeleri tam adlarıyla: construction_outlined, lightbulb_outline_rounded, delete_outline_rounded, water_drop_outlined,
park_outlined, pets_outlined, report_problem_outlined. Kategoriler gelene kadar "Kategoriler yükleniyor…".
Not alanı ipucu "Sorunu kısaca anlatın."; adres ipucu "Mahalle, sokak ya da yakındaki bir yer". Benzer kayıt özetinde "{n} kişi
destekliyor"; pencere card zeminli, 24 yarıçap, üstte 0xFFFBF0DA daire içinde simge. Başarı penceresi: yeşil check_rounded
32, "Bildiriminiz ilgili birime iletildi. Durumunu İşlemlerim ekranından takip edebilirsiniz." Diğer simgeler: geri
arrow_back_rounded, galeri photo_library_outlined, not notes_rounded, önceki kayıt history_rounded.
Oturum kapandıysa "Oturumunuz kapanmış. Lütfen yeniden giriş yapın." Eklenen görselin ekran okuyucu adı "Eklediğiniz fotoğraf".
Diğer simgeler: çek photo_camera_rounded, seçilen kategori check_circle (22), kategori category_outlined; benzer kayıt
penceresinde campaign_outlined 30, 0xFFB07A00.
Adım başlıkları 21/w800, adım çizgisi yazıları 11.5 (etkin adım w800). Kategori kutusunda simge 23, örnekler 11.5 muted. Benzer
kayıt özetinde destek sayısı 11.5 muted.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/infrastructure_report.dart
- InfrastructureReportScreen({Report? previous}) → Arıza bildirimi: fotoğraf ve konum, kategori, onay adımları.
lib/widgets/report_category_icon.dart
- IconData reportCategoryIcon(String categoryId) → Kategori simgesi.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/09-infrastructure-report.md](../screens/09-infrastructure-report.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-9.1** Fotoğraf en çok 300 KB'a iner, çekim yeri bilgisi silinir.
- **AC-9.2** Konum izni yoksa yer haritadan seçilir.
- **AC-9.3** Fotoğraf alınamazsa ya da gönderim başarısızsa neden yazılır, form korunur.
- **AC-9.4** 150 metre içindeki benzer bildirim önerilir; desteklenince yeni kayıt açılmaz.
- **AC-9.5** Gönderilen bildirim İşlemlerim'de "Açık" süzgecinde sayılır.
- **AC-9.6** Bildirim, fotoğraf ve ilk işlem kaydı birlikte yazılır; biri yazılamazsa hiçbiri yazılmaz.
- **AC-9.7** "Sorun devam ediyor" yeni bildirimi önceki kaydın bilgileriyle açar.

## Kapsam Dışı

Video ekleme, birden çok fotoğraf, bildirimi gönderdikten sonra düzenleme.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-9.1 | `lib/services/photo_service.dart`, `lib/widgets/photo_source_sheet.dart` |
| P-9.2 | `lib/repositories/report_repository.dart`, `lib/repositories/report_photo_repository.dart` |
| P-9.3 | `lib/screens/citizen/location_picker_screen.dart` |
| P-9.4 | `lib/screens/citizen/infrastructure_report.dart`, `lib/widgets/report_category_icon.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/citizen_requests_test.dart`

- AC-9.2 Konum izni yoksa yer haritadan seçilir
- AC-9.3 Fotoğraf alınamazsa nedeni yazılır, form açık kalır
- AC-9.3 Gönderilemeyen bildirim formda kalır ve yeniden gönderilir
- AC-9.4 Yakındaki bildirim desteklenince yeni kayıt açılmaz
- AC-9.5 Gönderilen bildirimden İşlemlerim açılır ve Açık sayılır

`test/device_services_test.dart`

- AC-9.1 Fotoğraf küçültme: Büyük fotoğraf 300 KB altına iner ve oranı korunur
- AC-9.1 Fotoğraf küçültme: Fotoğraftaki konum bilgisi silinir
- AC-9.1 Fotoğraf küçültme: Fotoğraf olmayan dosya kabul edilmez
- AC-9.1 Fotoğraf küçültme: Profil fotoğrafı seçilen kareden kesilir ve küçülür
- AC-9.1 Fotoğraf küçültme: Çok ayrıntılı profil fotoğrafı kuralların sınırını aşmaz

`test/widget_test.dart`

- AC-9.4 Yakındaki benzer kayıt uyarısından sonra bildirim gönderilir
- AC-9.5 Ana sayfadan bildirim oluşturup İşlemlerim içinde görür
- AC-9.7 Devam eden sorun önceki bildirim bilgileriyle açılır
