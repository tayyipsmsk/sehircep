# 15 – Ulaşım & Akıllı Durak

**Amaç:** Hatları, durakları, sefer saatlerinden hesaplanan geliş sürelerini ve yoldaki otobüsleri göstermek; vatandaşın ulaşım kartını hesabında tutmak.

**Bağlam:** P-3.4 modelleri (geliş ve konum hesabı orada), P-2.5 NowBuilder, P-2.6 CityMap. Gereksinimler: FR-7.1 – FR-7.5, BR-7, BR-8. Hatlar misafire açıktır; kart giriş ister.

## Promptlar

### P-15.1 – Depolar

```text
// lib/repositories/transit_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/transit.dart
// Duraklar (`transit_stops`) ve hatlar (`transit_lines`). Şehir verisidir; giriş yapmadan okunur, uygulamadan
// değiştirilemez.
abstract class TransitRepository {
  static TransitRepository instance = FirestoreTransitRepository();
  // Tüm duraklar ada, hatlar numaraya göre.
  Future<TransitNetwork> fetchNetwork();
}
Duraklar ada, hatlar numaraya göre okunur. Durağı bulunmayan sıra atlanır; iki duraktan az ya da sıklığı olmayan hat
listeye alınmaz.

// lib/repositories/transit_card_repository.dart
// dışa aktarır (export): core/app_failure.dart, models/transit_card.dart
// Ulaşım kartı (`transit_cards`) ve kart hareketleri (`card_transactions`). Yalnızca kartı ekleyen vatandaş
// görür. Kart sistemi deneme amaçlıdır: bakiye yüklemede gerçek ödeme alınmaz, banka bilgisi istenmez.
abstract class TransitCardRepository {
  static TransitCardRepository instance = FirestoreTransitCardRepository();
  // Vatandaşın hesabındaki kart; eklenmemişse `null`.
  Stream<TransitCard?> watchCard(String ownerId);
  // Karttaki son hareketler, yeniden eskiye.
  Stream<List<CardTransaction>> watchTransactions(TransitCard card);
  // Kartı hesaba ekler. Daha önce kaldırılan kart bakiyesi ve hareketleriyle geri gelir; yeni kartın bakiyesi
  // sıfırdır.
  Future<void> addCard(String number, {required String ownerId});
  // Kartı hesaptan kaldırır; bakiyesi kartta kalır.
  Future<void> removeCard(String id);
  // [amount] kuruş yükler ve hareketi kaydeder.
  Future<void> topUp(String id, int amount);
}
Kart belgesi {kullanıcı}_{numara}. watchCard: sahibi ve active true olan tek kart. watchTransactions: son 20 hareket.
addCard: belge varsa yalnızca active true yapılır, yoksa 0 bakiyeyle oluşturulur. removeCard: active false. topUp: işlem
içinde karttaki bakiye okunur, TransitCard.topUpProblem denetlenir, bakiye ve hareket birlikte yazılır. Kart yoksa "Kart
hesabınızda bulunamadı."
Var olmayan kart belgesi işlem içinde okunabilir (P-4.6 get kuralı kimliğe bakar). active değişikliğinde updatedAt de yazılır.

Hat belgesindeki stops sırası {stopId, minutes} öğelerindendir. transit_cards: updatedAt ve lastTransactionId; card_transactions:
cardId, ownerId, type, amount, line, createdAt.
```

### P-15.2 – Ulaşım girişi ve ortak bileşenler

