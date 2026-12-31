# 14 – Cenaze Hizmetleri

**Amaç:** Vatandaşın yakınının vefatını onay beklemeden duyurmasını, programı ve mezar yerini sonradan eklemesini, herkesin duyurulara ve mezar yerlerine ulaşmasını sağlamak.

**Bağlam:** P-3.3 modelleri, P-4.5 kuralları, P-9.3 konum seçme ekranı, P-6.8 giriş kapısı. Gereksinimler: FR-6.1 – FR-6.7, BR-6. Ekranlarda "duyuru" sözcüğü kullanılır.

## Promptlar

### P-14.1 – Depolar

```text
// lib/repositories/cemetery_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/cemetery.dart
// Mezarlıklar (`cemeteries`) ve mezar kayıtları (`graves`); herkese açıktır. Yeni mezar kaydını, vefatı
// bildiren yakını [DeathNoticeRepository] ile ekler.
abstract class CemeteryRepository {
  static CemeteryRepository instance = FirestoreCemeteryRepository();
  // Aramanın başlaması için gereken en az harf sayısı.
  static const minQueryLength = 2;
  // Bir aramada getirilen en fazla kayıt.
  static const resultLimit = 50;
  // Mezarlıklar, ada göre.
  Future<List<Cemetery>> fetchCemeteries();
  // Adında [query] sözcükleriyle başlayan sözcükler geçen kayıtlar, ada göre. Türkçe harf ve büyük/küçük harf
  // farkı aranmaz.
  Future<List<Grave>> searchGraves(String query, {String? cemeteryId});
}
// Aramadaki sözcükler: sadeleştirilmiş ve en az iki harfli.
List<String> graveSearchWords(String query);
// Aranan her sözcük, addaki bir sözcüğün başında geçiyor mu?
bool graveNameMatches(String name, List<String> words);

// lib/repositories/death_notice_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/death_notice.dart
// Vefat bildirimleri (`death_notices`) ve onlardan kaydedilen mezar yerleri (`graves`). Bildirim, gönderildiği
// anda herkese açık cenaze duyurusudur; programını ve mezar yerini yalnızca bildiren vatandaş ekler. Yanlış ya
// da uygunsuz duyuruyu Sistem Yöneticisi de kaldırabilir.
abstract class DeathNoticeRepository {
  static DeathNoticeRepository instance = FirestoreDeathNoticeRepository();
  // [since] sonrasındaki duyurular: töreni, programı belli değilse bildirildiği gün sayılır.
  Stream<List<DeathNotice>> watchRecent({required DateTime since});
  // Vatandaşın kendi bildirimleri, yeniden eskiye.
  Stream<List<DeathNotice>> watchOwned(String ownerId);
  // Tek bildirim; kaldırılmışsa `null`.
  Stream<DeathNotice?> watchOne(String id);
  // Bildirimi duyuru olarak yayımlar ve kimliğini döner.
  Future<String> create(DeathNoticeDraft draft, {required String ownerId});
  // Cenaze programını ekler ya da değiştirir; duyuru da yenilenir. Mezar yeri kaydedildikten sonra yapılamaz.
  Future<void> savePlan(String id, FuneralPlan plan, { required String condolence});
  // Mezarın haritadaki yerini kaydeder ya da düzeltir; kayıt "Mezar Yeri Bul" ekranında adla aranabilir.
  Future<void> saveGrave(String id, LatLng location);
  // Duyuruyu ve varsa mezar kaydını kaldırır.
  Future<void> remove(String id);
}

- searchGraves: en uzun arama sözcüğü (en çok 15 harf) searchKeys içinde arrayContains ile, istenirse cemeteryId ile
  aranır; diğer sözcükler telefonda graveNameMatches ile süzülür; ada göre sıralanır.
- watchRecent: listedAt ≥ since, azalan, limit 100; createdAt azalan sırada döner.
- savePlan ve saveGrave belgeyi işlem içinde yeniden okur. Redler: "Bildirim bulunamadı.", "Mezar yeri kaydedilen
  cenazenin programı değiştirilemez.", "Önce cenaze programını ekleyin.", "Mezar yeri cenaze gününden önce
  kaydedilemez.", "Seçtiğiniz yer {mezarlık} dışında görünüyor."
- saveGrave aynı işlemde graves/{duyuru kimliği} belgesini searchPrefixes(ad) ile yazar; remove ikisini birlikte siler.

death_notices alanları plan için ceremonyAt, cemeteryLocation ve her değişiklikte updatedAt'i de içerir (P-4.1).
```

