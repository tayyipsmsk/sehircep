# 07 – Şehir Bilgileri

**Amaç:** Belediyenin yayımladığı içeriği (kısa süreli durumlar, haberler, görülecek yerler, tesisler, acil toplanma alanları) giriş istemeden göstermek.

**Bağlam:** P-2.x bileşenleri, P-3.5 modelleri. Gereksinimler: FR-8.3 – FR-8.7, BR-9. İçerik uygulamada yalnızca okunur.

## Promptlar

### P-7.1 – İçerik deposu

```text
// lib/repositories/city_content_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/city_content.dart, models/city_place.dart
// Belediyenin yayımladığı içerik: haberler (`news`), kısa süreli durumlar (`city_stories`), eczaneler
// (`pharmacies`) ve nöbet çizelgesi (`duty_pharmacies`), görülecek yerler ve tesisler (`city_places`) ve yardım
// soruları (`help_articles`). Giriş yapmadan okunur, uygulamadan değiştirilemez; içerik yenilenince ekran da
// yenilenir.
abstract class CityContentRepository {
  static CityContentRepository instance = FirestoreCityContentRepository();
  // Son haberler, yeniden eskiye.
  Stream<List<NewsItem>> watchNews({int limit = 50});
  // Son bir ayda paylaşılan kesintiler, yol çalışmaları ve acil toplanma yerleri, yeniden eskiye; süresi dolmuş
  // olanlar da gelir ([CityStory.isLive]).
  Stream<List<CityStory>> watchStories();
  // Şehirdeki eczaneler ve çalışma saatleri, belirlenen sırayla.
  Stream<List<Pharmacy>> watchPharmacies();
  // Haftalık eczane nöbet çizelgesi.
  Stream<List<DutyRoster>> watchDutyRosters();
  // Görülecek yerler ve belediye tesisleri, belirlenen sırayla.
  Stream<List<CityPlace>> watchPlaces();
  // Sık sorulan sorular, belirlenen sırayla.
  Stream<List<HelpArticle>> watchHelpArticles();
}
// Telefondaki kayıttan gelen boş liste (`unsure`) "içerik yok" anlamına gelmez: sunucunun cevabı beklenir,
// [patience] içinde gelmezse bağlantı hatası verilir. Diğer listeler hemen iletilir.
Stream<List<T>> confirmedLists<T>(Stream<({List<T> items, bool unsure})> events, { Duration patience = const
    Duration(seconds: 8)});

Sorgular:
- news: publishedAt azalan, limit 50. city_stories: publishedAt son 30 gün, azalan, limit 50.
- pharmacies, city_places, help_articles: order artan. duty_pharmacies: weekday artan.
Akışlar includeMetadataChanges ile dinlenir; belge yok ve sonuç önbellekten geliyorsa unsure = true.
confirmedLists: unsure boş liste iletilmez, 8 saniye beklenir; sunucu yanıtı gelmezse AppFailure(offlineMessage).

Eksik ya da bozuk belge listeye alınmaz: başlığı ya da konusu olmayan haber; kanalı, başlığı ya da yayım zamanı
olmayan durum (headline, publishedAt; channel yalnızca outage, power, roadwork, assembly olabilir); saati olmayan eczane; adı, türü ya da konumu olmayan yer; sorusu ya da yanıtı olmayan yardım maddesi.
Belgelerden okunan metinler kırpılır; yalnızca boşluktan oluşan metin boş sayılır. Yer bilgisi (ContentPlace) için name ve address metinleri zorunlu, konum ve telefon isteğe bağlıdır; name ya da address eksikse öğe atlanır;
details içinde label ya da value'su metin olmayan öğe de atlanır. Bütün konum alanları (location) GeoPoint'tir.
FirestoreCityContentRepository, belgeyi modele çeviren şu statik işlevleri testler için açık tutar (@visibleForTesting); eksik
belgede null döner: newsFrom(id, data), pharmacyFrom(id, data), rosterFrom(id, data), placeFrom(id, data).
newsFrom: title boşsa ya da category NewsCategory'de yoksa null; publishedAt yoksa şimdiki zaman. pharmacyFrom: yer bilgisi,
opensAt, closesAt ya da weekdays eksikse null. rosterFrom: weekday, startsAt ya da endsAt eksikse null. placeFrom: name, type ya
da location (GeoPoint) eksikse null.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/repositories/city_content_repository.dart (dışa aktarır: core/app_failure.dart, models/city_content.dart,
models/city_place.dart)
- Stream<List<T>> confirmedLists<T>(Stream<({List<T> items, bool unsure})> events, { Duration patience = const
  Duration(seconds: 8)}) → Telefondaki kayıttan gelen boş liste (`unsure`) "içerik yok" anlamına gelmez: sunucunun
  cevabı beklenir, patience içinde gelmezse bağlantı hatası verilir.
```