```text
lib/screens/transport/transport_widgets.dart:
- transportAppBar(title); transportButtonStyle (primaryDark, 15 dikey dolgu, 15/w800, 14 yarıçap);
  transportSearchDecoration(hint).
- TransitNetworkView(builder): ağı bir kez okur; yükleniyor, hata ve "Henüz hat bilgisi yok" / "Hatlar ve duraklar
  eklendiğinde burada görünür." durumlarını yönetir.
- waitLabel(time, now): 1 dakikadan az "Şimdi", 60'tan az "{n} dk", yoksa saat. waitDetail: 60 dakika ve üstünde gün adı,
  değilse "sonraki 14.35". WaitTime: 18/w900 primaryDark + 11.5 muted.
- TransportLineBadge(number, size 48): primaryDark kare, yarıçap size*.28, yazı size*.36/w900 beyaz.
- TransportSegmented(first, second): iki seçenekli geçiş, yüksekliği yazının boyuyla belirlenir (en küçük
  yükseklik verilmez); TransportInfoChip(icon, text): softTint, 12/w700.

lib/screens/transport/transport_screen.dart – TransportScreen({onMap, onReport, onRequests, onProfile}), başlık "Ulaşım &
Akıllı Durak".
- 140 yükseklikte transport_hero görsel yeri (P-2.7), üzerinde "Şehir içi ulaşım için ihtiyacınız olan her şey" 19/w800 (sol %55).
- "Hizmetler" altında ServiceCard'lar: "Hatlar" (route_rounded, "Güzergâhları, durakları ve sefer saatlerini
  inceleyin."), "Duraklar" (directions_bus_outlined, "Durağınızı seçin, gelen otobüsleri ve varış sürelerini görün."),
  "Ulaşım Kartım" (credit_card_rounded, "Kartınızı ekleyin, bakiye yükleyin ve son işlemlerinizi görün."; misafirde
  "Giriş gerekir"; kart varsa altında "Kart •••• 1234" ve "Bakiye").
- Ana sayfadakiyle aynı alt çubuk; düğmeleri önce Ulaşım ekranını kapatır (pop), sonra verilen geri çağrıyı çalıştırır.
waitLabel: saniyeler atılarak dakika farkı; 1'den az "Şimdi", 60'tan az "{n} dk", üstü saat. waitDetail: ilk otobüse 60
dakika ya da daha çok varsa nearDay, değilse "sonraki {saat}" (ikinci sefer yoksa boş).

Simgeler: arama search_rounded; kart özeti directions_bus_filled_rounded; alt çubuk home_outlined ve add_rounded.
Alt çubukta ayrıca map_outlined, format_list_bulleted_rounded ve person_outline_rounded.
Alt çubuk simgeleri 25, ortadaki düğme 52x52 ve add_rounded 34.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/transport/transport_screen.dart
- TransportScreen({required VoidCallback onMap, required VoidCallback onReport, required VoidCallback onRequests,
  required VoidCallback onProfile}) → Ulaşım modülünün giriş ekranı: hatlar, duraklar ve ulaşım kartı.
lib/screens/transport/transport_widgets.dart
- PreferredSizeWidget transportAppBar(String title) → Ulaşım ekranlarında ortak kullanılan parçalar.
- transportButtonStyle (değeri yerleşim dosyasında) → Ulaşım ekranlarındaki ana düğmenin görünümü.
- TransitNetworkView({required Widget Function(BuildContext context, TransitNetwork network) builder}) → Durakları ve
  hatları yükler; yüklenirken, hata olduğunda ve kayıt yokken ortak görünümleri gösterir.
- String waitLabel(DateTime time, DateTime now) → Otobüsün gelişine kalan süre: "Şimdi", "6 dk"; bir saat ve sonrası
  için saat, ör. "18.40".
- String waitDetail(List<DateTime> times, DateTime now) → waitLabel altındaki açıklama: sonraki otobüsün saati; ilk
  otobüs bir saatten uzaksa günü.
- WaitTime({required List<DateTime> times, required DateTime now}) → Otobüsün gelişine kalan süre ve altında sonraki
  sefer.
- InputDecoration transportSearchDecoration(String hint) → Arama kutusunun görünümü.
- TransportLineBadge(String number, {double size = 48}) → Hat numarasını gösteren turkuaz kutu, ör. "101".
- TransportSegmented({required String first, required String second, required bool secondSelected, required
  ValueChanged<bool> onChanged}) → İki seçenekli düğme grubu (Gidiş / Dönüş, Duraklar / Sefer Saatleri).
- TransportInfoChip({required IconData icon, required String text}) → Küçük bilgi etiketi, ör. "3 durak" veya "Her 15
  dk".
```