### P-14.2 – Cenaze Hizmetleri ekranı ve ortak bileşenler

```text
lib/screens/funeral/funeral_widgets.dart:
- callFuneralHotline(context): AppBrand.funeralHotline numarasını "Cenaze Hizmetleri Hattı" adıyla arar.
- FuneralHotlineCard: primaryDark zemin, 18 yarıçap; "Cenaze Hizmetleri Hattı" 14.5/w800 beyaz, "Nakil aracı, taziye
  çadırı, masa ve sandalye için arayın." 12; sağda beyaz düğmede call simgesi ve numara 15/w800.
- FuneralOutlinedButton (44 yükseklik, StadiumBorder, cardBorder kenar, 18 simge).
- FuneralPlanPanel(plan, onEdit, showMap): "Cenaze Programı" + "Düzenle"; satırlar "Gün ve saat", "Cenaze namazı", "Defin
  yeri"; harita (140) ve "Mezarlığa Yol Tarifi".
- GravePlacePanel(location, cemetery, onEdit): "Mezar Yeri" + "Düzelt", "Mezarlık", harita ve "Mezara Yol Tarifi".

lib/screens/funeral/funeral_services.dart – FuneralServicesScreen, başlık "Cenaze Hizmetleri". Sırasıyla:
1. FuneralHotlineCard
2. "Vefatı eşe dosta duyurun; cenaze namazı, defin ve mezar yeri bilgilerine buradan ulaşın."
3. ServiceCard "Vefat Bildir" (volunteer_activism_outlined, "Yakınınızın cenaze duyurusunu ve cenaze programını
   yayımlayın.", misafirde "Giriş gerekir" etiketi; createRequests yetkisi ister)
4. ServiceCard "Cenaze Duyuruları" (feed_outlined, "Cenaze namazı vakitleri, defin yerleri ve taziye adresleri.")
5. ServiceCard "Mezar Yeri Bul" (travel_explore, "Yakınınızın mezar yerini bulun, yol tarifi alın.")
6. En altta OwnNotices (P-14.4). Duyurusu yoksa ya da misafirse "Vefat bildirimi nasıl ilerler?" kartı, numaralı üç
   adım: "Vefatı bildirin; duyuru, yakınlarınız görsün diye hemen yayımlanır." / "Namazın saati ve yeri henüz belli
   değilse, belli olunca bu ekrandan duyurunuzu açıp eklersiniz." / "Cenaze günü ya da sonrasında aynı duyurudan mezar
   yerini haritada işaretlersiniz; Mezar Yeri Bul ekranında görünür."

FuneralPanelTitle(title, action): panel başlığı ve sağda edit_outlined düğmesi. Hat kartının açıklaması 12, beyaz (0xDDFFFFFF).
Simgeler: gün ve saat schedule_rounded, cenaze namazı mosque_outlined, defin yeri landscape_outlined, taziye home_outlined,
yol tarifi directions_outlined.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/funeral/funeral_services.dart
- FuneralServicesScreen() → Cenaze hizmetlerinin giriş ekranı: vefat bildirimi, cenaze duyuruları ve mezar yeri.
lib/screens/funeral/funeral_widgets.dart
- const funeralTeal = AppBrand.primaryDark → Cenaze ekranlarında ortak kullanılan parçalar.
- Future<void> callFuneralHotline(BuildContext context)
- FuneralOutlinedButton({required IconData icon, required String label, required VoidCallback? onPressed, Color color
  = funeralTeal}) → Cenaze kartlarındaki ince çerçeveli düğme (yol tarifi, paylaşma, harita).
- FuneralHotlineCard() → Yalnızca telefonla verilen hizmetler ve hattı arama düğmesi.
- FuneralPlanPanel({required FuneralPlan plan, VoidCallback? onEdit, bool showMap = true}) → Cenaze programı: gün ve
  saat, namaz, defin yeri ve mezarlığın haritadaki konumu.
        onEdit: Verilirse başlığın yanında "Düzenle" düğmesi görünür.
- GravePlacePanel({required LatLng location, required Cemetery cemetery, required VoidCallback? onEdit}) → Mezarın
  haritada işaretlenen yeri ve yol tarifi.
        onEdit: Yanlış işaretlenen yeri düzeltme.
- FuneralPanelTitle(String text, {String action = '', VoidCallback? onAction}) → Panel başlığı; onAction verilirse
  sağında küçük bir düğme bulunur.
```

