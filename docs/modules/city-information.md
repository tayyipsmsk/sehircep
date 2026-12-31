# Şehir Bilgisi

| | |
|---|---|
| **Gereksinimler** | FR-8.3 – FR-8.7, BR-9 |
| **Roller** | Bütün vatandaşlar ve misafir |
| **Promptlar** | [07 – Şehir Bilgisi ve Durumlar](../prompts/modules/07-city-information.md) |

## 1. Amaç ve Kapsam

Belediyenin yayımladığı durumları, şehirdeki gelişmeleri, görülecek yerleri, tesisleri ve acil toplanma alanlarını tek yerden sunar.

Kapsam dışı: İçeriğin uygulamadan eklenmesi. İçerik Firebase konsolundan yönetilir ve açık ekrana hemen yansır.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `NewsItem`, `NewsCategory` | Haber; Şehir Projesi, Etkinlik, Ulaşım, Çevre | P-3.5 |
| `CityStory`, `StoryChannel` | Durum; Su Kesintisi, Elektrik Kesintisi, Nöbetçi Eczane, Toplanma, Yol Çalışması, Cenaze Duyuruları | P-3.5 |
| `CityPlace`, `PlaceType`, `PlaceGroup` | Yer; Görülecek Yerler ya da Tesisler | P-3.5 |
| `ContentPlace`, `ContentDetail` | Adresli yer satırı, etiket ve değer çifti | P-3.5 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `city_stories` | Kesinti, yol çalışması ve toplanma durumları |
| `duty_pharmacies` | Nöbetçi eczane durumu |
| `death_notices` | Cenaze duyurusu durumları |
| `news` | Şehirdeki Gelişmeler |
| `city_places` | Kent Rehberi, Keşfet, Tesisler |
| `users.seenStories` | Görülen durumlar |