### P-15.3 – Hatlar, hat ayrıntısı ve yoldaki otobüsler

```text
lib/screens/transport/transport_map.dart:
- fitPoints, showsPoints; MapScrollPage(above, map, below): harita sayfanın içinde kaydırılabilir; parmak haritadayken
  sayfa kaymaz. Harita 18 yarıçaplı.
- routeLayer: 5 kalınlık primaryDark çizgi, 2 beyaz kenar. routeDot: uçlar 18 dolu, aradakiler 13 beyaz. stopLabel: beyaz
  etiket 11.5/w800. busColor 0xFFB85C00; busMarker: 62x26 turuncu hap, otobüs simgesi ve hat numarası 12/w900. stopPin:
  28'lik daire, seçilince 36; inişte flag_rounded.

lib/screens/transport/live_buses.dart: BusLayer (saniyelik yenilenir, dokunmaya kapalı), BusStatus ("{n} otobüs yolda" /
"Şu anda yolda otobüs yok"), BusIcon, approachLabel ("{durak} durağına 4 dk" / "{durak} durağına varıyor").
Otobüsün yeri canlı GPS değildir; TransitLine.busesAt ile sefer saatinden hesaplanır.

lib/screens/transport/transport_lines_screen.dart – TransportLinesScreen, başlık "Hatlar". Arama "Hat numarası, güzergâh
veya durak"; not "Örnek hatlar ve sefer saatleri gösterilmektedir."; kartta rozet, hat adı 15.5/w800, "{ilk} → {son}", "{n}
durak", "Her {n} dk". Boşken "Hat bulunamadı" / "Hat numarasını ya da durak adını kontrol edip yeniden deneyin."

lib/screens/transport/transport_line_detail.dart – TransportLineDetailScreen(line, initialReturnTrip), başlık "Hat
Detayı". Yukarıdan aşağıya:
1. Rozet 54, ad, yön, etiketler (durak sayısı, sıklık, "06.30 – 23.00").
2. "Gidiş" / "Dönüş".
3. Harita (280): güzergâh, duraklar, uç durak adları, yoldaki bütün otobüsler; "Hattın tamamını göster".
4. BusStatus. 5. "Sıradaki kalkış" / "{durak} durağından" ve WaitTime.
6. "Duraklar" / "Sefer Saatleri": durak zaman çizgisi (uçlarda "Kalkış durağı" / "Son durak", ilk otobüsün süresi ve
   saati), otobüsler bulundukları iki durak arasında turuncu satırla; not "Süreler, durağa gelecek ilk otobüse göredir.
   Süreler ve otobüslerin yeri sefer saatlerinden hesaplanır." Sefer saatlerinde "İlk sefer", "Son sefer", "Sıklık",
   "Kalkış: {durak} · Her gün", saat başına dakikalar, "Örnek sefer saatleri gösterilmektedir."
Otobüse dokununca bir şey olmaz; takip kipi yoktur.
MapScrollPage: parmak haritaya basılıyken sayfanın kaydırma fiziği NeverScrollable olur. showsPoints: noktaların tamamı, kenar
boşlukları düşüldükten sonra haritada görünüyorsa true.
Harita kenar boşlukları: sol 34, üst 52, alt 26, sağ right (varsayılan 34). fitPoints ve showsPoints aynı boşluğu kullanır.
Hat Detayı haritası line.route duraklarının konumlarıyla fitPoints(..., right: 70) kullanır; "Hattın tamamını göster" aynı sığdırmayı
yineler.
typedef BusesAt = List<MovingBus> Function(DateTime now) (live_buses.dart). approachLabel: waitLabel "Şimdi" ise "{durak} durağına
varıyor", değilse "{durak} durağına {waitLabel}". BusLayer dokunmayı altındaki durağa geçirir (IgnorePointer).

Simgeler: durak sayısı place_outlined, sıklık schedule_rounded, çalışma saatleri wb_twilight_rounded, sıradaki kalkış
departure_board_rounded, tamamını göster zoom_out_map_rounded, sonuç yok search_off_rounded. Haritanın ekran okuyucu adı
"Güzergâh haritası"; otobüsünki "{hat} numaralı otobüs, sıradaki durak {ad}".
Otobüs simgesi directions_bus_rounded. Gölgeler: durak adı 0x30000000, durak iğnesi 0x40000000 (4 bulanıklık),
otobüs 0x55000000 (5 bulanıklık).

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/transport/transport_lines_screen.dart
- TransportLinesScreen() → Hat listesi; numara, güzergâh veya durak adıyla aranır.
lib/screens/transport/transport_line_detail.dart
- TransportLineDetailScreen({required TransitLine line, bool initialReturnTrip = false}) → Bir hattın güzergâhı,
  yoldaki otobüsleri, durakları ve sefer saatleri.
        initialReturnTrip: Durak ekranından dönüş yönündeki bir hat açıldığında `true` olur.
lib/screens/transport/transport_map.dart
- CameraFit fitPoints(List<LatLng> points, { double right = 34, double maxZoom = 15}) → Verilen noktaların tamamını
  gösteren görünüm.
- bool showsPoints(MapCamera camera, List<LatLng> points, {double right = 34}) → Noktaların tamamı, işaretleri
  kesilmeden haritada görünüyor mu?
- MapScrollPage({required List<Widget> above, required Widget map, required List<Widget> below}) → Ortasında harita
  olan, kaydırılabilir ekran.
- PolylineLayer routeLayer(List<TransitStop> stops) → Durakları sırayla birleştiren çizgi.
- Marker routeDot(TransitStop stop, {required bool end}) → Güzergâh üzerindeki küçük durak noktası.
- Marker stopLabel(TransitStop stop) → Durağın üstünde duran ad etiketi.
- const busColor = Color(0xFFB85C00) → Otobüslerin rengi; duraklardan ve güzergâhtan ayrılır.
- Marker busMarker(MovingBus bus) → Yoldaki otobüs: hat numarası ve otobüs simgesi.
- Marker stopPin(TransitStop stop, { required bool selected, required bool isDestination, required VoidCallback
  onTap}) → Haritada dokunularak seçilen durak.
lib/screens/transport/live_buses.dart
- BusLayer(BusesAt busesAt) → Haritada her saniye ilerleyen otobüsler.
- BusStatus({required BusesAt busesAt, required String countLabel, required String emptyLabel}) → Haritanın altındaki
  bilgi: kaç otobüs yolda ya da yaklaşıyor.
        countLabel: Otobüs sayısının yanındaki yazı, ör. "otobüs yolda".
- BusIcon({double size = 30, bool active = true}) → Otobüslerin listelerdeki simgesi.
- String approachLabel(MovingBus bus, DateTime now) → Otobüsün sıradaki durağa uzaklığı, ör. "Kızılay durağına 2 dk".
```