### P-14.3 – Vefat Bildir ve program

```text
lib/screens/funeral/funeral_plan_fields.dart:
- FuneralPlanController({FuneralPlan? initial, DateTime? reportedAt}): gün, saat, vakit, cami (final TextEditingController
  mosque; kırpılınca 2 harften kısaysa hata), mezarlık; loadCemeteries() (FuneralPlanFields açılınca çağırır);
  validate() hataları gösterir ve eksiksizse FuneralPlan döndürür. Duyuru yeni yazılırken geçmiş saat kabul edilmez;
  sonradan eklerken bildirim gününden başlayarak geçmiş gün seçilebilir; en çok 30 gün ilerisi.
- FuneralPlanFields: "Cenaze namazı" başlığı, "Gün seçin" / "Saat seçin" kutuları (saat 13.00'ten başlar), vakit
  etiketleri (funeralPrayers sırasıyla Sabah, Öğle, Cuma, İkindi, Akşam, Yatsı), "Cami *" (en çok 120), "Defin yeri" –
  mezarlıklar tek seçimli kartlar.
- Uyarılar: "Gün ve saati seçin.", "Geçmiş bir saat seçtiniz.", "Namaz vaktini seçin.", "Cami adını girin.", "Mezarlığı
  seçin."; "Mezarlıklar yükleniyor…".
- CondolenceField: "Taziye adresi (isteğe bağlı)", ipucu "Mahalle, sokak ve bina no", en çok 200.

lib/screens/funeral/death_notice_form.dart – DeathNoticeFormScreen, başlık "Vefat Bildir", iki adım: "Bilgiler",
"Önizleme". En çok 560 genişlik.
1. "Vefat Eden Kişi" / "Başınız sağ olsun. Bilgiler, yakınlarınızın göreceği cenaze duyurusunda yer alır."; "Vefat
   edenin adı soyadı *" (en çok 80; "Ad ve soyadı girin."); "Namazın saati ve yeri belli mi? *" → "Belli" / "Henüz
   değil" ("Lütfen bir seçim yapın."). Belli ise program alanları açılır; değilse "Duyuru şimdi yayımlanır. Namazın saati
   ve yeri belli olunca duyurunuzu açıp programı siz eklersiniz." Taziye adresi. "Devam Et"; eksikse "Eksik bilgileri
   tamamlayın."
2. "Duyurunuz böyle görünecek" / "Bilgileri kontrol edin; düzeltmek için geri dönebilirsiniz."; NoticeCard önizlemesi;
   notlar "Duyuru hemen yayımlanır ve Cenaze Duyuruları ekranında herkese açık olur.", "Adınız ve telefonunuz duyuruda
   görünmez.", "Program belli olunca duyuruya siz eklersiniz." ya da "Defin sonrası mezar yerini haritada siz
   işaretlersiniz."; "Duyuruyu Yayımla".
Başarı penceresi: "Duyurunuz yayımlandı"; "Duyuruyu yakınlarınızla paylaşabilirsiniz. Defin sonrası Cenaze Hizmetleri
ekranından duyurunuzu açıp mezar yerini haritada işaretleyin." ya da "Namazın saati ve yeri belli olunca Cenaze Hizmetleri
ekranından duyurunuzu açıp programı ekleyin."; "Tamam" / "Duyurumu Aç".

lib/screens/funeral/death_notice_plan.dart – DeathNoticePlanScreen(notice), başlık "Programı Ekle" ya da "Programı
Düzenle"; "Kaydettiğinizde cenaze duyurusu hemen yenilenir."; önceki bilgiler dolu gelir; "Kaydet"; eksikse "Programdaki
eksik bilgileri tamamlayın."; başarıda "Cenaze programı duyurunuza eklendi."
"Ad ve soyadı girin." ad kırpıldıktan sonra 2 harften kısaysa yazılır. Uyarı ve sonuçlar SnackBar ile gösterilir.

Form parçaları: FuneralFieldLabel 14/w700 ink, altında 8 boşluk; FuneralFieldError 0xFFB3261E, 12; FuneralPickerTile(icon,
text, filled, onTap) gün ve saat seçimini açan kutu; funeralInputDecoration ortak alan görünümü. Simgeler: geri
arrow_back_rounded, saat schedule_rounded, cami mosque_outlined, seçilmemiş mezarlık radio_button_unchecked_rounded, onay
bilgileri public_rounded ve update_rounded, başarı check_rounded.
Diğer simgeler: gün event_outlined, seçili mezarlık check_circle, konum location_on_outlined.
Adım başlıkları 21/w800, adım yazıları 11.5, alt düğme 54 yükseklik. Program ekranının üstünde vefat edenin adı 21/w800.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/funeral/death_notice_form.dart
- DeathNoticeFormScreen() → Vefat bildirimi: kişinin adı ve cenaze programı girilir, duyuru önizlenip yayımlanır.
lib/screens/funeral/funeral_plan_fields.dart
- FuneralPlanController({FuneralPlan? initial, DateTime? reportedAt}) · ChangeNotifier → Cenaze programı alanlarının
  bilgileri.
        initial: Daha önce kaydedilen program.
        reportedAt: Programı sonradan eklenen duyurunun bildirildiği tarih.
        DateTime? get day
        TimeOfDay? get time
        String? get prayer
        String? get cemeteryId
        List<Cemetery>? get cemeteries
        String? get loadError
        bool get showErrors
        set day(DateTime? value)
        set time(TimeOfDay? value)
        set prayer(String? value)
        set cemeteryId(String? value)
        Future<void> loadCemeteries() async
        String? get timeError
        String? get mosqueError
        FuneralPlan? validate()
        FuneralPlan? get value
- FuneralPlanFields({required FuneralPlanController controller}) → Programın alanları: gün, saat, namaz vakti, cami ve
  mezarlık.
- InputDecoration funeralInputDecoration(String label, {String? hint})
- CondolenceField({required TextEditingController controller}) → Taziye adresi; isteğe bağlıdır ve duyuruda görünür.
- FuneralFieldLabel(String text) → Alan grubunun başlığı.
- FuneralFieldError(String? message) → Alanın altındaki uyarı; message `null` ise yer kaplamaz.
- FuneralPickerTile({required IconData icon, required String text, required bool filled, required VoidCallback onTap})
  → Gün ve saat seçimini açan kutu.
lib/screens/funeral/death_notice_plan.dart
- DeathNoticePlanScreen({required DeathNotice notice}) → Yayımlanan duyuruya cenaze programını ekleme ya da programı
  değiştirme.
```