### P-7.2 – Şehir durumu ve görülen durumlar

```text
// lib/providers/city_status.dart
// Ana sayfadaki halkaların içeriği. Halka, gösterilecek durumu varken görünür: - Su ve elektrik kesintisi, yol
// çalışması ve acil toplanma yeri paylaşılınca görünür, süresi (genelde 1 gün) dolunca kalkar. - Nöbetçi
// eczaneler her gün mesai bitince görünür, sabah kalkar. - Yayındaki her cenaze duyurusu ayrı bir durumdur.
// Veriler ilk istendiğinde izlenmeye başlar; [dispose] izlemeyi bitirir.
class CityStatus extends ChangeNotifier {
  // Halkada şu an gösterilecek durumlar; henüz yüklenmediyse `null`.
  List<CityStory>? storiesOf(StoryChannel channel, DateTime now);
  // Yüklenemeyen halkanın hata açıklaması; önceden gelmiş veri varsa `null`.
  String? errorOf(StoryChannel channel);
  void retry(StoryChannel channel) => _sourceOf(channel).retry();
  // Yüklenemeyen bütün halkaları yeniden dener.
  void retryFailed();
  // Menüdeki bilgi sayfası boşken gösterilen açıklama.
  String emptyText(StoryChannel channel, DateTime now);
}

- outage, power, roadwork, assembly → city_stories belgeleri, isLive olanlar.
- pharmacy → bugünün ya da dün akşam başlayan nöbetin tek durumu: kimlik "nobetci-eczane", başlık "Nöbetçi
  eczaneler", açıklama "{longDate başlangıç} {saat} – {longDate bitiş} {saat}", places nöbetçi eczaneler,
  publishedAt nöbetin başlangıcı, expiresAt bitişi.
- notices → son 7 günün duyurularından currentNotices; her duyuru ayrı durumdur. Kimlik programsızken {id},
  programlıyken {id}-program (program eklenince yeniden görülmemiş sayılır). Başlık vefat edenin adı. Açıklama
  programlıysa "Yakınlarının yayımladığı cenaze duyurusu.", değilse "Cenaze programı henüz belli değil. Belli olunca
  burada yazacak." Ayrıntılar: programlıysa Tarih (dateAndTime), Cenaze
  Namazı (prayerText), Defin Yeri (mezarlık adı); taziye doluysa Taziye.
- Her halkada en çok 10 durum. city_stories durumları depodan gelen sırayla (yeniden eskiye) gösterilir.
- emptyText: eczane, nöbet saatinden önce "Nöbetçi eczaneler bugün saat {19.00} itibarıyla görünür.", çizelge yoksa
  "Nöbetçi eczane listesi henüz yayımlanmadı."; toplanma "Şu an bildirilen acil durum yok. Toplanma yerleri acil
  durumda burada ve ana sayfada görünür."; diğerleri "Şu an yayında durum yok."

// lib/providers/city_story_store.dart
// Görülen durumlar. Giriş yapmış kişide `users` belgesinde saklanır; misafirde uygulama açık kaldığı sürece
// hatırlanır.
class CityStoryStore extends ChangeNotifier {
  static final CityStoryStore instance = CityStoryStore._();
  // Aynı kimlikle yenilenen durum (ör. her akşamın nöbetçi eczaneleri) yeniden görülmemiş olur.
  bool isSeen(CityStory story);
  void markSeen(CityStory story);
  // Girişte kişinin daha önce gördüğü durumları yükler.
  void connect(String userId, Map<String, DateTime> seen);
  // Çıkışta ve misafir girişinde baştan başlar.
  void reset();
}
Görülme bilgisi {durum kimliği: publishedAt} olarak tutulur; en çok 100 kayıt, fazlasında en eskisi silinir. Giriş
yapmış kişide users.seenStories alanına yazılır; yazılamazsa sessizce geçilir.
Cenaze durumu: publishedAt = duyurunun createdAt'i, expiresAt yok; hangi duyuruların gösterileceğini currentNotices belirler.
CityStatus() parametresizdir. Duyuru sınırı: bugünün başlangıcından 7 gün öncesi. Durum, kayıtlı görülme zamanı
publishedAt'ten önce değilse görülmüş sayılır; 100 kayıt aşılınca zamanı en eski olan silinir.
```

