# 10 – Harita ve Takip

**Amaç:** Bildirimleri haritada göstermek, vatandaşın destek vermesini, kendi bildiriminin sürecini izlemesini ve ekip atanmadan önce iptal etmesini sağlamak.

**Bağlam:** P-9.2 depoları, P-2.6 CityMap, P-6.8 giriş kapısı. Gereksinimler: FR-2.7, FR-3.1 – FR-3.6, BR-2, BR-5, BR-12.

## Promptlar

### P-10.1 – Tepkiler

```text
// lib/providers/citizen_feed_store.dart
// dışa aktarır (export): models/app_notification.dart
// Oturumdaki vatandaşa ait canlı veriler: bildirimleri ve bildirimlere verdiği destek/beğeniler. Girişte
// bağlanır, çıkışta kapanır.
class CitizenFeedStore extends ChangeNotifier {
  static final CitizenFeedStore instance = CitizenFeedStore._();
  void connect(AppUser user);
  void disconnect();
  bool get loading => _notifications?.loading ?? false;
  String? get error => _notifications?.error;
  void retry() => _notifications?.retry();
  // Bildirimler, yeniden eskiye. Profilde kapatılan konular gösterilmez.
  List<AppNotification> get notifications;
  int get unreadCount => notifications.where((item) => !item.read).length;
  // Bildirimleri okundu işaretler; yazılamazsa okunmamış kalırlar.
  Future<void> markRead(Iterable<AppNotification> items);
  bool hasReacted(Report report) => _reactions?.value?.contains((reportId: report.id, kind: report.reaction)) ??
      false;
  bool isPending(Report report) => _pending.contains((reportId: report.id, kind: report.reaction));
  // Desteği ya da beğeniyi verir veya geri alır. Başarılıysa `null`, değilse kullanıcıya gösterilecek açıklama
  // döner.
  Future<String?> toggleReaction(Report report);
}

- connect yalnızca citizen rolünde bildirimleri ve tepkileri canlı dinler; diğer rollerde boş kalır.
- Çözülmemiş bildirimde tepki "destek", çözülmüşte "beğeni"dir (Report.reaction).
- toggleReaction: istek sürerken aynı bildirime ikinci istek gönderilmez; vatandaş değilse "Bu işlem vatandaş
  hesabıyla yapılabilir."; hata metnini döndürür.
toggleReaction: oturum yoksa "Bu işlem vatandaş hesabıyla yapılabilir."; aynı kaydın isteği sürerken null; hata varsa açıklaması,
başarıda null döner.
```

### P-10.2 – Harita