### P-14.4 – Cenaze Duyuruları ve duyuru ayrıntısı

```text
lib/screens/funeral/notice_card.dart – NoticeCard(notice, now, preview, manage, onRemove, onUpdate):
- Program yoksa turuncu "Program bekleniyor" etiketi, ad 18/w800, "{uzun tarih} günü bildirildi" ve "Cenaze programı
  henüz belli değil. Belli olunca bu duyuruda yazacak."; varsa tarih-saat ve sağda gün etiketi (nearDay), "Cenaze
  namazı", "Defin yeri", "Taziye", mezar yeri işaretliyse "Haritada işaretlendi".
- Kendi duyurusunda tam genişlikte "Güncelle"; altta "Yol Tarifi" (mezar yeri varsa "Mezara Yol Tarifi") ve "Paylaş".
  manage kipinde yalnızca kırmızı "Duyuruyu Kaldır".
- shareNotice: "Cenaze duyurusu: {ad}", "Cenaze namazı: {tarih}, {vakit} · {cami}", "Defin yeri: {mezarlık}", "Taziye:
  {adres}" satırları; program yoksa "Cenaze programı henüz belli değil."; paylaşılamazsa "Duyuru metni panoya
  kopyalandı."
- confirmNoticeRemoval: "Duyuru kaldırılsın mı?", "{ad} için yayımlanan duyuru herkesten kalkar. Bu işlem geri
  alınamaz." (mezar kaydı varsa "… duyuru ve mezar yeri kaydı silinir. …"), "Vazgeç" / "Kaldır".

lib/screens/funeral/death_notices_screen.dart – DeathNoticesScreen({bool manage = false}), başlık "Cenaze Duyuruları".
- Arama "İsim, cami veya mezarlık ara"; süzgeç Tümü, Bugün, Yarın, Son 7 gün (manage'da "Geçmiş", son bir yıl).
- Sıra: yaklaşan törenler (yakından uzağa), programı bekleyenler, geçmişler (yeniden eskiye).
- Boş: "Yayında cenaze duyurusu yok" / "Son bir haftaya ve önümüzdeki günlere ait duyuru bulunmuyor."; süzgeçte
  "Duyuru bulunamadı" / "Seçtiğiniz tarihte veya aramanıza uygun cenaze duyurusu yok."
- Altta: "Duyuruları vefat edenlerin yakınları yayımlar; program değişirse duyuru da yenilenir."; manage'da
  "Kaldırılan duyuru geri getirilemez; varsa mezar yeri kaydı da silinir. Duyuruyu yayımlayana bildirim gitmez."

lib/screens/funeral/death_notice_detail.dart – DeathNoticeDetailScreen({noticeId, initial}), canlı izlenir. Yüklenirken
"Duyuru yükleniyor…". Görünüm, duyurunun ownerId'si oturumdaki kişiyle aynı mı diye ikiye ayrılır.
Bildiren kişiye (başlık "Vefat Bildirimi"):
- Durum etiketi, ad 23/w800, "Duyuru, Cenaze Duyuruları ekranında herkese açık."; mezar yeri ve program panelleri; program
  yoksa "Henüz belli değil. Namazın saati ve yeri kesinleşince ekleyin; duyurunuz hemen yenilenir."; taziye adresi.
- "Süreç Takibi": "Duyuru Yayımlandı" → "Cenaze Programı" ("Belli olunca siz ekleyeceksiniz.") → "Mezar Yeri" ("Program
  eklendikten sonra, cenaze günü işaretlersiniz." / "Cenaze gününden itibaren haritada siz işaretlersiniz." / "Haritada
  işaretlendi, Mezar Yeri Bul ekranında aranabilir.").
- Altta sıradaki iş: "Programı Ekle" ya da cenaze gününden itibaren "Mezar Yerini Kaydet"; gün gelmediyse "Mezar yerini
  işaretleme {gün} günü burada açılır."; yanında "Paylaş". En altta "Duyuruyu Kaldır".
- Mezar yeri LocationPickerScreen ile seçilir: başlık "Mezar Yerini İşaretleyin", ipucu "Mezarın başındaysanız konum
  düğmesine dokunun; değilseniz haritayı kaydırıp iğneyi mezarın üzerine getirin.", düğme "Mezar Yerini Kaydet",
  yakınlık 18, adres aranmaz, check: cemetery.graveProblem. Sonuç "Mezar yeri kaydedildi."
Başkasına ve misafire (başlık "Cenaze Duyurusu") ekran salt okunurdur: durum etiketi, ad, "Bu duyuruyu vefat edenin
yakınları yayımladı.", mezar yeri, program ve taziye panelleri, altta yalnızca "Duyuruyu Paylaş". "Programı Ekle",
"Düzenle", "Mezar Yerini Kaydet", "Düzelt", "Süreç Takibi" ve "Duyuruyu Kaldır" görünmez. Program yoksa "Henüz belli
değil. Belli olunca burada yazacak."

lib/screens/funeral/own_notices.dart – OwnNotices(ownerId, placeholder): "Bildirdiğim Vefatlar" ve üçten çoksa "Tümü
({n})" (İşlemlerim'in ikinci sekmesi). En çok üç kart, mezar yeri kaydedilmemişler önce. Alt yazı sıradaki iştir: "Belli
olunca cenaze programını ekleyin." / "Mezar yerini {gün} gününden itibaren işaretlersiniz." / "Mezar yerini haritada
işaretleyin." / "Mezar yeri haritada işaretli."
Cenaze Duyuruları sırası: bugünkü ve sonraki törenler (yakından uzağa), programı beklenenler, geçmişteki törenler (yeniden
eskiye). "Son 7 gün" süzgeci yalnızca töreni bugünden önce olanları gösterir; yönetim görünümünde (manage) son 365 gün
okunur ve süzgeç "Geçmiş" adını alır. Arama ad, cami, mezarlık ve taziye metninde yapılır. "Güncelle" yalnızca kendi
duyurusunda (ownerId oturumdaki kişi) görünür ve DeathNoticeDetailScreen'i açar. Başkası bu ekrana ana sayfadaki cenaze durumunun "Duyuruyu Aç" düğmesiyle (P-7.3)
gelir ve salt okunur hâlini görür.
Program ekleme ve düzenleme, mezar işaretleme ve düzeltme, duyuruyu kaldırma: hepsi önce requireSignIn(SignInReason.funeral,
createRequests) denetiminden geçer; kaldırmada ardından onay penceresi açılır. Yönetim
görünümünde (manage) requireSignIn çağrılmaz, yalnızca onay penceresi açılır. Vefat Bildir formunda ayrıca yetki denetimi yoktur;
form zaten bu denetimle açılır.
Paylaşılan metin: "Cenaze duyurusu: {ad}" / "Cenaze namazı: {dateAndTime}, {prayerText}" / "Defin yeri: {mezarlık}" (programsızda
"Cenaze programı henüz belli değil.") / varsa "Taziye: {adres}"; panoya kopyalanırsa "Duyuru metni panoya kopyalandı."
Mezar işaretleme LocationPickerScreen'i zoom 18, showAddress false ve check: cemetery.graveProblem ile açar.
shareText çağrısında subject 'Cenaze duyurusu' verilir.

Yüklenirken "Duyurular yükleniyor…" / "Bildiriminiz yükleniyor…". Liste boşken "Son bir yıla ve önümüzdeki günlere ait duyuru
bulunmuyor." Ayrıntı bulunamazsa "Bildirim bulunamadı" / "Bu duyuru kaldırılmış olabilir." Paylaşma "Duyuruyu Paylaş".
Kaldırma penceresi: "{ad} için yayımlanan duyuru ve mezar yeri kaydı silinir. Bu işlem geri alınamaz."; sonuç "Cenaze
duyurusu kaldırıldı."
Simgeler: programı ekle event_available_outlined, mezar yeri add_location_alt_outlined (günü gelmediyse
lock_clock_outlined ve "Mezar yerini işaretleme {uzun tarih} günü burada açılır."), paylaş share_outlined, güncelle edit_outlined, kaldır delete_outline_rounded, kendi duyurusu
edit_calendar_outlined, bulunamadı search_off_rounded.
Süreç noktaları (12 yarıçap) check ve circle; mezar yeri satırı location_on_outlined "Haritada işaretlendi"; "Program
bekleniyor" etiketi 0xFFB07A00.
Etiketler 11.5/w700, rengin %12'si zemin, 20 yarıçap. Süreç çizgisinin sol sütunu 26 genişliktedir.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/funeral/death_notices_screen.dart
- DeathNoticesScreen({bool manage = false}) → Yakınlarının yayımladığı cenaze duyuruları: bugünkü ve yaklaşan
  törenler, programı beklenenler ve son bir hafta.
        manage: Sistem Yöneticisinin görünümü: son bir yılın duyuruları listelenir ve yanlış ya da uygunsuz olan
      kaldırılır.
lib/screens/funeral/death_notice_detail.dart
- DeathNoticeDetailScreen({required String noticeId, DeathNotice? initial}) → Cenaze duyurusunun ayrıntısı.
        initial: Açan ekranda bulunan kayıt; güncel hali gelene kadar gösterilir.
lib/screens/funeral/notice_card.dart
- const noticesTitle = 'Cenaze Duyuruları' → Cenaze duyurularının listelendiği ekranın adı.
- Future<void> shareNotice(BuildContext context, DeathNoticeDraft notice) → Duyuruyu metin olarak paylaşır; paylaşım
  açılamazsa panoya kopyalar.
- Future<bool> confirmNoticeRemoval(BuildContext context, DeathNotice notice) → Bildirenin ve Sistem Yöneticisinin
  duyuruyu kaldırmadan önceki onayı.
- const noticeRemoveColor = Color(0xFFB3261E)
- NoticeCard(DeathNoticeDraft notice, {required DateTime now, bool preview = false, bool manage = false, VoidCallback?
  onRemove, VoidCallback? onUpdate}) → Cenaze duyurusu kartı.
        preview: Önizlemede yol tarifi ve paylaşma düğmeleri gösterilmez.
        manage: Sistem Yöneticisinin listesinde yol tarifi ve paylaşma yerine "Duyuruyu Kaldır" düğmesi bulunur;
      onRemove boşken düğme kapalıdır.
        onUpdate: Verilirse duyuru bu kişinindir; programı ve mezar yerini eklemek için "Güncelle" düğmesi bulunur.
lib/screens/funeral/own_notices.dart
- OwnNotices({required String ownerId, required Widget placeholder}) → Vatandaşın kendi cenaze duyuruları.
        placeholder: Henüz duyurusu olmayan vatandaşa gösterilen bölüm.
```