### P-7.3 – Durum görüntüleyici

```text
lib/screens/citizen/city_stories.dart – CityStoryViewer({required List<List<CityStory>> rings, required int
initialRing}). Instagram hikâyeleri gibi tam ekran açılır.

Davranış:
- Açılınca halkanın ilk görülmemiş durumundan başlar (hepsi görülmüşse ilkinden). Gösterilen durum görüldü sayılır.
- Her durum 10 saniye sürer. Bitince sıradaki duruma, halka bitince görülmemiş durumu olan sonraki halkaya geçer;
  yoksa kapanır.
- Parmak değer değmez süre durur. 250 ms'den uzun basış "tutma" sayılır: bırakınca geçiş yapılmaz, süre sürer. Dokunuş: ekranın sol yarısı
  önceki, sağ yarısı sonraki. Yatay kaydırma (60 px üstü): sola sonraki, sağa önceki. Dikey kaydırma geçiş yapmaz.
- Uygulama arka plana geçince ve ayrıntı ekranı açıkken ilerlemez.
- Ekran okuyucu: "{halka}, {n} / {toplam}. Duraklatmak için basılı tutun."; artır ve azalt eylemleri çalışır.

Görünüm: üst 5/11 ContentImage (dosya yoksa P-2.7 kutusu, ad bilinmiyorsa 0xFF174E51 zemin), alt 6/11 içerik.
- Görselin üstünde yukarıdan karartma (0xBF001516 → saydam). İlerleme çubukları 3 px, beyaz, aralarında 5 boşluk.
  Altında kanal simgesi (daire 0xFFD8F2EA), kanal adı 16/w800 beyaz, relativeTime 12 (eczanede yazılmaz), sample ise
  "Örnek veri" etiketi, sağda "Kapat" düğmesi.
- İçerik beyaz kartta (20 yarıçap, 18 dolgu): başlık 22/w800, açıklama 14 (0xFF526365), yerler, ayrıntılar; cenaze
  duyurusunda "Duyuruyu Aç" düğmesi (DeathNoticeDetailScreen(noticeId: story.noticeId), P-14.4; başkasına salt okunur).
  Yeri yazılmış toplanma durumunda, kaydırmadan görünsün diye açıklamanın hemen altında aynı biçimde "Yol Tarifi" düğmesi (CityInfoScreen(assembly, "Acil Toplanma Alanları"), P-7.6). İkisinden de dönünce durum kaldığı yerden
  sürer. En altta touch_app_outlined ve "Duraklatmak için basılı tutun, geçmek için dokunun."
Önceki: halkanın ilk durumundayken, bu oturumda bitirilip geçilmiş son halkanın son durumuna döner; öyle bir halka yoksa
durum kaldığı yerden sürer. Sonraki: sıradaki halkalardan görülmemiş durumu olan ilkine, onun ilk görülmemiş durumuna
geçer; kalmadıysa ekran kapanır. Parmak basılıyken (250 ms'den uzun tutma), uygulama arka plandayken ve bu düğmelerle
açılan sayfadayken süre ilerlemez. Yana 60'tan çok kaydırma halka içinde ileri/geri gider; ekranın sol yarısına dokunma geri, sağ yarısı ileri.

Görsel yüklenemezse
0xFF174E51 zemin. Kapatma close_rounded.
Durum kartının gölgesi 0x12053132 (12 bulanıklık, 0,4).

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/city_stories.dart (dışa aktarır: providers/city_story_store.dart)
- CityStoryViewer({required List<List<CityStory>> rings, required int initialRing}) → Ana sayfadaki halkaların durum
  ekranı.
        rings: Her halkanın durumları; boş halka bulunmaz.
```

