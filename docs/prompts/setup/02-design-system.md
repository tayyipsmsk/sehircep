# 02 – Tasarım Sistemi

**Amaç:** Bütün ekranların aynı uygulamanın parçası görünmesini sağlayan marka değerlerini, logoyu ve ortak bileşenleri üretmek.

**Bağlam:** P-1.x kurulumu. Tasarım kararları [05 – Arayüz ve Deneyim](../../05-ui-ux-guidelines.md) belgesindedir. Ölçü yazımı [prompt dizininde](../rules/general-rules.md#ölçü-yazımı) açıklanmıştır.

## Promptlar

### P-2.1 – Marka ve tema

```text
// lib/core/theme/app_brand.dart
// Uygulamanın marka bilgileri: ad, slogan, renkler, şehir merkezi ve hatlar. Hepsi yalnızca burada tutulur;
// ekranlar bu değerleri okur.
abstract final class AppBrand {
  static const appName = 'ŞehirCep';
  static const tagline = 'Belediye hizmetleri cebinizde';
  // Şehrin adı; hava durumu gibi yerel bilgilerde görünür.
  static const cityName = 'Şehriniz';
  // Şehir merkezi: hava durumu buraya göre alınır, konum izni verilmediğinde harita burada açılır.
  static const mapCenter = LatLng(39.9208, 32.8541);
  // Cenaze Hizmetleri Hattı.
  static const funeralHotline = '188';
  // Belediye Çağrı Merkezi.
  static const callCenter = '153';
  // Ana marka rengi: butonlar, seçili alanlar, vurgular.
  static const primary = Color(0xFF0C6E73);
  // Koyu marka rengi: başlık şeritleri. Logo kendi renklerini taşır.
  static const primaryDark = Color(0xFF07575E);
  static const ink = Color(0xFF14383B);
  static const muted = Color(0xFF647779);
  // Sayfa zemini; beyaz kartların öne çıkması için hafif renkli.
  static const background = Color(0xFFF1F7F6);
  static const card = Colors.white;
  static const cardBorder = Color(0xFFD8E6E4);
  static const fieldBorder = Color(0xFFD5E1E1);
  static const softTint = Color(0xFFE2F1EE);
}

Ekranlarda renk, uygulama adı, şehir merkezi ya da telefon hattı elle yazılmaz; hep buradan okunur.

lib/core/theme/role_style.dart: rol renkleri ve simgeleri.
- roleColor: systemAdmin 0xFF7A3E8E, unitManager AppBrand.primaryDark, fieldTeam 0xFF977006,
  citizen 0xFF32698A, observer 0xFF5A6B6D
- roleIcon: systemAdmin admin_panel_settings_outlined, unitManager account_tree_outlined,
  fieldTeam engineering_outlined, citizen person_outline_rounded, observer visibility_outlined

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/core/theme/role_style.dart
- Color roleColor(UserRole role) → Kullanıcı türlerinin renk ve simgeleri.
- IconData roleIcon(UserRole role)
```

### P-2.2 – Logo

```text
lib/widgets/smart_city_logo.dart içinde görsel dosyası kullanmadan, CustomPainter ile çizilen
SmartCityLogo({required double size}) bileşenini yaz. Logo, içinde şehir silüeti ve gün batımı olan bir konum
iğnesidir; iğnenin içinden kıvrılan bir yol geçer. Logo kendi renklerini taşır, arayüz renginden bağımsızdır.
static const ink = Color(0xFF0F3D5C).

Koordinatlar 512×512 tasarım alanındadır; çizim sınırı LTRB(108, 66, 404, 462). size yüksekliktir, genişlik
size × 296/396. Çizimi bu sınıra göre ölçekle ve kaydır.
1. İğne yolu: (256,462) → cubicTo(194,383, 108,318, 108,214) → arcToPoint(404,214, yarıçap 148)
   → cubicTo(404,318, 318,383, 256,462) → kapat.
2. Yol: moveTo(258,252); cubicTo(280,264, 286,269, 285,278); cubicTo(284,294, 266,306, 236,324);
   cubicTo(196,345, 150,366, 130,398); lineTo(118,482); lineTo(271,482); cubicTo(243,440, 232,412, 228,394);
   cubicTo(227,376, 240,360, 261,344); cubicTo(290,323, 314,310, 314,291); cubicTo(313,277, 296,265, 266,252); kapat.
3. İğneden yolu çıkar (PathOperation.difference) ve kalan şekille kırp; yol saydam kalır.
4. Gökyüzü: üstten alta doğrusal geçiş 0xFFF9A01B → 0xFFFFD773 (ufuk y=252'de biter).
5. Güneş: merkez (290,186), yarıçap 58, renk 0xFFFFF1C4.
6. Şehir: ink renginde. Zemin dikdörtgeni LTRB(90, 236, 422, 480) ve ufuktan (y=252) yükselen sekiz bina.
   Çatı noktaları:
   (100,218)(124,218)(124,196)(150,196) · (156,166)(186,154) · (192,188)(212,188)
   (216,126)(224,126)(224,112)(238,112)(238,84)(242,84)(242,112)(256,112)(256,126)(264,126)
   (270,174)(298,174) · (304,146)(334,146) · (340,192)(366,202) · (370,220)(412,220)

Uygulama simgesi ve telefonun açılış görseli aynı logodan üretilir (P-2.8).

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/widgets/smart_city_logo.dart
- SmartCityLogo({required double size}) → ŞehirCep logosu: dış hattı konum iğnesi olan şehir silueti, gün doğumu ve
  şehre çıkan yol.
        size: Logonun yüksekliği; genişlik iğnenin oranından hesaplanır.
        static const ink
```

### P-2.3 – Ortak yüzeyler

```text
lib/widgets/app_surfaces.dart:

// lib/widgets/app_surfaces.dart
// Hizmet ekranlarında ortak kullanılan kart, satır ve etiketler. Hizmet ekranlarının sade üst çubuğu: zeminle
// aynı renk, sola hizalı başlık.
PreferredSizeWidget screenAppBar(String title, { List<Widget> actions = const []});
// Beyaz, ince kenarlı içerik kartı.
class AppPanel extends StatelessWidget {
  const AppPanel({required this.child, this.padding = const EdgeInsets.all(16), this.margin = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;  // varsayılan: const EdgeInsets.all(16)
  final EdgeInsetsGeometry margin;  // varsayılan: EdgeInsets.zero
}
// Açık zemin üzerinde turkuaz ikon kutusu.
class TintedIcon extends StatelessWidget {
  const TintedIcon(this.icon, {this.size = 44});
  final IconData icon;
  final double size;  // varsayılan: 44
}
// İkon, etiket ve değerden oluşan bilgi satırı.
class InfoRow extends StatelessWidget {
  const InfoRow({required this.icon, required this.label, required this.value, this.labelWidth = 104});
  final IconData icon;
  final String label;
  final String value;
  final double labelWidth;  // varsayılan: 104
}
// Ekranlardaki "örnek veri" bilgisini gösteren küçük not.
class SampleNote extends StatelessWidget {
  const SampleNote(this.text);
  final String text;
}
// Seçilebilir, yuvarlak kenarlı filtre etiketi.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({required this.label, required this.selected, required this.onSelected, this.icon,
      this.iconColor});
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;
  // Seçili değilken simgenin rengi.
  final Color? iconColor;
}
// Modül giriş ekranlarındaki hizmet kartı. [badge] verilirse kilit ikonuyla (ör. "Giriş gerekir"), [footer]
// verilirse kartın altında gösterilir.
class ServiceCard extends StatelessWidget {
  const ServiceCard({required this.icon, required this.title, required this.subtitle, required this.onTap,
      this.badge, this.status, this.footer});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;
  // Açıklamanın altındaki durum etiketi.
  final Widget? status;
  final Widget? footer;
}

Görünüm:
- screenAppBar: zemin background, gölge yok, başlık sola hizalı, ink/w800.
- AppPanel: tam genişlik, card zemin, 18 yarıçap, 1 px cardBorder.
- TintedIcon: size×size kutu, softTint zemin, yarıçap size×.3, simge primaryDark ve size×.52.
- InfoRow: dikey 6 dolgu; simge 19 primaryDark, boşluk 10, etiket 13 muted (genişlik labelWidth × yazı ölçeği),
  boşluk 8, değer 13.5/w700 ink.
- SampleNote: info_outline_rounded 15 muted + metin 12 muted.
- AppChoiceChip: StadiumBorder; seçili zemin primaryDark ve beyaz yazı, değilse card zemin ve cardBorder kenar;
  yazı 13/w600; onay işareti yok; simge 18.
- ServiceCard: altında 10 boşluk; card zemin, 18 yarıçap, cardBorder; 16 dolgu. Solda TintedIcon 48, boşluk 14,
  başlık 15.5/w800 ink, 3 boşluk, açıklama 12.5 muted; sağda chevron_right_rounded muted. badge varsa
  lock_outline_rounded 14 + 12/w700 primaryDark yazı.
```

### P-2.4 – Ekran durumları

```text
Veri okuyan her ekran dört durumu gösterir: yükleniyor, hata, boş, veri. Bunun için ortak görünümler:

// lib/widgets/empty_state_view.dart
// Liste boş olduğunda gösterilen ikonlu açıklama.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({required this.icon, required this.title, required this.message, this.action});
  final IconData icon;
  final String title;
  final String message;
  // Mesajın altında gösterilen isteğe bağlı düğme.
  final Widget? action;
}
// lib/widgets/state_views.dart
// Sunucudan veri okunan ekranların ortak yükleniyor ve hata görünümleri. Ortada dönen gösterge ve açıklama.
class LoadingView extends StatelessWidget {
  const LoadingView({this.message = 'Yükleniyor…'});
  final String message;  // varsayılan: 'Yükleniyor…'
}
// Veri okunamadığında açıklama ve "Tekrar dene" düğmesi.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({required this.message, required this.onRetry, this.title = 'Bilgiler yüklenemedi'});
  final String title;  // varsayılan: 'Bilgiler yüklenemedi'
  final String message;
  final VoidCallback onRetry;
}
// İçeriğin üstünde duran dar hata şeridi; içerik görünmeye devam eder.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
}

- EmptyStateView: dolgu yatay 32 dikey 40, ortalı; softTint daire içinde (16 dolgu) 32'lik primaryDark simge;
  14 boşluk; başlık 16/w800 ink; 6 boşluk; mesaj muted, satır yüksekliği 1.4; 12 boşluk; action.
- LoadingView: 28'lik CircularProgressIndicator (kalınlık 3, primary), 14 boşluk, mesaj 14 muted; dolgu 32/48.
- ErrorRetryView: EmptyStateView + cloud_off_rounded + FilledButton.tonalIcon "Tekrar dene" (refresh_rounded 19).
- ErrorBanner: zemin 0xFFFBEAE9, 14 yarıçap, cloud_off_rounded 19 renk 0xFFB3261E, mesaj 12.5 ink,
  sağda TextButton "Tekrar dene". Eldeki veri ekranda kalırken yenileme başarısız olursa kullanılır.
```

### P-2.5 – Canlı veri ve zaman

```text
// lib/providers/live_data.dart
// Canlı akan bir verinin ekrandaki durumu: yükleniyor, hata ya da veri. Oluşturulunca dinlemeye başlar;
// [dispose] dinlemeyi bitirir.
class LiveData<T> extends ChangeNotifier {
  LiveData(this._open);
  final Stream<T> Function() _open;
  // Son gelen veri; ilk veri gelene kadar `null`.
  T? get value => _value;
  // Kullanıcıya gösterilecek hata açıklaması.
  String? get error => _error;
  bool get loading => !_hasValue && _error == null;
  // Hatadan sonra yeniden bağlanır.
  void retry();
}
Kurucu akışı açan işlevi alır ve hemen dinler. Hata gelince önceki value silinmez. Hata AppFailure ise mesajı,
değilse "Bilgiler yüklenemedi. Lütfen tekrar deneyin." yazılır.

// lib/widgets/now_builder.dart
// Ekran açık kaldıkça saati izler; bekleme süreleri eskimez, otobüsler ilerler, süresi dolan durum kalkar.
class NowBuilder extends StatefulWidget {
  const NowBuilder({this.every = const Duration(seconds: 15), required this.builder});
  // Hareket eden otobüslerin yenilenme sıklığı.
  static const live = Duration(seconds: 1);
  // Testler günün belli bir saatini denesin diye değiştirilir.
  static DateTime Function() clock = DateTime.now;
  // Zamana bağlı ekranların kullandığı saat.
  static DateTime now() => clock();
  final Duration every;  // varsayılan: const Duration(seconds: 15)
  final Widget Function(BuildContext context, DateTime now) builder;
}
Zamana bağlı ekranlar (varış süreleri, durum halkaları, nöbetçi eczaneler) saati DateTime.now() yerine
NowBuilder.now() ile okur; böylece testler günün belirli bir saatini deneyebilir.
```

### P-2.6 – Harita ve telefonla arama

```text
// lib/widgets/city_map.dart
// dışa aktarır (export): package:flutter_map/flutter_map.dart show CameraFit, MapCamera, MapController, Marker, MarkerLayer, Polyline, PolylineLayer
// OpenStreetMap haritası. Harita sunucusu ücretsizdir; kullanım şartları gereği uygulama kendini tanıtır,
// indirilen parçaları telefonda saklar ve haritanın üstünde telif yazısını her zaman gösterir.
class CityMap extends StatelessWidget {
  const CityMap({required this.center, this.zoom = 14.5, this.fit, this.controller, this.interactive = true,
      this.layers = const [], this.onTap, this.onMoved, this.onReady});
  final LatLng center;
  final double zoom;  // varsayılan: 14.5
  // Verilirse harita [center] ve [zoom] yerine bu alanı gösterecek biçimde açılır.
  final CameraFit? fit;
  final MapController? controller;
  // `false` ise harita yalnızca önizlemedir; kaydırılamaz.
  final bool interactive;  // varsayılan: true
  final List<Widget> layers;  // varsayılan: const []
  final VoidCallback? onTap;
  // Kullanıcı haritayı kaydırdıkça yeni merkezi verir.
  final ValueChanged<LatLng>? onMoved;
  final VoidCallback? onReady;
  // Testler harita parçalarını internetten indirmesin diye kapatılır.
  static bool tilesEnabled = true;
}
// Ucu [point] noktasını gösteren harita iğnesi.
Marker pinMarker(LatLng point, {Color color = const Color(0xFFC44843)});
// Kullanıcının bulunduğu yeri gösteren mavi nokta.
Marker userMarker(LatLng point);
// Harita zemininde okunaklı kalsın diye beyaz kenarlı iğne.
class MapPin extends StatelessWidget {
  const MapPin({required this.color, this.size = 38});
  final Color color;
  final double size;  // varsayılan: 38
}
// Bildirimin yerini gösteren küçük harita önizlemesi.
class MapPreview extends StatelessWidget {
  const MapPreview({required this.point, this.height = 150});
  final LatLng point;
  final double height;  // varsayılan: 150
}
// Haritanın üstündeki yuvarlak düğme.
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({required this.icon, required this.tooltip, required this.onPressed, this.busy = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool busy;  // varsayılan: false
}
// Yol tarifini açar; açılamazsa kullanıcıya bildirir.
Future<void> openDirections(BuildContext context, LatLng destination);

- Parça adresi https://tile.openstreetmap.org/{z}/{x}/{y}.png; istek başlığında User-Agent
  "SehirCep/1.0 (com.sehircep.app)" (web'de gönderilmez); paketin kendi NetworkTileProvider'ı kullanılır, ek önbellek
  yazılmaz. CityMap.tilesEnabled testlerde false yapılır, o zaman yalnızca zemin rengi görünür. Yakınlaştırma 4–19, döndürme kapalı, zemin 0xFFE9EFEC.
- Sol üstte her zaman "© OpenStreetMap katkıda bulunanlar" yazar (10 punto, yarı saydam beyaz zemin);
  dokununca https://www.openstreetmap.org/copyright açılır.
- MapPin: location_on simgesi; altında 5 px büyük beyaz kopyası, ortasında beyaz daire. pinMarker 40×40,
  ucu noktayı gösterir (Alignment.topCenter). userMarker 22×22 daire, 0xFF2F6FB0, 3 px beyaz kenar, ekran
  okuyucu adı "Konumunuz".
- MapPreview: 14 yarıçap, yakınlaştırma 16, kaydırılamaz. MapRoundButton: beyaz daire, yükselti 3; busy iken
  20'lik gösterge.
- openDirections: DirectionsService ile yol tarifi açar; açılamazsa "Harita uygulaması açılamadı." bildirimi.

lib/widgets/phone_call.dart – callPhone(context, number, name): PhoneService.dial; açılamazsa
"Arama ekranı açılamadı. {name}: {number}" bildirimi.

"OpenStreetMap" kaynak etiketinin zemini 0xDDFFFFFF.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/widgets/phone_call.dart
- Future<void> callPhone(BuildContext context, String number, { required String name}) → Telefonun arama ekranını
  açar; açılamazsa numarayı gösterir.
```

### P-2.7 – Görsel yerleri

```text
Logo dışında hiçbir görsel bu belgelerle verilmez. Uygulamada görsel gelecek 19 yer vardır; dosya adı, boyutu ve
kullanıldığı yer aşağıdaki tablodadır. Görsel üretme ve internetten indirme: dosya yoksa o yerde boş görsel kutusu
görünür. Kendi görselini kullanmak isteyen, dosyayı tablodaki adla assets/images/ klasörüne koyar; kod değişmez.

- pubspec.yaml'da dosyalar tek tek değil, klasör olarak bildirilir: assets/images/. Klasör boşken de bulunmalıdır (.gitkeep).
// lib/widgets/empty_image_box.dart
// Görsel dosyası bulunmayan yerde görünen boş görsel kutusu. Bulunduğu alanı doldurur; ekran okuyucuya
// okutulmaz.
class EmptyImageBox extends StatelessWidget {
  const EmptyImageBox({this.color = AppBrand.softTint, this.iconColor = AppBrand.muted, this.alignment =
      Alignment.center});
  final Color color;  // varsayılan: AppBrand.softTint
  final Color iconColor;  // varsayılan: AppBrand.muted
  // Simgenin yeri; üstünde yazı olan görselde yazıya değmesin diye verilir.
  final Alignment alignment;  // varsayılan: Alignment.center
}
- EmptyImageBox bulunduğu alanı doldurur: color zemininde, image_outlined 36 (iconColor); yeri alignment'tır, varsayılanı
  ortasıdır. Çerçeve ve yazı yoktur.
  ExcludeSemantics içindedir; anlamı yanındaki yazı taşır.
- Görseller Image.asset ile, tablodaki yolla çağrılır; errorBuilder boş görsel kutusunu verir:
  · içerik görselleri (P-7.4 ContentImage): const EmptyImageBox()
  · ulaşım üst görseli (P-15.2): const EmptyImageBox(alignment: Alignment(.6, 0)); simge soldaki yazıya değmez
  · ulaşım kartının zemini (P-15.5): EmptyImageBox(color: AppBrand.primaryDark, iconColor: Colors.white38); kartın beyaz
    yazıları üstünde kalır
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
Logonun özgün SVG dosyası tool/brand/sehircep_logo.svg:

<svg xmlns="http://www.w3.org/2000/svg" viewBox="108 66 296 396" width="296" height="396">
  <title>ŞehirCep</title>
  <defs>
    <linearGradient id="sky" gradientUnits="userSpaceOnUse" x1="0" y1="66" x2="0" y2="252">
      <stop stop-color="#F9A01B"/>
      <stop offset="1" stop-color="#FFD773"/>
    </linearGradient>
    <mask id="road" maskUnits="userSpaceOnUse" x="90" y="60" width="332" height="430">
      <rect x="90" y="60" width="332" height="430" fill="#fff"/>
      <path fill="#000" d="M258 252C280 264 286 269 285 278C284 294 266 306 236 324C196 345 150 366 130 398L118 482H271C243 440 232 412 228 394C227 376 240 360 261 344C290 323 314 310 314 291C313 277 296 265 266 252Z"/>
    </mask>
    <clipPath id="pin">
      <path d="M256 462C194 383 108 318 108 214A148 148 0 0 1 404 214C404 318 318 383 256 462Z"/>
    </clipPath>
  </defs>
  <g clip-path="url(#pin)">
    <g mask="url(#road)">
      <rect x="108" y="66" width="296" height="200" fill="url(#sky)"/>
      <circle cx="290" cy="186" r="58" fill="#FFF1C4"/>
      <path fill="#0F3D5C" d="M90 236H100V218H124V196H150V236H156V166L186 154V236H192V188H212V236H216V126H224V112H238V84H242V112H256V126H264V236H270V174H298V236H304V146H334V236H340V192L366 202V236H370V220H412V236H422V480H90Z"/>
    </g>
  </g>
</svg>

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