```text
lib/screens/citizen/citizen_map.dart – CitizenMapScreen, başlık "Harita" (22/w800, geri düğmesiyle).

- Arama alanı: "Mahalle, sokak veya sorun ara" (başlık, adres, kategori; searchKey). Klavyeden aranınca sonuçların
  tamamı görünecek biçimde yaklaşır; yoksa "Aramanıza uyan bildirim bulunamadı."
- Üç süzgeç: Açık, İnceleniyor, Çözüldü; adet parantez içinde, her biri açılıp kapanır (40 yükseklik, StadiumBorder,
  seçiliyken durum renginde).
- İşaretler durum renginde MapPin (32, seçilince 39). Durum renkleri (lib/widgets/report_status_chip.dart –
  reportStatusColor): Çözüldü ve Mezar Yeri Kayıtlı 0xFF398B61; İnceleniyor, Saha ekibine atandı ve Program Bekleniyor
  0xFFB07A00; Açık 0xFFC44843; İptal Edildi muted; diğer primary. ReportStatusChip: aynı renk, zemin %12, 11.5/w700.
- Konum izni önceden verildiyse kullanıcının çevresi, değilse bütün bildirimler görünür. Yeni bildirim gelince yeniden sığdırılır;
  kullanıcı kaydırınca, işaret seçince ya da konumuna gidince kendiliğinden yer değiştirmez. Sağ altta "Tüm bildirimleri göster" ve "Konumuma git".
- İşarete dokununca alt kart: durum, "Sizin bildiriminiz" (kendi kaydıysa), başlık 18/w800, adres, "{n} destekçi" ya da
  "{n} beğeni"; düğmeler: "Destekle/Desteklendi" (çözülmüşte "Beğen/Beğenildi"), "Yol Tarifi", "Detaylar" (çözülmüşte
  "Çözümü Gör"). Kendi çözülmemiş kaydında destek düğmesi yoktur. Aşağı çekince ya da "Kartı kapat" ile kapanır.
- İptal edilen bildirim haritada görünmez. Bildirenin adı hiçbir yerde yazmaz.
- Altta ana sayfadakiyle aynı alt çubuk; "Harita" seçili.
Süzgeçteki adet, aramadan bağımsız olarak o durumdaki bütün bildirimlerdir. İşaret rengi ve adı report.stage'e göredir.
Yakınlık: kullanıcının çevresi 15, "Konumuma git" 16, bütün bildirimler en çok 16 (kenar boşluğu 44,64,44,44). Seçilen
işaret alttaki 230 yüksekliğindeki kartın arkasında kalacaksa harita yukarı kayar.
İğneye dokununca yalnızca iğne kartın (230 kabul edilir) altında kalıyorsa harita kayar: map.move(konum, o anki yakınlık,
offset: Offset(0, -230 / 2)); iğne yatayda ortalanır. "Konumuma git" yakınlığı 16'dır. Kart, 100'den hızlı aşağı çekilince kapanır.

Simgeler: geri arrow_back_rounded, arama search_rounded, zoom_out_map_rounded, my_location_rounded; destek thumb_up_alt_outlined
(verilince thumb_up_alt), beğeni favorite_border (verilince favorite) 0xFFB83F43; yol tarifi directions_outlined; alt çubuk
home_outlined, map_rounded (seçili), add_rounded.
Veri gelene kadar üstte "Bildirimler yükleniyor" çizgisi. Süzgeç düğmelerinde seçiliyken check_circle, değilken
circle (16); adres
location_on_outlined; alt çubukta format_list_bulleted_rounded ve person_outline_rounded.
Alt çubuktaki Arıza Bildir düğmesi ana sayfadakiyle aynıdır: 52x52 primaryDark daire, add_rounded 34. İşlemlerim, Ulaşım ve
Profil ekranlarındaki alt çubuk da aynı ölçülerdedir.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/citizen_map.dart
- CitizenMapScreen() → Şehirdeki arıza bildirimleri, gerçek harita üzerinde.
lib/widgets/report_status_chip.dart
- Color reportStatusColor(String status) → Arıza ve vefat bildirimi durumlarının ortak renkleri; harita, İşlemlerim ve
  ayrıntı ekranında aynı durum aynı renkte görünür.
- ReportStatusChip(String status) → Bildirim durumunu renkli küçük bir etiketle gösterir.
```

### P-10.3 – Bildirim ayrıntısı