### P-7.4 – Haberler

```text
lib/screens/citizen/content_widgets.dart:
- ContentImage(name, fallback): ad → görsel eşlemesi: park city_park, transport transport_hero (Alignment(.55, 0)),
  water story_water, power story_power, roadwork story_roadwork, pharmacy story_pharmacy, assembly story_meeting,
  memorial story_memorial, bridge/hospital/concert news_*, monument/castle/museum/streets/mosque/swans place_*.
  Ad null ya da bilinmeyense fallback, dosya yoksa const EmptyImageBox() gösterilir (P-2.7).
- StoryChannelLook: simgeler outage water_drop_outlined, power bolt_outlined, roadwork construction_rounded, pharmacy
  medical_services_outlined, assembly groups_outlined, notices volunteer_activism_outlined; görseller sırasıyla water,
  power, roadwork, pharmacy, assembly, memorial.
- NewsCategoryLook: project location_city_rounded, event celebration_rounded, transport directions_bus_rounded,
  environment park_rounded; renkler environment 0xFF9BB5A4, event 0xFFB8A9A1, diğerleri 0xFF92BBC4.
- NewsImage: haberin image alanı null ise kategori renginde zemin, CustomPainter ile sade şehir çizimi (güneş dairesi, zemin şeridi,
  yedi bina) ve kategori simgesi.
- ChannelBanner (150 yükseklik, 18 yarıçap), ContentHeading (18/w800 + 13 muted), ContentTag (softTint, 11/w700
  primaryDark, 8 yarıçap), ContentParagraphs (boş satırla ayrılan paragraflar, 14.5, satır 1.5).
- ContentDetailList(items, onCard): satırlar arasında ince çizgi; etiket 11 muted, değer 14/w700. Etikete göre simge:
  Mahalle location_on, Saat schedule, Tarih event, Alan park, Adres/Yer/Defin Yeri place, Cenaze Namazı mosque, Taziye
  home, Trafik traffic, Alternatif Yol alt_route, Ücret confirmation_number, Öne Çıkanlar star, Hizmetler checklist,
  diğerleri info.
- ContentPlaceList(places, pharmacy): background zeminli, 14 yarıçaplı satırlar; ad 14/w700, adres 12 muted.

lib/screens/citizen/news_screen.dart – NewsScreen, başlık "Şehirdeki Gelişmeler". Konu etiketleri (Tümü + haberi olan
konular). Haber kartı: 84'lük görsel, ContentTag, nearDay tarihi, başlık 14.5/w800, en çok iki satır özet. Durumlar:
"Haberler yükleniyor…"; boşken newspaper_outlined, "Henüz haber yok", "Şehrin gelişmeleri ve etkinlikleri burada
yayımlanacak."; sample varsa "Örnek haberler gösterilmektedir."

lib/screens/citizen/news_detail_screen.dart – NewsDetailScreen, başlık "Haber Detayı". 200 yükseklikte görsel, konu
etiketi ve fullDate, başlık 22/w800, özet, ayrıntılar (onCard false), paragraflar; sample ise "Örnek haberdir; yer ve
tarihler kurgudur." openNews(context, news) bu ekranı açar.

Liste ekranları en çok 600 genişlikte ortalanır, dolgu 20,4,20,24.

Bilgi satırlarının simgesi etiketten seçilir: Saat schedule_rounded, Tarih event_outlined, Alan park_outlined, Adres / Yer /
Defin Yeri place_outlined, Cenaze Namazı mosque_outlined, Taziye home_outlined, Trafik traffic_outlined, Alternatif Yol
alt_route_rounded, Ücret confirmation_number_outlined, Öne Çıkanlar star_outline_rounded, Hizmetler checklist_rounded,
diğerleri info_outline_rounded. Satır arası çizgi 0xFFDCE7E5, 48 girintili. Yer listelerinde eczane
local_pharmacy_outlined, diğerleri place_outlined.
Görseli olmayan içerikte çizim: beyaz (%28) güneş, 0xFF6B8F88 (%65) zemin, 0xFF456D70 (%52) yedi bina.
Kanal görseli yoksa softTint zeminde kanal simgesi 54.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/content_widgets.dart
- ContentImage(String? name, {required Widget fallback}) → Uygulamadaki hazır görsel.
- ChannelBanner(StoryChannel channel) → Bilgi sayfalarının başındaki halka görseli.
- ContentHeading(String title, {String description = ''}) → Bilgi sayfalarındaki kartın başlığı ve açıklaması.
- NewsImage(NewsItem news, {double iconSize = 54}) → Haberin görseli; yoksa kategorisinin çizimi.
- ContentTag(String label) → Haberin konusu, yerin türü gibi kısa etiket.
- ContentParagraphs(String text) → Boş satırla ayrılmış paragraflardan oluşan metin.
- ContentDetailList(List<ContentDetail> items, {bool onCard = true}) → Bilgi satırları; her satır kendi simgesiyle.
        onCard: Beyaz kartın içindeyse zemini koyulaşır; tek başına duruyorsa kendisi karttır.
- ContentPlaceList(List<ContentPlace> places, {required bool pharmacy}) → Yer listesi (ör. nöbetçi eczaneler); dar
  ekranda okunması zor tablo yerine kartlar.
lib/screens/citizen/news_screen.dart
- const newsTitle = 'Şehirdeki Gelişmeler' → Ana sayfadaki haber bölümünün ve haber listesinin adı.
- NewsScreen() → Şehrin olumlu gelişmeleri ve etkinlikleri; konuya göre süzülür.
lib/screens/citizen/news_detail_screen.dart
- void openNews(BuildContext context, NewsItem news)
- NewsDetailScreen(NewsItem news) → Haberin tamamı: görsel, tarih, bilgi satırları ve metin.
```