### P-14.5 – Mezar Yeri Bul

```text
lib/screens/funeral/grave_search_screen.dart – GraveSearchScreen, başlık "Mezar Yeri Bul".
- "Ad soyad ile arayın"; en az iki harf; yazma durduktan 400 ms sonra tek sorgu; önceki sorgunun geç gelen yanıtı
  yok sayılır. Yazmaya başlayınca eski sonuçlar silinir, "Kayıtlar aranıyor…" görünür. Mezarlık etiketleri ("Tümü" ile);
  seçince beklemeden aranır. Mezarlıklar okunamazsa etiketler çıkmaz, arama çalışır.
- Aramadan önce "Aradığınız kişinin adını yazın" / "Ad ve soyadın ilk harflerini yazmanız yeterli. Mezarlık seçerek
  sonuçları daraltabilirsiniz." ve yol tarifli "Mezarlıklar" listesi.
- Sonuç: "{n} kayıt bulundu" (50'de "İlk 50 kayıt gösteriliyor; soyadı da yazarak daraltın."). Kart: ad 17/w800, "Defin
  tarihi: {tarih}", mezarlık, "Haritada Göster" / "Haritayı Gizle", "Yol Tarifi"; tek sonuçta harita açık gelir.
- "Kayıtlar aranıyor…"; "Kayıt bulunamadı" / "Yazımı kontrol edin ya da bilgi almak için Cenaze Hizmetleri Hattı’nı
  arayın." ve "Hattı Ara".
Kart, showMap (sonuç sayısı 1) ile kurulur; arama daralıp aynı kart tek sonuç kaldığında da harita kendiliğinden açılır
(didUpdateWidget). Aynı kayıt aynı anahtarla (kimlik) kalır.

Simgeler: arama search_rounded, "Hattı Ara" call_outlined, yol tarifi directions_outlined (ekran okuyucuda "{ad} için yol
tarifi"), sonuç yok search_off_rounded.
Sonuç kartında location_on_outlined; "Haritada Göster" map_outlined, açıkken "Haritayı Gizle" map.
Açılan harita önizlemesi 160 yüksekliktedir.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/funeral/grave_search_screen.dart
- GraveSearchScreen() → İsimle mezar yeri arama.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/14-funeral-services.md](../screens/14-funeral-services.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-14.1** Ekran üç hizmeti ve telefonla verilen hizmetleri gösterir; bildirim için giriş gerekir.
- **AC-14.2** Bildirim onay beklemeden yayımlanır; program belli değilken de yayımlanabilir.
- **AC-14.3** Duyurular yaklaşana göre sıralanır, güne ve aramaya göre süzülür, paylaşılır.
- **AC-14.4** Programı ve mezar yerini yalnızca bildiren kişi ekler; başkası duyuruyu açınca yalnızca okur ve paylaşır; duyuru mezar kaydıyla birlikte kaldırılır.
- **AC-14.5** Mezar yeri cenaze gününden itibaren ve mezarlığın 3 km çevresinde kaydedilir.
- **AC-14.6** Mezar adla ve mezarlıkla aranır, haritada gösterilir.
- **AC-14.7** Vatandaş sıradaki işini Cenaze Hizmetleri ekranında görür.
- **AC-14.8** Ekranlar küçük ekranda ve büyük yazıda taşmaz.

## Kapsam Dışı

Araç, çadır, masa ve sandalye talebi formu (telefonla verilir), ölüm belgesi yükleme, duyuru onayı.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-14.1 | `lib/repositories/cemetery_repository.dart`, `lib/repositories/death_notice_repository.dart` |
| P-14.2 | `lib/screens/funeral/funeral_services.dart`, `lib/screens/funeral/funeral_widgets.dart` |
| P-14.3 | `lib/screens/funeral/death_notice_form.dart`, `lib/screens/funeral/funeral_plan_fields.dart`, `lib/screens/funeral/death_notice_plan.dart` |
| P-14.4 | `lib/screens/funeral/death_notices_screen.dart`, `lib/screens/funeral/death_notice_detail.dart`, `lib/screens/funeral/notice_card.dart`, `lib/screens/funeral/own_notices.dart` |
| P-14.5 | `lib/screens/funeral/grave_search_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/death_notice_test.dart`

- AC-14.2 Vefat Bildir: program belliyse önizlenir ve duyuru hemen yayımlanır
- AC-14.2 Vefat Bildir: program belli değilken de yayımlanır
- AC-14.2 Vefat Bildir: ad boşsa, alan ekran dışında kalsa da ilerlenmez
- AC-14.4 Vatandaşın duyurusu: program belli olunca vatandaş tarafından eklenir
- AC-14.4 Vatandaşın duyurusu: program değiştirilirken önceki bilgiler dolu gelir
- AC-14.4 Vatandaşın duyurusu: geçen günün programı sonradan kaydedilebilir
- AC-14.4 Vatandaşın duyurusu: mezar yeri haritada işaretlenir ve aranabilir
- AC-14.4 Vatandaşın duyurusu: mezar yeri cenaze gününden önce kaydedilemez
- AC-14.4 Vatandaşın duyurusu: onaylanınca mezar kaydıyla birlikte kaldırılır
- AC-14.4 Vatandaşın duyurusu: okunamazsa hata ve tekrar deneme çıkar
- AC-14.4 Vatandaşın duyurusu: mezarlıklar yüklenemezse tekrar denenir
- AC-14.4 Vatandaşın duyurusu: $who duyuruyu yalnızca okur ve paylaşır
- AC-14.5 Mezar yeri cenaze gününden itibaren ve mezarlıkta kaydedilir
- AC-14.7 Bildirdiğim Vefatlar: Cenaze Hizmetleri ekranından açılıp program eklenir
- AC-14.7 Bildirdiğim Vefatlar: eklenecek bilgisi olanlar önce, en fazla üç duyuru görünür
- AC-14.7 Bildirdiğim Vefatlar: duyurusu olmayan ve misafir görmez, okunamazsa hata çıkar
- AC-14.7 Bildirdiğim Vefatlar: Cenaze Duyuruları listesinde yalnızca kendi duyurusu güncellenir
- AC-14.8 Ekranlar küçük ekranda ve büyük yazıda taşmaz

`test/funeral_services_test.dart`

- AC-14.1 Cenaze ekranı üç hizmeti ve telefonla verilenleri gösterir
- AC-14.1 Misafir vefat bildirmek için giriş penceresini görür
- AC-14.3 Cenaze duyuruları: yaklaşan önce sıralanır, güne ve aramaya göre süzülür
- AC-14.3 Cenaze duyuruları: yol tarifi açılır, paylaşılamazsa kopyalandığı söylenir
- AC-14.3 Cenaze duyuruları: programı belli olmayan duyuru yalnızca paylaşılır
- AC-14.3 Cenaze duyuruları: mezar yeri işaretlenince yol tarifi mezara gider
- AC-14.3 Cenaze duyuruları: boşken ve okunamadığında bilgi verilir
- AC-14.6 Mezar yeri: isimle ve mezarlıkla aranır, haritada gösterilir
- AC-14.6 Mezar yeri: yazarken değil, yazma bitince tek sorgu gönderilir
- AC-14.6 Mezar yeri: arama yapılamazsa hata ve tekrar deneme çıkar