```text
lib/widgets/report_photo_view.dart – ReportPhotoView: fotoğrafı gösterildiğinde getirir. Zemin 0xFFDCE8E6, 18 yarıçap,
sol üstte etiket ("sonrası" yeşil, diğerleri 0xFF526563). Yoksa "Fotoğraf eklenmemiş"; hatada "Fotoğraf yüklenemedi.
Tekrar denemek için dokunun."; dokununca tam ekran (siyah zemin, 5 kata kadar yakınlaştırma).

lib/screens/citizen/map_report_detail.dart – MapReportDetailScreen({required String reportId, Report? initial}). Başlık
"Bildirim Detayı", çözülmüşte "Çözüm Detayı". Kayıt canlı izlenir; silinmişse "Bildirim bulunamadı" / "Bu bildirim
kaldırılmış olabilir."

Sırasıyla: fotoğraf (190; çözülmüşte yan yana "Öncesi" ve "Sonrası", 200) · durum etiketi · başlık 23/w800 · adres ·
MapPreview 130 · bilgi kartı (Kategori, Oluşturulma, Çözülme, Önceki bildirim) · çözülmüşte "Ekip Çözüm Notu" ("Çözüm
notu eklenmemiş.") · "Vatandaş Açıklaması" ("Açıklama eklenmemiş.") · "Süreç Takibi".

Süreç Takibi üç adımdır:
1. "Bildirim Alındı" – "{fullDate} tarihinde kaydedildi"
2. "İnceleniyor" – atanınca "Saha ekibine atandı", başlayınca "Saha ekibi çalışıyor", onaya gidince "Çalışma bitti, birim
   onayı bekleniyor", sonrasında "İlgili birim inceledi"; öncesinde "Bekleniyor"
3. "Çözüldü" – "Sorun giderildi" ya da "Bekleniyor"
İptal edilmişse ikinci ve son adım "İptal Edildi": "Bildirimi siz iptal ettiniz" / "Bildirimi yapan kişi iptal etti".

Alt düğmeler (kendi çözülmemiş kaydı ve iptal edilmiş kayıt hariç): "Destekle ({n})" ve "Yol Tarifi"; çözülmüşte altında
"Sorun devam ediyorsa bildir" (P-9.4, previous ile).

İptal (requireSignIn, SignInReason.report, createRequests yetkisiyle): yalnızca kaydın sahibi, ekip atanmadan önce "Bildirimi İptal Et" görür; altında "Ekip görevlendirilene kadar iptal
edebilirsiniz." Onay penceresi: "Bildirim iptal edilsin mi?", "Bildiriminiz haritadan ve belediyenin listesinden kalkar,
İşlemlerim ekranında iptal edilmiş olarak kalır. Bu işlem geri alınamaz.", "Vazgeç" / "İptal Et" (0xFFB3261E). Sonuç
"Bildiriminiz iptal edildi."; o sırada ekip atandıysa "Bildiriminize ekip atandığı için iptal edilemedi."
Durum etiketi report.statusLabel(own:) yazar (İşlemlerim'de own: true). İptal başarısız olunca kayıt hâlâ canCancel ise
depodan gelen açıklama, değilse ekip atandı açıklaması gösterilir.

showPhotoFullScreen fotoğrafı tam ekran açar; ekran okuyucuda "… büyütmek için dokunun"; fotoğraf yoksa image_outlined, kapatma
close_rounded. İlk yüklemede "Bildirim yükleniyor…". Simgeler: Çözülme event_available_outlined, Önceki bildirim
history_rounded, açıklama notes_rounded, iptal cancel_outlined, yol tarifi directions_outlined, bulunamadı
search_off_rounded; destek ve beğeni simgeleri haritadakiyle aynı.
Çözülmemiş kaydın fotoğraf etiketi "Bildirim fotoğrafı". Bilgi kartı simgeleri: Kategori category_outlined, Oluşturulma
event_outlined, adres location_on_outlined; süreç noktalarında check (geçilen),
circle (bekleyen) ve close (iptal).
Süreç çizgisinin sol sütunu 26 genişliktedir. Fotoğraf iletilerinde simge 36.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/map_report_detail.dart
- MapReportDetailScreen({required String reportId, Report? initial}) → Bir arıza bildiriminin ayrıntı ve çözüm
  görünümü.
        initial: Açan ekranda bulunan kayıt; güncel hali gelene kadar gösterilir.
lib/widgets/report_photo_view.dart
- ReportPhotoView({required String reportId, required ReportPhotoKind kind, required bool available, required String
  label, required double height, OperationStatus? status, String emptyText = 'Fotoğraf eklenmemiş'}) → Bildirimin
  kayıtlı fotoğrafı.
        available: Bildirimde bu fotoğraf var mı; yoksa sunucuya sorulmaz.
        status: Bildirimin durumu.
- void showPhotoFullScreen(BuildContext context, Uint8List bytes) → Fotoğrafı yakınlaştırılabilir biçimde tam ekran
  gösterir.
```

### P-10.4 – İşlemlerim

