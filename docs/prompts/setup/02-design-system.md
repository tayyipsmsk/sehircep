# 02 – Tasarım Sistemi

**Amaç:** Bütün ekranların aynı uygulamanın parçası görünmesini sağlayan marka değerlerini, logoyu ve ortak bileşenleri üretmek.

**Bağlam:** P-1.x kurulumu. Tasarım kararları [05 – Arayüz ve Deneyim](../../05-ui-ux-guidelines.md) belgesindedir. Ölçü yazımı [prompt dizininde](../rules/general-rules.md#ölçü-yazımı) açıklanmıştır.

## Promptlar

### P-2.1 – Marka ve tema

```text
lib/core/theme/app_brand.dart içinde yalnızca static sabitlerden oluşan AppBrand sınıfını yaz:
- appName "ŞehirCep", tagline "Belediye hizmetleri cebinizde", cityName "Şehriniz" (hava durumu gibi yerel bilgilerde
  görünür).
- mapCenter (LatLng): 39.9208, 32.8541. Hava durumu buraya göre alınır; konum izni yokken harita burada açılır.
- funeralHotline "188" (Cenaze Hizmetleri Hattı), callCenter "153" (Belediye Çağrı Merkezi).
- Renkler (Color):
  | ad | değer | kullanım |
  | primary | 0xFF0C6E73 | ana marka rengi: düğmeler, seçili alanlar, vurgular |
  | primaryDark | 0xFF07575E | koyu marka rengi: başlık şeritleri |
  | ink | 0xFF14383B | ana yazı |
  | muted | 0xFF647779 | ikincil yazı |
  | background | 0xFFF1F7F6 | sayfa zemini; beyaz kartlar öne çıksın diye hafif renkli |
  | card | beyaz | kart zemini |
  | cardBorder | 0xFFD8E6E4 | kart kenarı |
  | fieldBorder | 0xFFD5E1E1 | metin alanı kenarı |
  | softTint | 0xFFE2F1EE | açık vurgu zemini |

Ekranlarda renk, uygulama adı, şehir merkezi ya da telefon hattı elle yazılmaz; hep buradan okunur.

lib/core/theme/role_style.dart içinde rollerin renk ve simgelerini veren roleColor(UserRole role) → Color ve
roleIcon(UserRole role) → IconData işlevlerini yaz:
- roleColor: systemAdmin 0xFF7A3E8E, unitManager AppBrand.primaryDark, fieldTeam 0xFF977006,
  citizen 0xFF32698A, observer 0xFF5A6B6D
- roleIcon: systemAdmin admin_panel_settings_outlined, unitManager account_tree_outlined,
  fieldTeam engineering_outlined, citizen person_outline_rounded, observer visibility_outlined
```

### P-2.2 – Logo

```text
lib/widgets/smart_city_logo.dart içinde görsel dosyası kullanmadan, CustomPainter ile çizilen
SmartCityLogo({double size}) bileşenini yaz. Logo, içinde şehir silüeti ve gün batımı olan bir konum
iğnesidir; iğnenin içinden kıvrılan bir yol geçer. Logo kendi renklerini taşır, arayüz renginden bağımsızdır.
Siluetin laciverti 0xFF0F3D5C, static ink sabitidir; logonun yanındaki uygulama adı da bu renkle yazılır.

Koordinatlar 512×512 tasarım alanındadır; çizim sınırı LTRB(108, 66, 404, 462). size yüksekliktir, genişlik
size × 296/396. Çizimi bu sınıra göre ölçekle ve kaydır.
Eğriler üç noktayla verilir: iki denetim noktası ve varış noktası (kübik Bezier).
1. İğne: (256,462) noktasından başla; eğri (194,383) (108,318) → (108,214); üstten geçen 148 yarıçaplı yayla (404,214);
   eğri (404,318) (318,383) → (256,462); kapat.
2. Yol: (258,252) noktasından başla; eğri (280,264) (286,269) → (285,278); eğri (284,294) (266,306) → (236,324);
   eğri (196,345) (150,366) → (130,398); düz çizgilerle (118,482) ve (271,482); eğri (243,440) (232,412) → (228,394);
   eğri (227,376) (240,360) → (261,344); eğri (290,323) (314,310) → (314,291); eğri (313,277) (296,265) → (266,252); kapat.
3. Yolu iğnenin şeklinden çıkar (PathOperation.difference) ve çizimi kalan şekille kırp; yol saydam kalır, zeminin rengini
   alır.
4. Gökyüzü: üstten alta doğrusal geçiş 0xFFF9A01B → 0xFFFFD773 (ufuk y=252'de biter).
5. Güneş: merkez (290,186), yarıçap 58, renk 0xFFFFF1C4.
6. Şehir: ink renginde. Zemin dikdörtgeni LTRB(90, 236, 422, 480) ve ufuktan (y=252) yükselen sekiz bina.
   Çatı noktaları:
   (100,218)(124,218)(124,196)(150,196) · (156,166)(186,154) · (192,188)(212,188)
   (216,126)(224,126)(224,112)(238,112)(238,84)(242,84)(242,112)(256,112)(256,126)(264,126)
   (270,174)(298,174) · (304,146)(334,146) · (340,192)(366,202) · (370,220)(412,220)

Uygulama simgesi ve telefonun açılış görseli aynı logodan üretilir (P-2.8).
```

### P-2.3 – Ortak yüzeyler

```text
lib/widgets/app_surfaces.dart içinde hizmet ekranlarının ortak kart, satır ve etiketlerini yaz:

- screenAppBar(title, {List<Widget> actions}) → PreferredSizeWidget: hizmet ekranlarının sade üst çubuğu. Zemin background,
  gölge yok, başlık sola hizalı, ink/w800. actions varsayılan olarak boştur.
- AppPanel({child, padding, margin}): beyaz, ince kenarlı içerik kartı. Tam genişlik, card zemin, 18 yarıçap, 1 px
  cardBorder. padding varsayılan 16, margin varsayılan 0.
- TintedIcon(IconData icon, {size}): açık zemin üzerinde turkuaz simge kutusu. size (double, varsayılan 44); size×size kutu,
  softTint zemin, yarıçap size×.3, simge primaryDark ve size×.52.
- InfoRow({IconData icon, label, value, labelWidth}): simge, etiket ve değer satırı. labelWidth (double, varsayılan 104).
  Dikey 6 dolgu; simge 19 primaryDark, boşluk 10, etiket 13 muted (genişlik labelWidth × yazı ölçeği), boşluk 8, değer
  13.5/w700 ink.
- SampleNote(text): "örnek veri" bilgisini gösteren küçük not. info_outline_rounded 15 muted + metin 12 muted.
- AppChoiceChip({label, bool selected, onSelected, IconData? icon, Color? iconColor}): seçilebilir süzgeç etiketi.
  onSelected parametresizdir (VoidCallback); iconColor, seçili değilken simgenin rengidir. StadiumBorder; seçili zemin
  primaryDark ve beyaz yazı, değilse card zemin ve cardBorder kenar; yazı 13/w600; onay işareti yok; simge 18.
- ServiceCard({IconData icon, title, subtitle, onTap, String? badge, Widget? status, Widget? footer}): modül giriş
  ekranlarındaki hizmet kartı. Altında 10 boşluk; card zemin, 18 yarıçap, cardBorder; 16 dolgu. Solda TintedIcon 48, boşluk
  14, başlık 15.5/w800 ink, 3 boşluk, açıklama 12.5 muted; sağda chevron_right_rounded muted. badge verilirse (ör. "Giriş
  gerekir") lock_outline_rounded 14 + 12/w700 primaryDark yazı; status açıklamanın altındaki durum etiketi; footer kartın
  altındaki ek bölümdür.
```

### P-2.4 – Ekran durumları

```text
Veri okuyan her ekran dört durumu gösterir: yükleniyor, hata, boş, veri. Bunun için ortak görünümleri yaz:

lib/widgets/empty_state_view.dart
- EmptyStateView({IconData icon, title, message, Widget? action}): liste boşken görünen simgeli açıklama. Dolgu yatay 32
  dikey 40, ortalı; softTint daire içinde (16 dolgu) 32'lik primaryDark simge; 14 boşluk; başlık 16/w800 ink; 6 boşluk;
  mesaj muted, satır yüksekliği 1.4; 12 boşluk; isteğe bağlı düğme (action).

lib/widgets/state_views.dart
- LoadingView({message}): message varsayılan "Yükleniyor…". 28'lik CircularProgressIndicator (kalınlık 3, primary), 14
  boşluk, mesaj 14 muted; dolgu 32/48.
- ErrorRetryView({message, onRetry, title}): veri okunamadığında görünür; title varsayılan "Bilgiler yüklenemedi".
  EmptyStateView + cloud_off_rounded + FilledButton.tonalIcon "Tekrar dene" (refresh_rounded 19).
- ErrorBanner({message, onRetry}): içeriğin üstünde duran dar hata şeridi. Zemin 0xFFFBEAE9, 14 yarıçap,
  cloud_off_rounded 19 renk 0xFFB3261E, mesaj 12.5 ink,
  sağda TextButton "Tekrar dene". Eldeki veri ekranda kalırken yenileme başarısız olursa kullanılır.
```

### P-2.5 – Canlı veri ve zaman

```text
lib/providers/live_data.dart içinde ChangeNotifier'dan türeyen LiveData<T> sınıfını yaz. Canlı akan bir verinin ekrandaki
durumunu tutar: yükleniyor, hata ya da veri.
- Kurucu, akışı açan işlevi alır (Stream<T> döndüren parametresiz işlev) ve hemen dinlemeye başlar; dispose dinlemeyi bitirir.
- value (T?): son gelen veri, ilk veri gelene kadar null. Hata gelince önceki value silinmez.
- error (String?): kullanıcıya gösterilecek açıklama. Hata AppFailure ise mesajı, değilse "Bilgiler yüklenemedi. Lütfen
  tekrar deneyin."
- loading (bool): henüz ne veri ne hata geldiyse doğrudur.
- retry(): hatadan sonra yeniden bağlanır.

lib/widgets/now_builder.dart içinde NowBuilder({Duration every, builder}) bileşenini yaz. Ekran açık kaldıkça saati izler:
her every süresinde (varsayılan 15 saniye) builder(context, DateTime now) ile yeniden çizer; bekleme süreleri eskimez, otobüsler
ilerler, süresi dolan durum kalkar.
- live sabiti 1 saniye: hareket eden otobüslerin yenilenme sıklığı.
- clock: saati veren, testlerde değiştirilebilen static işlev; varsayılanı DateTime.now.
- now() → DateTime: clock'un verdiği saat.
Zamana bağlı ekranlar (varış süreleri, durum halkaları, nöbetçi eczaneler) saati DateTime.now() yerine
NowBuilder.now() ile okur; böylece testler günün belirli bir saatini deneyebilir.
```

### P-2.6 – Harita ve telefonla arama

```text
lib/widgets/city_map.dart içinde OpenStreetMap haritasını ve parçalarını yaz. Dosya flutter_map paketinden CameraFit,
MapCamera, MapController, Marker, MarkerLayer, Polyline ve PolylineLayer adlarını da dışa aktarsın.

- CityMap({LatLng center, zoom, CameraFit? fit, MapController? controller, interactive, layers, onTap, onMoved, onReady}):
  zoom (double, varsayılan 14.5); fit verilirse harita center ve zoom yerine bu alanı gösterecek biçimde açılır; interactive
  (bool, varsayılan true) kapalıysa harita kaydırılamaz, yalnızca önizlemedir; layers (List<Widget>, varsayılan boş); onTap ve
  onReady parametresizdir; onMoved, kullanıcı haritayı kaydırdıkça yeni merkezi (LatLng) verir. Son üçü isteğe bağlıdır.
- CityMap.tilesEnabled (static bool, varsayılan true).
- pinMarker(LatLng point, {Color color}) → Marker: ucu noktayı gösteren iğne; color varsayılan 0xFFC44843.
- userMarker(LatLng point) → Marker: kullanıcının yerini gösteren mavi nokta.
- MapPin({Color color, size}): size (double, varsayılan 38); beyaz kenarlı iğne.
- MapPreview({LatLng point, height}): bildirimin yerini gösteren küçük önizleme; height (double, varsayılan 150).
- MapRoundButton({IconData icon, tooltip, onPressed, busy}): haritanın üstündeki yuvarlak düğme; busy (bool, varsayılan false).
- openDirections(context, LatLng destination) → Future: yol tarifini açar; açılamazsa kullanıcıya bildirir.

Görünüm ve davranış:
- Parça adresi https://tile.openstreetmap.org/{z}/{x}/{y}.png; istek başlığında User-Agent
  "SehirCep/1.0 (com.sehircep.app)" (web'de gönderilmez); paketin kendi NetworkTileProvider'ı kullanılır, ek önbellek
  yazılmaz. CityMap.tilesEnabled testlerde false yapılır, o zaman yalnızca zemin rengi görünür. Yakınlaştırma 4–19,
  döndürme kapalı, zemin 0xFFE9EFEC.
- Sol üstte her zaman "© OpenStreetMap katkıda bulunanlar" yazar (10 punto, yarı saydam beyaz zemin);
  dokununca https://www.openstreetmap.org/copyright açılır.
- MapPin: location_on simgesi; altında 5 px büyük beyaz kopyası, ortasında beyaz daire. pinMarker 40×40,
  ucu noktayı gösterir (Alignment.topCenter). userMarker 22×22 daire, 0xFF2F6FB0, 3 px beyaz kenar, ekran
  okuyucu adı "Konumunuz".
- MapPreview: 14 yarıçap, yakınlaştırma 16, kaydırılamaz. MapRoundButton: beyaz daire, yükselti 3; busy iken
  20'lik gösterge.
- openDirections: DirectionsService ile yol tarifi açar; açılamazsa "Harita uygulaması açılamadı." bildirimi.

lib/widgets/phone_call.dart içinde callPhone(context, number, name) işlevini yaz: PhoneService.dial ile arar; açılamazsa
"Arama ekranı açılamadı. {name}: {number}" bildirimi.

"OpenStreetMap" kaynak etiketinin zemini 0xDDFFFFFF.
```

### P-2.7 – Görsel yerleri

```text
Logo dışında hiçbir görsel bu belgelerle verilmez. Uygulamada görsel gelecek 19 yer vardır; dosya adı, boyutu ve
kullanıldığı yer aşağıdaki tablodadır. Görsel üretme ve internetten indirme: dosya yoksa o yerde boş görsel kutusu
görünür. Kendi görselini kullanmak isteyen, dosyayı tablodaki adla assets/images/ klasörüne koyar; kod değişmez.

- pubspec.yaml'da dosyalar tek tek değil, klasör olarak bildirilir: assets/images/. Klasör boşken de bulunmalıdır (.gitkeep).
- lib/widgets/empty_image_box.dart içinde EmptyImageBox({Color color, Color iconColor, Alignment alignment}) bileşenini yaz.
  Bulunduğu alanı doldurur: color zemininde (varsayılan softTint), image_outlined 36 (iconColor, varsayılan muted); simgenin
  yeri alignment'tır, varsayılanı ortasıdır. Çerçeve ve yazı yoktur. ExcludeSemantics içindedir; anlamı yanındaki yazı taşır.
- Görseller Image.asset ile, tablodaki yolla çağrılır; errorBuilder boş görsel kutusunu verir:
  · içerik görselleri (P-7.4 ContentImage): varsayılan hâliyle
  · ulaşım üst görseli (P-15.2): simge yatayda .6 konumunda (Alignment .6, 0); soldaki yazıya değmez
  · ulaşım kartının zemini (P-15.5): zemin primaryDark, simge beyaz %38 (white38); kartın beyaz yazıları üstünde kalır
  · kart yokken görünen görsel (P-15.5): 270×180, 18 yarıçaplı kutu
- Görseli hiç tanımlanmamış içerikte (image alanı null) kutu değil, P-7.4 ve P-7.5'teki simgeli zemin gösterilir.
```

| Görsel yeri | Boyut | Kullanıldığı yer | İçerik |
|---|---|---|---|
| `assets/images/city_park.png` | 1752×897 | Görsel anahtarı `park`: haber kartı | Fotoğraf gibi. Solda yeşil su yansımalı kanal, sağda taş yürüyüş yolu ve koyu demir korkuluk, iki yanda bahar yeşili ağaçlar, ufukta cam gökdelenler, mavi gök. |
| `assets/images/transport_hero.png` | 2172×724 | P-15.2 ulaşım girişindeki üst görsel; görsel anahtarı `transport`, hizalama (.55, 0) | Tek renk ailesinde (açık turkuaz) çizim. Sağ yarıda beyaz belediye otobüsü, camlı durak, bank ve otobüs tabelası; arkada açık silüet ve tepeler. Sol yarı yazı için boş ve çok açık. |
| `assets/images/transit_card_bg.png` | 1752×897 | `TransitCardVisual` zemini, BoxFit.cover | Koyu turkuaz geçişli zemin; sağ altta ışık halesi önünde kule ve ev silueti, altta iki açık tepe. Sol yarı kart yazıları için boş. |
| `assets/images/transit_card_empty.png` | 1536×1024, saydam zemin | Kart yokken `TransitCardScreen`, yükseklik 180 | Hafif eğik duran açık turkuaz ulaşım kartı: koyu yeşil otobüs simgesi, üç temassız dalga, altta iki dalgalı şerit, kartın altında oval gölge. |
| `assets/images/story_water.png` | 941×1672 | Durum: su kesintisi; anahtar `water` | Fotoğraf gibi, dikey. Pencere önünde mutfak lavabosu, krom musluktan düşen tek damla, solda yeşil yapraklar, dışarıda turkuaz su ve tepeler. |
| `assets/images/story_power.png` | 1200×748 | Durum: elektrik kesintisi; anahtar `power` | Düz çizim, akşam. Koyu mavi-gri gök, ışıkları sönük evler (tek pencere yanık), elektrik direkleri, sepetli beyaz bakım aracında çalışan turuncu yelekli işçi. |
| `assets/images/story_roadwork.png` | 1200×748 | Durum: yol çalışması; anahtar `roadwork` | Düz çizim, gündüz. Yeni dökülen asfaltta sarı silindir, turuncu koniler, kırmızı-beyaz bariyer, kürekli işçi; arkada açık şehir silueti. |
| `assets/images/story_pharmacy.png` | 941×1672 | Durum: nöbetçi eczane ve Eczaneler üst görseli; anahtar `pharmacy` | Fotoğraf gibi, dikey, akşam. Taş cepheli eczane, yanan yeşil artı, koyu yeşil tente, içeriden sıcak ışık, önünde bank ve çiçekler. |
| `assets/images/story_meeting.png` | 941×1672 | Durum: toplanma alanı; anahtar `assembly` | Fotoğraf gibi, dikey. Taş döşeli meydan, ortada yeşil "toplanma alanı" işaretli levha (dört ok ve insan simgesi), banklar, ağaçlar. |
| `assets/images/story_memorial.png` | 941×1672 | Durum: cenaze duyurusu; anahtar `memorial` | Fotoğraf gibi, dikey. Koyu turkuaz bulanık zeminde beyaz saten kurdele, önünde beyaz karanfil, altta ıslak yüzey yansıması. |
| `assets/images/news_bridge.png` | 1200×748 | Haber; anahtar `bridge` | Düz çizim. İki beyaz kuleli eğik askılı köprü, üzerinde renkli arabalar, turkuaz deniz, soluk güneş ve iki bulut. |
| `assets/images/news_hospital.png` | 1200×748 | Haber; anahtar `hospital` | Düz çizim. Üstünde yuvarlak yeşil artı bulunan beyaz-mavi hastane, iki yan kanat, ağaçlar, yolda ambulans. |
| `assets/images/news_concert.png` | 1200×748 | Haber; anahtar `concert` | Düz çizim, gece. Turkuaz çatılı açık hava sahnesi, dört ışık huzmesi, üç müzisyen, kalabalığın silueti, dolunay. |
| `assets/images/place_monument.png` | 1200×748 | Görülecek yer; anahtar `monument` | Düz çizim. Geniş merdivenli, dik sütunlu taş anıt yapı, sağında bayrak direği, birkaç küçük insan, ağaçlar. |
| `assets/images/place_castle.png` | 1200×748 | Görülecek yer; anahtar `castle` | Düz çizim. Tepedeki dört burçlu taş kale, burçta bayrak, önünde kiremit çatılı evler. |
| `assets/images/place_museum.png` | 1200×748 | Görülecek yer; anahtar `museum` | Düz çizim. Beş gri kubbeli, kemerli pencereli müze; iki yanda toprak testiler, ortada taş yol. |
| `assets/images/place_streets.png` | 1200×748 | Görülecek yer; anahtar `streets` | Düz çizim. Karşılıklı dört cumbalı, kiremit çatılı eski ev, arada taş sokak, iki fener, birkaç insan. |
| `assets/images/place_mosque.png` | 1200×748 | Görülecek yer; anahtar `mosque` | Düz çizim. Kiremit çatılı tuğla cami ve tek minare, solunda taş kalıntı, önünde fıskiyeli küçük havuz. |
| `assets/images/place_swans.png` | 1200×748 | Görülecek yer; anahtar `swans` | Düz çizim. Turkuaz gölde üç beyaz kuğu, arkada yuvarlak tepeli ağaç sırası, soluk güneş. |

### P-2.8 – Uygulama simgesi ve açılış görseli

```text
tool/brand/sehircep_logo.svg dosyasını P-2.2'deki koordinat ve renklerle üret: 296×396 boyutunda, viewBox 108 66 296 396;
iğne kırpma yolu (clipPath), iğnenin içindeki yol maske (mask) olur, şeklin geri kalanı aynıdır.
Bütün simgeleri bu SVG'den, ortalayarak üret. "Logo" logonun yüksekliğinin tuvale oranıdır.

| Dosya | Tuval | Logo | Zemin |
|---|---|---|---|
| android mipmap-*/ic_launcher.png | 48 dp (48, 72, 96, 144, 192 px) | %68 | beyaz, köşe %22, kenar boşluğu %4 |
| android mipmap-*/ic_launcher_foreground.png | 108 dp | %50 | saydam |
| android mipmap-*/ic_launcher_monochrome.png | 108 dp | %50, tek renk | saydam |
| android drawable-*/launch_logo.png | 108×144 dp | %100 | saydam |
| android drawable-*/splash_icon.png | 288 dp | %50 | saydam |
| ios AppIcon.appiconset (20–1024 px) | kare | %72 | beyaz, saydamlık yok |
| ios LaunchImage.imageset | 108×144 pt, 1x–3x | %100 | saydam |
| macos AppIcon.appiconset (16–1024 px) | kare | %60 | beyaz, köşe %18, kenar boşluğu %9,8 |
| web/icons/Icon-192, Icon-512 | kare | %76 | beyaz, köşe %22 |
| web/icons/Icon-maskable-192, Icon-maskable-512 | kare | %60 | beyaz |
| web/favicon.png | 48 px | %88 | beyaz, köşe %22 |

Android: mipmap-anydpi-v26/ic_launcher.xml uyarlanabilir simgedir (background @color/launcher_background #FFFFFF,
foreground ve monochrome yukarıdaki dosyalar). Açılış: launch_background.xml zemini @color/splash_background
(#F1F7F6, AppBrand.background ile aynı) ve ortada launch_logo; values-v31/styles.xml aynı zemini
windowSplashScreenBackground, splash_icon'u windowSplashScreenAnimatedIcon olarak verir. Karanlık temada da aynıdır.
iOS: LaunchScreen.storyboard zemini #F1F7F6, ortada LaunchImage (contentMode center).
Böylece telefonun açılış ekranından StartupScreen'in ilk karesine geçişte ne renk ne logo kayar (P-6.5).
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/02-design-system.md](../screens/02-design-system.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-2.1** Logo görsel dosyası olmadan çizilir ve her boyutta oranını korur.
- **AC-2.2** Rol rengi üst çubuktaki baş harfte her rol için aynı kaynaktan gelir.
- **AC-2.3** Ekran dosyalarında marka rengi ve telefon hattı elle yazılmaz, `AppBrand` kullanılır.
- **AC-2.4** Harita telif yazısı her haritada görünür.
- **AC-2.5** Görsel dosyası olmayan yerde boş görsel kutusu görünür; yazılar ve düzen değişmez.
- **AC-2.6** Ortak bileşenler 320 px genişlikte ve 2 kat büyük yazıda taşmaz.

## Kapsam Dışı

Karanlık tema ve kullanıcının renk seçmesi.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-2.1 | `lib/core/theme/app_brand.dart`, `lib/core/theme/role_style.dart` |
| P-2.2 | `lib/widgets/smart_city_logo.dart` |
| P-2.3 | `lib/widgets/app_surfaces.dart` |
| P-2.4 | `lib/widgets/empty_state_view.dart`, `lib/widgets/state_views.dart` |
| P-2.5 | `lib/providers/live_data.dart`, `lib/widgets/now_builder.dart` |
| P-2.6 | `lib/widgets/city_map.dart`, `lib/widgets/phone_call.dart` |
| P-2.7 | `lib/widgets/empty_image_box.dart`, `assets/images/` |
| P-2.8 | `tool/brand/sehircep_logo.svg`, `android/app/src/main/res/`, `ios/Runner/Assets.xcassets/`, `macos/Runner/Assets.xcassets/`, `web/icons/` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/empty_image_box_test.dart`

- AC-2.5 Görsel dosyası yoksa yerinde boş görsel kutusu görünür

`test/startup_screen_test.dart`

- AC-2.1 Logo ortada başlar, adı ve sloganı sağında açılır

`test/user_avatar_test.dart`

- AC-2.2 {rol}: üst çubuktaki baş harf rolün rengindedir