### P-15.4 – Duraklar

```text
lib/screens/transport/transport_stops_screen.dart – TransportStopsScreen, başlık "Duraklar".
- En üstte iki alan: "Biniş durağı" ve "İniş durağı (isteğe bağlı)"; boşken "Durak seçin", temizleme düğmesi, sağda
  aşağı ok. Dokununca durak listesi açılır. Altında yönlendirme: "Listeden veya haritadan biniş durağını seçin." /
  "… iniş durağını seçin." / "Durakları listeden veya haritadan değiştirebilirsiniz."
- Harita (300): bütün duraklar, seçili duraklar adıyla, iniş seçilince aradaki güzergâh, yaklaşan otobüsler. "En yakın
  durağı seç" konumla biniş durağını seçer: "Size en yakın durak: {ad} ({uzaklık})".
- Aynı durak iki alana seçilirse "Biniş ve iniş durakları farklı olmalı."
- Biniş seçilince düğme beklemeden: "{n} otobüs yaklaşıyor" / "Şu anda yaklaşan otobüs yok" ve "Gelen Otobüsler" paneli
  ("{durak} durağı", "Yol Tarifi"): her satırda hat rozeti, ad, yön, WaitTime, altında yaklaşan otobüsler "Sıradaki durak:
  {ad}" ve süre. Satır, hattı o yönle açar. İniş seçiliyse yalnızca o yöne gidenler. Hat yoksa "Bu duraklar arasında hat
  yok" / "Başka bir iniş durağı seçin ya da yalnızca biniş durağıyla arayın." Not: "Süreler ve otobüslerin yeri sefer
  saatlerinden hesaplanır; trafiğe göre değişebilir."
- Seçim yokken: "Biniş durağını seçince o durağa gelen otobüsler burada listelenir ve haritada görünür. İniş durağı da
  seçerseniz yalnızca o yöne gidenler listelenir."

lib/screens/transport/stop_list_sheet.dart – showStopListSheet: ekranın %72'si (klavye açıkken tamamı), "Biniş Durağı
Seçin" / "İniş Durağı Seçin", "Durak ara", görünür kaydırma çubuklu liste; durak adı 15/w700 ve "Hatlar: 101, 102".
Diğer alanda seçili durak listede yer almaz. Sonuç yoksa "Bu adla bir durak bulunamadı."
Haritada bir durağa dokununca seçili alan (_selectDestination) dolar: başta biniş; biniş seçilince,
iniş boşsa iniş. Biniş temizlenince seçili alan yeniden biniş olur; iniş temizlenince değişmez. Alana dokunmak onu
seçili yapar ve durak listesini açar; listede öbür alanın durağı seçilemez. İletiler SnackBar'dır. Seçimden sonra durak,
güzergâh ve yaklaşan otobüsler görünecek biçimde harita kayar (sağ boşluk 84). Güzergâh yokken hepsi zaten görünüyorsa harita oynamaz,
görünmüyorsa en çok o anki yakınlıkla sığdırılır (yakınlaşılmaz ki öbür duraklar da seçilebilsin); güzergâh varken en çok 15. En yakın durak iniş durağıyla
aynıysa iniş boşaltılır. Güzergâh, ilk gelen hattın iki durak arasındaki parçasıdır; ters yöndeki hat listeye girmez.

Yönlendirme metinleri tam hâliyle: "Listeden veya haritadan biniş durağını seçin.", "Listeden veya haritadan iniş durağını
seçin." Simgeler: ok keyboard_arrow_down_rounded, temizleme close_rounded, en yakın durak near_me_rounded, yol tarifi
directions_outlined, hat yok alt_route_rounded, listede seçili durak check_rounded.
Durak simgesi directions_bus_rounded.
Gelen otobüs satırında hat rozeti 42.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/transport/transport_stops_screen.dart
- TransportStopsScreen() → Biniş (ve isteğe bağlı iniş) durağı seçilerek gelen hatlar listelenir.
lib/screens/transport/stop_list_sheet.dart
- Future<TransitStop?> showStopListSheet(BuildContext context, { required String title, required TransitNetwork
  network, TransitStop? selected, TransitStop? excluded}) → Kaydırılabilir durak listesi.
```