### P-7.5 – Kent Rehberi, Şehrimizi Keşfet, Tesisler

```text
lib/screens/citizen/place_widgets.dart: grup simge ve rengi – sight photo_camera_rounded 0xFFB4552D, facility
apartment_rounded AppBrand.primary; tür simgeleri – historic account_balance, museum museum, park park, library
local_library, sports sports_basketball, culture theater_comedy, youth diversity_3 (hepsi _rounded). PlaceImage (image
null ise softTint zeminde tür simgesi), PlaceDistrict (location_on_outlined 15 + 12.5 muted).

lib/screens/citizen/city_places_screen.dart – CityPlacesScreen(PlaceGroup group). sight → "Şehrimizi Keşfet", facility →
"Tesisler". Üst çubukta "Haritada Gör" (map_outlined) Kent Rehberi'ni aynı bölümle açar. Birden çok tür varsa tür
etiketleri (Tümü …).
- Görülecek yer kartı: 180 yükseklikte görsel, tür etiketi, ad 17/w800, mahalle, özet.
- Tesis kartı: TintedIcon 48, ad 15/w800, mahalle, "Saat" ayrıntısı 12.5/w700 primaryDark, sağda ok.
- Durumlar: "Yerler yükleniyor…"; "Henüz yer eklenmedi" / "Şehrin görülecek yerleri burada tanıtılacak."; "Henüz tesis
  eklenmedi" / "Belediyenin tesisleri burada listelenecek."; sample varsa "Örnek kayıtlar gösterilmektedir."

lib/screens/citizen/place_detail_screen.dart – PlaceDetailScreen, başlık yerin türü. Görsel (200; görselsiz 120), ad
22/w800, mahalle, özet, ayrıntılar, paragraflar, MapPreview 160, "Yol Tarifi Al". Not: sample ise "Örnek kayıttır;
gitmeden önce çalışma saatlerini kontrol edin.", görseli varsa "Görsel temsilîdir."

lib/screens/citizen/city_guide_screen.dart – CityGuideScreen({PlaceGroup? group}), başlık "Kent Rehberi". Haritada
tesisler ve görülecek yerler birlikte görünür.
- Üstte arama alanı "Yer, tesis veya mahalle ara" (ad, mahalle ve türde, searchKey ile) ve Tümü / Görülecek Yerler /
  Tesisler etiketleri.
- İşaretler grup renginde 32'lik daire, beyaz kenar, tür simgesi; seçilince 42. Harita yerlerin tamamını gösterecek
  biçimde açılır; kullanıcı kaydırdıktan sonra kendiliğinden yer değiştirmez.
- İşarete dokununca altta kart: 84'lük görsel, tür, ad, mahalle, "Kartı kapat", "Yol Tarifi", "Ayrıntılar". İşaret
  kartın altında kalıyorsa harita yukarı kayar.
- Sağ altta "Tüm yerleri göster" (zoom_out_map) ve "Konumuma git" (my_location).
- Sonuç yoksa "Aramanıza uyan yer bulunamadı."; kayıt yoksa haritada "Haritaya henüz yer eklenmedi."
Harita: başlangıç yakınlığı 12.5; bütün yerler CameraFit.coordinates ile sığdırılır (dolgu 40,48,40,40; en çok 16). Bölüm
etiketi seçilince ve arama onaylanınca yeniden sığdırılır; aramada sonuç yoksa "Aramanıza uyan yer bulunamadı." SnackBar'ı çıkar.
"Konumuma git" yakınlığı 15'tir; konum alınamazsa AppFailure açıklaması SnackBar ile yazılır. Kart yüksekliği 210 kabul edilir:
"Konumuma git" ve iğne seçmek de kullanıcı hareketi sayılır; sonradan gelen veri haritayı yeniden sığdırmaz. Seçilen iğne kartın altında kalıyorsa harita (0, -105) kaydırmayla iğneye taşınır.

PlaceGroupLook (simge, renk): sight photo_camera_rounded 0xFFB4552D, facility apartment_rounded primary. PlaceTypeLook:
historic account_balance_rounded, museum museum_rounded, park park_rounded, library local_library_rounded, sports
sports_basketball_rounded, culture theater_comedy_rounded, youth diversity_3_rounded. PlaceImage(place, iconSize 30):
yerin görseli, yoksa türünün simgesi. openPlace(context, place) ayrıntıyı açar.
Diğer simgeler: arama search_rounded, "Konumuma git" my_location_rounded, "Tüm yerleri göster" zoom_out_map_rounded, yol
tarifi directions_outlined, çalışma saati schedule_rounded.
Harita kartında yer adı 16.5/w800.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/city_guide_screen.dart
- const guideTitle = 'Kent Rehberi'
- CityGuideScreen({PlaceGroup? group}) → Şehrin haritası: görülecek yerler ve belediye tesisleri konumlarıyla.
        group: Harita açıldığında seçili bölüm; `null` ise bütün yerler.
lib/screens/citizen/city_places_screen.dart
- const discoverTitle = 'Şehrimizi Keşfet' → Menüdeki bölümlerin ve sayfalarının adları.
- const facilitiesTitle = 'Tesisler'
- CityPlacesScreen(PlaceGroup group) → Şehrin kendine has görülecek yerleri ya da belediye tesisleri; türe göre
  süzülür.
lib/screens/citizen/place_detail_screen.dart
- void openPlace(BuildContext context, CityPlace place)
- PlaceDetailScreen(CityPlace place) → Görülecek yerin ya da tesisin tanıtımı, haritadaki yeri ve yol tarifi.
lib/screens/citizen/place_widgets.dart
- PlaceImage(CityPlace place, {double iconSize = 30}) → Yerin görseli; yoksa türünün simgesi.
- PlaceDistrict(CityPlace place) → Yerin mahallesi ve ilçesi; yazılmamışsa yer kaplamaz.
```