```text
lib/screens/citizen/my_requests_screen.dart – MyRequestsScreen({int initialTab = 0}), başlık "İşlemlerim". İki sekme:
"Arıza Bildirimleri" ve "Vefat Bildirimleri" (46 yükseklik, seçili sekme primaryDark, 12 yarıçap).

- Arıza Bildirimleri: durum süzgeci (Tümü, Açık, İnceleniyor, Çözüldü, İptal Edildi); satırda kategori simgesi (44),
  başlık 14.5/w800, "{adres} · {tarih}", durum etiketi, ok. Boşken "Henüz bildiriminiz yok" / "Çevrenizdeki bir sorunu
  aşağıdaki Arıza Bildir düğmesiyle belediyeye iletebilirsiniz."; süzgeçte sonuç yoksa "Bu durumda bildiriminiz yok" /
  "Farklı bir durum seçebilirsiniz."
- Vefat Bildirimleri: vefat edenin adı, "Vefat bildirimi · {tarih}", durum (P-3.3 stage). Boşken "Henüz vefat bildiriminiz
  yok" / "Cenaze hizmetleri menüsünden vefat bildirimi yapabilirsiniz."
- Yüklenirken "Bildirimleriniz yükleniyor…"; hata bandı ve "Tekrar dene". Altta ortak alt çubuk; "İşlemlerim" seçili.

Simgeler: boş liste inbox_outlined; alt çubuk home_outlined ve add_rounded.
Alt çubukta ayrıca map_outlined ve format_list_bulleted_rounded; vefat satırı volunteer_activism_outlined.
Alt çubuk düğmesi 52x52, add_rounded 34.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/my_requests_screen.dart
- MyRequestsScreen({int initialTab = 0}) → Vatandaşın kendi arıza ve vefat bildirimleri.
        initialTab: 0: arıza bildirimleri, 1: vefat bildirimleri.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/10-map-and-tracking.md](../screens/10-map-and-tracking.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-10.1** Bildirimin durumu personel ilerlettikçe ekranda kendiliğinden değişir.
- **AC-10.2** Bir kişi bir bildirimi bir kez destekler; kendi açık bildirimini destekleyemez.
- **AC-10.3** Bildirim yalnızca ekip atanmadan önce iptal edilir; kayıt silinmez.
- **AC-10.4** Süzgeçte sonuç yoksa açıklama görünür.
- **AC-10.5** Bildirimler okunamazsa hata ve yeniden deneme görünür.
- **AC-10.6** Bildirenin adı ve telefonu bildirim kaydına yazılmaz, hiçbir vatandaş ekranında görünmez.
- **AC-10.7** Haritada bildirimler süzülür ve aranır; iğneden kartı, karttan ayrıntısı açılır.
- **AC-10.8** İşlemlerim yalnızca kişinin kendi kayıtlarını listeler ve duruma göre süzer.

## Kapsam Dışı

Bildirimlere yorum yazma, isimle arama.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-10.1 | `lib/providers/citizen_feed_store.dart` |
| P-10.2 | `lib/screens/citizen/citizen_map.dart`, `lib/widgets/report_status_chip.dart` |
| P-10.3 | `lib/screens/citizen/map_report_detail.dart`, `lib/widgets/report_photo_view.dart` |
| P-10.4 | `lib/screens/citizen/my_requests_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/citizen_requests_test.dart`

- AC-10.1 Bildirimin durumu personel ilerlettikçe değişir
- AC-10.3 Vatandaşın kendi bildirimini iptali: ekip atanmadan önce onayla yapılır, kayıt silinmez
- AC-10.3 Vatandaşın kendi bildirimini iptali: ekip atandıktan sonra yapılamaz
- AC-10.3 Vatandaşın kendi bildirimini iptali: onay sırasında ekip atanırsa uygulanmaz, nedeni yazılır
- AC-10.3 Vatandaşın kendi bildirimini iptali: bağlantı yoksa bildirim açık kalır
- AC-10.3 Vatandaşın kendi bildirimini iptali: başkasının bildiriminde bulunmaz, iptal edilen desteklenemez
- AC-10.4 Boş durum filtresi açıklayıcı bir mesaj gösterir
- AC-10.5 Bildirimler okunamazsa hata ve tekrar deneme gösterilir
- AC-10.8 İşlemlerim profil düğmesi giriş yapan kişiyi açar

`test/sign_out_test.dart`

- AC-10.8 İşlemlerim yalnızca talebin sahibine görünür

`test/widget_test.dart`

- AC-10.2 Destek kaydedilemezse sayı değişmez ve nedeni yazılır
- AC-10.5 Harita bildirimleri okuyamazsa hata gösterir ve yeniden dener
- AC-10.7 Harita durum filtreleri ve pin kartı çalışır
- AC-10.7 Harita bildirim ve çözüm detayları seçilen kaydı açar
- AC-10.7 Harita, kullanıcı kaydırana kadar tüm bildirimleri gösterir
- AC-10.7 Haritada arama sonuçları süzer, yol tarifi konumla açılır
- AC-10.8 İşlemlerim durum filtreleri ve sekmeler dar ekranda çalışır
- AC-10.8 İşlemlerim haritadaki ortak detay ekranlarını kullanır