### P-15.5 – Ulaşım Kartım

```text
lib/widgets/transit_card_visual.dart – TransitCardVisual(number, balanceLabel): zemini transit_card_bg görsel yeri olan (P-2.7) 1.7 oranlı kart;
"Ulaşım Kartım", "Deneme kartı" etiketi (0xFFADE5D5 / 0xFF07554C), gizlenmiş numara 17/w800, bakiye 19/w800. Yazı
büyüdükçe kart uzar.

lib/screens/transport/transit_card_screen.dart – TransitCardScreen(ownerId), başlık "Ulaşım Kartım".
- Kart yoksa transit_card_empty görsel yeri (yükseklik 180, P-2.7), "Henüz kart eklenmedi", "Ulaşım kartınızı ekleyerek bakiyenizi ve son
  işlemlerinizi görüntüleyin.", "Kart Ekle", "Kart sistemi deneme amaçlıdır; yeni kartın bakiyesi sıfırdır."
- Kart varsa görsel, "Bakiye Yükle" ve "Kartı Kaldır", "Son İşlemler" ("Bakiye yükleme" / "Mobil uygulama", +tutar yeşil
  0xFF398B61; "Biniş"), boşken "Henüz işlem yok" / "Bakiye yüklediğinizde işlemleriniz burada listelenir."; not "Kart
  sistemi deneme amaçlıdır; yüklemelerde gerçek ödeme alınmaz."
- Kaldırma onayı: "{numara} numaralı kart hesabınızdan kaldırılacak. Bakiyesi kartta kalır; aynı numarayla yeniden
  eklerseniz geri gelir." Sonuç "Kart hesabınızdan kaldırıldı."

lib/screens/transport/transit_card_sheets.dart (ikisi de sonuç metnini döndürür; hata pencerenin içinde yazılır):
- showAddCardSheet: "Kart Ekle", "Ulaşım kartınızın üzerindeki 10 haneli numarayı yazın.", "Kart numarası" (yalnızca
  rakam, sayaç "0/10"), "Banka kartı numaranızı yazmayın; istenmez.", "Kartı Ekle". Eksikse "Kart numarası 10 haneli
  olmalıdır."; başarıda "Kartınız hesabınıza eklendi."
- showTopUpSheet: "Bakiye Yükle", "Şu anki bakiyeniz {tutar}.", 50, 100 (seçili), 200, 500 ₺; "Başka tutar" ("10 – 1000");
  "Bu bir deneme yüklemesidir. Gerçek ödeme alınmaz, banka kartı bilgisi istenmez."; düğme "{tutar} Yükle" ya da "Tutar
  Seçin"; başarıda "Kartınıza {tutar} yüklendi."
"Başka tutar" yazılınca hazır tutarların seçimi kalkar; alan boşalınca tutar da boş kalır ("Tutar Seçin", düğme kapalı). Hazır
tutara dokunmak alanı temizler. Sınır dışı tutarda topUpProblem metni düğmeye basınca gösterilir.

Yüklenirken "İşlemler yükleniyor…". Simgeler: kart ekle add_card_rounded, işlem satırında yükleme account_balance_wallet_outlined ve biniş
directions_bus_outlined (38), kaldır
credit_card_off_outlined, işlem yok receipt_long_outlined; kart görselinde directions_bus_filled_rounded ve
contactless_rounded.
Boş kart görseli 180 yükseklikte. Kart üzerinde numara ile bakiye arasında 175 genişlikte beyaz %38 ince çizgi.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/transport/transit_card_screen.dart
- TransitCardScreen({required String ownerId}) → Vatandaşın ulaşım kartı: ekleme, bakiye yükleme, hareketler ve
  kaldırma.
lib/screens/transport/transit_card_sheets.dart
- Future<String?> showAddCardSheet(BuildContext context, String ownerId) → Ulaşım kartı ekleme ve bakiye yükleme
  pencereleri.
- Future<String?> showTopUpSheet(BuildContext context, TransitCard card)
lib/widgets/transit_card_visual.dart
- TransitCardVisual({required String number, required String balanceLabel}) → Ulaşım kartının görünümü: numarasının
  sonu ve bakiyesi.
        number: "•••• 1234" biçiminde.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/15-transportation.md](../screens/15-transportation.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-15.1** Geliş saatleri kalkış ve durak süresinden doğru hesaplanır.
- **AC-15.2** Yoldaki bütün otobüsler haritada ve durak listesinde aynı yerde görünür.
- **AC-15.3** Biniş ve iniş durağı listeden, haritadan ya da konumla seçilir; uygun hatlar listelenir.
- **AC-15.4** Kart eklenir, bakiye yüklenir, kaldırılıp geri eklenir; gerçek ödeme alınmaz.
- **AC-15.5** Hatlar aranır; yükleniyor, hata ve boş durumları vardır.

## Kapsam Dışı

Canlı GPS verisi, gerçek ödeme, aktarmalı yol planı.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-15.1 | `lib/repositories/transit_repository.dart`, `lib/repositories/transit_card_repository.dart` |
| P-15.2 | `lib/screens/transport/transport_screen.dart`, `lib/screens/transport/transport_widgets.dart` |
| P-15.3 | `lib/screens/transport/transport_lines_screen.dart`, `lib/screens/transport/transport_line_detail.dart`, `lib/screens/transport/transport_map.dart`, `lib/screens/transport/live_buses.dart` |
| P-15.4 | `lib/screens/transport/transport_stops_screen.dart`, `lib/screens/transport/stop_list_sheet.dart` |
| P-15.5 | `lib/screens/transport/transit_card_screen.dart`, `lib/screens/transport/transit_card_sheets.dart`, `lib/widgets/transit_card_visual.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/live_buses_test.dart`

- AC-15.2 Hattaki bütün otobüsler haritada ve duraklarda görünür
- AC-15.2 Otobüsler zamanla ilerler, varan iner, kalkan eklenir
- AC-15.2 Otobüse dokununca bir şey olmaz, harita yerinde kalır
- AC-15.2 Harita kaydırılır, düğme hattın tamamını yeniden gösterir
- AC-15.2 Yön değişince öbür yöndeki otobüsler görünür
- AC-15.2 Gece yolda otobüs yoksa bu yazar, ilk sefer görünür
- AC-15.2 Duraklarda biniş durağına yaklaşan bütün otobüsler görünür
- AC-15.2 Uzaktan gelen otobüs de haritaya sığar
- AC-15.2 Otobüsün altında kalan durak yine seçilebilir
- AC-15.2 Küçük ekranda ve büyük yazıda taşmaz

`test/sign_out_test.dart`

- AC-15.4 Ulaşım kartı onu ekleyen hesaba aittir

`test/stops_screen_test.dart`

- AC-15.3 Tek biniş durağı için gelen hatlar varış süresiyle gösterilir
- AC-15.3 Aradaki durakta hatlar iki yönde listelenir
- AC-15.3 İniş durağı seçimi uygun hattı süzer, satır hattı açar
- AC-15.3 Aynı durak reddedilir ve ters yön belirtilir
- AC-15.3 Alanlar üstte durur, oka dokununca duraklar listelenir
- AC-15.3 Uzun durak listesi kaydırılır, son durak seçilebilir
- AC-15.3 Listede durak aranır; olmayan durak için bilgi verilir
- AC-15.3 Liste vazgeçilince kapanır, durak haritadan seçilir
- AC-15.3 Küçük ekranda, büyük yazıda ve klavye açıkken taşmaz
- AC-15.3 Konuma en yakın durak biniş durağı olur
- AC-15.3 Konum alınamazsa nedeni söylenir, durak elle seçilir

`test/transport_card_test.dart`

- AC-15.4 Kart eklenir, bakiye yüklenir, kart kaldırılıp geri eklenir
- AC-15.4 Başka tutar yazılır, sınır dışındaki tutar yüklenmez
- AC-15.4 Yükleme kaydedilemezse pencere açık kalır, bakiye değişmez
- AC-15.4 Kart okunamazsa hata ve tekrar deneme gösterilir

`test/transport_screen_test.dart`

- AC-15.1 Geliş saatleri: durağa gelenler yakınlığa göre, iniş seçilince tek yönde
- AC-15.1 Sefer çizelgesi ilk ve son seferi kapsar
- AC-15.5 Ulaşım giriş ekranı üç hizmeti dar ekranda gösterir
- AC-15.5 Hatlar aranır, hat ayrıntısında duraklar ve saatler görünür
- AC-15.5 Hatlar yüklenemezse açıklama ve tekrar deneme çıkar
- AC-15.5 Kayıtlı hat yoksa boş durum gösterilir