### P-7.6 – Yakındaki yerler listesi ve Acil Toplanma Alanları

```text
lib/screens/citizen/nearby_place_list.dart – NearbyPlaceList(List<ContentPlace> places, {String query = ''}).
Eczaneler ve toplanma yerleri için ortak liste.
- İzin önceden verildiyse konum sorulmadan alınır; verilmediyse liste görünür ve üstünde softTint kart çıkar: "Size en
  yakın olanı üstte görmek için konumunuzu kullanın. Konumunuz kaydedilmez." + "Konumumu Kullan".
- Alınırken "Konumunuz bulunuyor…"; alınınca "Size en yakından uzağa sıralandı. Uzaklıklar kuş uçuşudur." ve "Konumumu
  yenile" düğmesi; yenilenemezse "Konumunuz yenilenemedi. Son bulunan konuma göre sıralı."
- İzin kapalıysa "Konum izni kapalı. Ayarlardan izin verirseniz liste size yakınlığa göre sıralanır." + "Ayarları Aç";
  diğer hatada "Konumunuz alınamadı. Telefonunuzun konumunu açıp izin verdikten sonra tekrar deneyin." + "Tekrar Dene".
  Ayarlardan dönünce, konum henüz bulunmadıysa currentIfAllowed ile yeniden denenir; bu da ilk açılıştaki gibi izin sormaz.
- Kart: ad 14.5/w700, adres 12 muted, "{uzaklık} uzağınızda" 13.5/w800 primaryDark; en yakın olan primary kenarlı ve
  "Size en yakın" etiketli. Sağda 34'lük daire düğmeler: "Ara" (telefon varsa) ve "Yol Tarifi" (konum varsa).
- query ad ve adreste aranır; sonuç yoksa "Aramanıza uyan sonuç bulunamadı."

lib/screens/citizen/city_info_screen.dart – CityInfoScreen({required StoryChannel channel, required String title}).
Menüde "Acil Toplanma Alanları" bu ekranı assembly kanalıyla açar. Yayındaki her durum bir AppPanel'dir: başlık,
açıklama, NearbyPlaceList (uzaklık ve "Yol Tarifi"), ayrıntılar. Toplanma alanları places içinde konumlarıyla yayımlanır. Boşken "Şu an yeni durum yok" ve emptyText. sample varsa "Örnek bilgidir; gerçek
adres ve kurum değildir."

Simgeler: konum satırı ve konum izni near_me_rounded, izin kapalıysa settings_outlined; "Ara" call_rounded, "Yol Tarifi" directions_rounded.
Kartın sağındaki "Ara" ve "Yol tarifi" düğmelerinde yazı 11.5/w700, en çok 58 genişlik.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/nearby_place_list.dart
- NearbyPlaceList(List<ContentPlace> places, {String query = ''}) → Yerleri (ör. eczaneler) kullanıcıya uzaklığına
  göre, en yakından başlayarak listeler; her yerin uzaklığı, yol tarifi ve varsa telefonu vardır.
        query: Doluysa yalnızca adında ya da adresinde geçen yerler gösterilir.
lib/screens/citizen/city_info_screen.dart
- CityInfoScreen({required StoryChannel channel, required String title}) → Menüdeki Acil Toplanma Alanları sayfası.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/07-city-information.md](../screens/07-city-information.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-7.1** Durum, yayımlanınca görünür ve bir gün sonra ya da bitiş saatinde kalkar.
- **AC-7.2** Basılı tutunca ve uygulama arka plandayken ilerleme durur; süre bitince görülmemiş halkaya geçilir.
- **AC-7.3** Her cenaze duyurusu ayrı bir durumdur; programı eklenen duyuru yeniden görülmemiş olur.
- **AC-7.4** Görülen durum hesapta saklanır, en çok 100 kayıt tutulur.
- **AC-7.5** Haberler konuya göre süzülür, konsoldan eklenen haber açık ekranda hemen görünür.
- **AC-7.6** Keşfet yalnızca görülecek yerleri, Tesisler yalnızca tesisleri gösterir; Kent Rehberi ikisini haritada birleştirir.
- **AC-7.7** Konum izni varsa yerler yakından uzağa sıralanır; izin yoksa liste yine görünür.
- **AC-7.8** Eksik kayıt uygulamayı bozmaz, listeye alınmaz.
- **AC-7.9** Ekranlar 320 px genişlikte ve büyük yazıda taşmaz.
- **AC-7.10** Toplanma alanları uzaklığı ve yol tarifiyle listelenir; sayfa Toplanma durumundan da açılır.

## Kapsam Dışı

İçeriği uygulamadan ekleme, haberlere yorum yapma, tesis rezervasyonu.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-7.1 | `lib/repositories/city_content_repository.dart` |
| P-7.2 | `lib/providers/city_status.dart`, `lib/providers/city_story_store.dart` |
| P-7.3 | `lib/screens/citizen/city_stories.dart` |
| P-7.4 | `lib/screens/citizen/content_widgets.dart`, `lib/screens/citizen/news_screen.dart`, `lib/screens/citizen/news_detail_screen.dart` |
| P-7.5 | `lib/screens/citizen/city_guide_screen.dart`, `lib/screens/citizen/city_places_screen.dart`, `lib/screens/citizen/place_detail_screen.dart`, `lib/screens/citizen/place_widgets.dart` |
| P-7.6 | `lib/screens/citizen/nearby_place_list.dart`, `lib/screens/citizen/city_info_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/city_news_test.dart`

- AC-7.5 Ana sayfadaki habere dokununca haberin tamamı açılır
- AC-7.5 Haber listesi konuya göre süzülür
- AC-7.5 Konsoldan eklenen haber açık ekranda hemen görünür
- AC-7.5 İçerik yüklenemezse ana sayfa kullanılabilir kalır
- AC-7.5 Yükleniyor, hata ve boş durumları gösterilir
- AC-7.9 {ekran} dar ekranda ve büyük yazıda taşmaz

`test/city_places_test.dart`

- AC-7.6 Keşfet yalnızca görülecek yerleri, türe göre gösterir
- AC-7.6 Tesisler yalnızca tesisleri, çalışma saatiyle gösterir
- AC-7.6 Yerin ayrıntısından yol tarifi açılır
- AC-7.6 Haritada tesisler ve görülecek yerler birlikte görünür
- AC-7.6 Haritadaki yere dokununca kartı, oradan ayrıntısı açılır
- AC-7.6 Haritada yer adı, tür ve mahalle aranır
- AC-7.6 Listedeki Haritada Gör, haritayı aynı bölümle açar
- AC-7.6 Yer yokken ve bağlantı kesikken ekranlar bunu bildirir
- AC-7.8 Konumu ya da türü eksik kayıt gösterilmez
- AC-7.9 Küçük ekranda ve büyük yazıda taşma olmaz

`test/city_status_test.dart`

- AC-7.1 Su kesintisi 1 gün görünür, sonra kalkar
- AC-7.1 Bitişi yazılmış durum o saatte kalkar
- AC-7.1 Toplanma halkası acil durum bildirilene kadar boştur
- AC-7.1 Nöbetçi eczaneler mesai bitince görünür, sabah kalkar
- AC-7.1 Gündüz, eczanelerin kaçta görüneceği yazılır
- AC-7.3 Programı eklenen duyuru yeni durum sayılır

`test/city_stories_test.dart`

- AC-7.2 Basılı tutunca ilerleme durur ve bırakınca devam eder
- AC-7.2 Uygulama arka plana geçince durum ilerlemez
- AC-7.2 Süre sonunda görülmemiş halkaya geçer, bitince kapanır
- AC-7.3 Her cenaze duyurusu ayrı bir durumdur
- AC-7.3 Duyuruyu Aç ayrıntıyı açar, dönünce durum sürer
- AC-7.4 Görülen durum hesapta saklanır, yenilenince yeniden açılır
- AC-7.4 Hesapta en fazla 100 kayıt tutulur, en eskisi silinir
- AC-7.10 Toplanma durumundan alanlar sayfası açılır, dönünce durum sürer

`test/nearby_places_test.dart`

- AC-7.7 İzin varsa eczaneler yakından uzağa, uzaklıklarıyla açılır
- AC-7.7 İzin yokken liste görünür, düğmeyle izin istenir
- AC-7.7 Konum yenilenince sıra değişir, yenilenemezse sonuncusu kalır
- AC-7.7 Konum alınamazsa yeniden denenir, izin kapalıysa ayarlar açılır
- AC-7.7 Konumu yazılmamış eczane sonda, uzaklıksız listelenir
- AC-7.8 Çizelgedeki eczanenin konumu okunur, yazılmamışsa boş kalır
- AC-7.10 Toplanma alanları uzaklığı ve yol tarifiyle listelenir

`test/pharmacies_screen_test.dart`

- AC-7.5 Yükleniyor, hata ve boş durumları gösterilir