Alanlar: [04 – Şehir İçeriği](../04-database-design.md#7-şehir-içeriği).

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Durum görüntüleyici** | Tam ekran; 10 saniyede ilerler, basılı tutunca durur, sağa ve sola dokununca geçer |
| **Şehirdeki Gelişmeler** | Konuya göre süzülen haber listesi |
| **Haber Detayı** | Görsel, metin ve etiketli bilgiler |
| **Kent Rehberi** | Görülecek yerler ve tesisler tek haritada; arama ve süzgeç |
| **Şehrimizi Keşfet** | Görülecek yerler, türe göre |
| **Tesisler** | Kütüphane, spor, kültür ve gençlik merkezleri, türe göre |
| **Yer ayrıntısı** | Görsel, tanıtım, saat ve yol tarifi |
| **Acil Toplanma Alanları** | Uzaklığa göre sıralı alanlar, yol tarifi |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Kesinti, yol çalışması ve toplanma durumu, bitişi yazılmadıysa bir gün yayında kalır (BR-9).
2. Nöbetçi eczane durumu yalnızca nöbet saatleri içinde görünür.
3. Her cenaze duyurusu ayrı bir durumdur; programı eklenen duyuru yeniden görülmemiş sayılır.
4. Görülen durum hesapta saklanır; en çok 100 kayıt tutulur, en eskisi silinir.
5. Şehirdeki Gelişmeler projeleri ve etkinlikleri anlatır; kesinti ve yol çalışması burada yer almaz.
6. Toplanma alanları konumlarıyla yayımlanır; her birinin yol tarifi vardır. Konum izni verilirse yakından uzağa sıralanır. Ekran, ana sayfadaki Toplanma durumundan da açılır.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `CityContentRepository` | `watchNews`, `watchStories`, `watchPharmacies`, `watchDutyRosters`, `watchPlaces`, `watchHelpArticles` |
| `CityStatus` | Üç kaynağı birleştirip kanal başına yayındaki durumları verir |
| `CityStoryStore` | Görülen durumları tutar, `users.seenStories` alanına yazar |

## 7. Kimlik Doğrulama ve Yetki

Bütün içerik misafire açıktır. Uygulamadan yazma Security Rules ile kapalıdır. Görülen durumlar yalnızca giriş yapan kişinin kendi belgesine yazılır.

## 8. Hata Yönetimi ve Doğrulama

- Zorunlu alanı eksik ya da türü tanınmayan kayıt listeye alınmaz; geri kalanı gösterilir.
- Görseli tanımlanmamış içerikte konunun simgesi ve rengi, dosyası olmayan görselin yerinde boş görsel kutusu gösterilir.
- Kaynaklardan biri okunamazsa yalnızca o halka hata gösterir ve yeniden denenir.

## 9. Diğer Modüllerle İlişki

- [Ana Sayfa](dashboard.md) durum halkalarını ve son haberleri gösterir.
- [Eczaneler](pharmacies.md) nöbet hesabını ve yakındaki yerler listesini kullanır.
- [Cenaze Hizmetleri](funeral-services.md) duyuruları durum olarak yayımlanır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-7.1 | Durum, yayımlanınca görünür ve bir gün sonra ya da bitiş saatinde kalkar. | `city_status_test.dart` (5) |
| AC-7.2 | Basılı tutunca ve uygulama arka plandayken ilerleme durur; süre bitince görülmemiş halkaya geçilir. | `city_stories_test.dart` (3) |
| AC-7.3 | Her cenaze duyurusu ayrı bir durumdur; programı eklenen duyuru yeniden görülmemiş olur. | `city_status_test.dart` (1)<br>`city_stories_test.dart` (2) |
| AC-7.4 | Görülen durum hesapta saklanır, en çok 100 kayıt tutulur. | `city_stories_test.dart` (2) |
| AC-7.5 | Haberler konuya göre süzülür, konsoldan eklenen haber açık ekranda hemen görünür. | `city_news_test.dart` (5)<br>`pharmacies_screen_test.dart` (1) |
| AC-7.6 | Keşfet yalnızca görülecek yerleri, Tesisler yalnızca tesisleri gösterir; Kent Rehberi ikisini haritada birleştirir. | `city_places_test.dart` (8) |
| AC-7.7 | Konum izni varsa yerler yakından uzağa sıralanır; izin yoksa liste yine görünür. | `nearby_places_test.dart` (5) |
| AC-7.8 | Eksik kayıt uygulamayı bozmaz, listeye alınmaz. | `city_places_test.dart` (1)<br>`nearby_places_test.dart` (1) |
| AC-7.9 | Ekranlar 320 px genişlikte ve büyük yazıda taşmaz. | `city_news_test.dart` (1)<br>`city_places_test.dart` (1) |
| AC-7.10 | Toplanma alanları uzaklığı ve yol tarifiyle listelenir; sayfa Toplanma durumundan da açılır. | `city_stories_test.dart` (1)<br>`nearby_places_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Bir durumun yayında olup olmadığı yalnızca `CityStory.isLive` ile belirlenir.
- Saate bağlı ekranlar `NowBuilder` içinde çizilir; süre dolunca kendiliğinden değişir.
- Yakınlığa göre sıralanan her liste `NearbyPlaceList` bileşenini kullanır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-7.1](../prompts/modules/07-city-information.md) İçerik deposu | `city_content_repository.dart` |
| [P-7.2](../prompts/modules/07-city-information.md) Şehir durumu ve görülen durumlar | `city_status.dart`, `city_story_store.dart` |
| [P-7.3](../prompts/modules/07-city-information.md) Durum görüntüleyici | `city_stories.dart` |
| [P-7.4](../prompts/modules/07-city-information.md) Haberler | `content_widgets.dart`, `news_screen.dart`, `news_detail_screen.dart` |
| [P-7.5](../prompts/modules/07-city-information.md) Kent Rehberi, Şehrimizi Keşfet, Tesisler | `city_guide_screen.dart`, `city_places_screen.dart`, `place_detail_screen.dart`, `place_widgets.dart` |
| [P-7.6](../prompts/modules/07-city-information.md) Yakındaki yerler listesi ve Acil Toplanma Alanları | `nearby_place_list.dart`, `city_info_screen.dart` |
