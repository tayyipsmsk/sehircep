# Eczaneler

| | |
|---|---|
| **Gereksinimler** | FR-8.1, FR-8.2 |
| **Roller** | Vatandaş, misafir |
| **Promptlar** | [16 – Eczaneler](../prompts/modules/16-pharmacies.md) |

## 1. Amaç ve Kapsam

Gündüz açık eczaneleri, mesai bitince nöbetçileri gösterir; uzaklık, arama, telefon ve yol tarifi sunar.

Kapsam dışı: İlaç ve stok sorgulama, eczane kayıtlarının uygulamadan düzenlenmesi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `Pharmacy` | Ad, adres, telefon, konum, açılış ve kapanış, çalışma günleri | P-3.5 |
| `DutyRoster` | Haftanın gününe göre nöbetçiler ve nöbet saati | P-3.5 |
| `ContentPlace` | Listede gösterilen yer | P-3.5 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `pharmacies` | Gündüz açık eczaneler |
| `duty_pharmacies` | Haftalık nöbet çizelgesi |

## 4. Ekranlar

| Durum | Ekranda görünen |
|---|---|
| Nöbet saatinde | "Nöbetçi eczaneler", nöbetin başlangıç ve bitişi |
| Gündüz | "Açık eczaneler", çalışma saati ve nöbetin başlayacağı saat |
| İkisi de yoksa | "Şu an açık eczane yok" ve nöbet bilgisi |

Üst çubuktaki arama düğmesi arama alanını açar. En yakın eczane üstte ve öne çıkarılmış görünür.

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Liste saat değişince ekran açıkken de yenilenir.
2. Nöbet akşam başlar, ertesi sabah biter; gece yarısından sonra önceki günün çizelgesi geçerlidir.
3. Konum izni verilirse liste yakından uzağa sıralanır ve uzaklık yazılır.
4. Arama ad ve adreste, Türkçe harf ayrımı gözetmeden yapılır.
5. "Ara" telefonu, "Yol Tarifi" harita uygulamasını açar.

## 6. Backend İletişimi

`CityContentRepository.watchPharmacies` ve `watchDutyRosters` canlı dinlenir. Nöbet hesabı `CityStatus`, konum `LocationService` ile yapılır. Kullanıcının konumu sunucuya gönderilmez.

## 7. Kimlik Doğrulama ve Yetki

Giriş gerekmez. Koleksiyonlar herkese okunur, uygulamadan yazılamaz.

## 8. Hata Yönetimi ve Doğrulama

- Çalışma saati ya da adı eksik eczane listelenmez.
- Konum alınamazsa liste yine görünür; nedeni ve ayar düğmesi üstte yazılır.
- Telefon açılamayan cihazda numara ekranda gösterilir.

## 9. Diğer Modüllerle İlişki

Nöbet durumu [Ana Sayfa](dashboard.md) halkasında "Nöbetçi Eczane" adıyla görünür. Liste bileşeni [Şehir Bilgisi](city-information.md) modülüyle ortaktır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-16.1 | Gündüz açık eczaneler, mesai bitince nöbetçiler listelenir. | `pharmacies_screen_test.dart` (2) |
| AC-16.2 | En yakın eczane üstte ve uzaklığıyla görünür. | `nearby_places_test.dart` (1)<br>`pharmacies_screen_test.dart` (1) |
| AC-16.3 | Arama ada ve adrese göre süzer. | `pharmacies_screen_test.dart` (1) |
| AC-16.4 | "Ara" eczanenin numarasını açar; açılamazsa numara gösterilir. | `pharmacies_screen_test.dart` (1) |
| AC-16.5 | Saati yazılmamış eczane listelenmez; dört ekran durumu vardır. | `pharmacies_screen_test.dart` (1) |
| AC-16.6 | Dar ekranda ve büyük yazıda taşma olmaz. | `nearby_places_test.dart` (1)<br>`pharmacies_screen_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Açık olma kararı yalnızca `Pharmacy.isOpen` ile verilir.
- Nöbet hesabı ekranda yinelenmez; `CityStatus` sonucu kullanılır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-16.1](../prompts/modules/16-pharmacies.md) Eczaneler ekranı | `pharmacies_screen.dart` |
