# Ulaşım ve Akıllı Durak

| | |
|---|---|
| **Gereksinimler** | FR-7.1 – FR-7.5, BR-7, BR-8 |
| **Roller** | Vatandaş, misafir (kart hariç) |
| **Promptlar** | [15 – Ulaşım & Akıllı Durak](../prompts/modules/15-transportation.md) |

## 1. Amaç ve Kapsam

Hatları, durakları, geliş sürelerini ve yoldaki otobüsleri gösterir; vatandaşın ulaşım kartını hesabında tutar.

Kapsam dışı: Araçlardan canlı GPS verisi, gerçek ödeme, banka kartı bilgisi, aktarmalı yolculuk planı.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `TransitStop`, `TransitLine`, `LineStop` | Durak, hat ve kalkıştan sonraki süreler | P-3.4 |
| `TransitNetwork` | Bütün ağ; arama, geliş ve yön hesapları | P-3.4 |
| `MovingBus`, `StopArrival` | Yoldaki otobüs ve durağa gelecek sefer | P-3.4 |
| `TransitCard`, `CardTransaction` | Kart ve hareketleri; tutarlar kuruş | P-3.4 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `transit_stops`, `transit_lines` | Ağ bilgisi; konsoldan yönetilir |
| `transit_cards` | Kişinin kartı, kimliği `{userId}_{number}` |
| `card_transactions` | Yükleme ve biniş hareketleri |

Alanlar: [04 – Ulaşım](../04-database-design.md#6-ulaşım).

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Ulaşım & Akıllı Durak** | Hatlar, Duraklar ve Ulaşım Kartım girişleri |
| **Hatlar** | Numara, güzergâh ya da durakla arama |
| **Hat Detayı** | Gidiş ve dönüş, harita, yoldaki otobüsler, duraklar ve sefer saatleri |
| **Duraklar** | Üstte biniş ve iniş durağı, harita, gelen otobüsler |
| **Durak listesi** | Kaydırılan ve aranan durak penceresi |
| **Ulaşım Kartım** | Kart ekleme, bakiye yükleme, son işlemler, kaldırma |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Otobüslerin yeri ve varış süreleri sefer saatlerinden hesaplanır (BR-7); harita ve durak listesi aynı hesabı kullanır.
2. Biniş durağı listeden, haritadan ya da en yakın durak olarak seçilir. İniş de seçilirse yalnızca o yöne gidenler listelenir.
3. Kart numarası 10 hanelidir. Bir seferde 10–1.000 ₺ yüklenir, bakiye 5.000 ₺'yi geçemez (BR-8).
4. Kaldırılan kartın bakiyesi saklanır; aynı numara yeniden eklenince geri gelir.
5. Yükleme deneme amaçlıdır ve ekranda böyle yazılır.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `TransitRepository` | `fetchNetwork` (bir kez okunur) |
| `TransitCardRepository` | `watchCard`, `watchTransactions`, `addCard`, `topUp`, `removeCard` |

Bakiye ve hareket tek işlemde yazılır.

## 7. Kimlik Doğrulama ve Yetki

- Hatlar ve duraklar misafire açıktır; kart giriş ister.
- Kartı ve hareketleri yalnızca sahibi okur.
- Security Rules bakiyenin yalnızca aynı işlemdeki yükleme kaydı kadar artmasına izin verir. Uygulamadan biniş hareketi yazılamaz.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Durağı bulunmayan hat satırı | Atlanır; iki duraktan az kalan hat gösterilmez |
| Aynı durak iki kez seçildi | "Biniş ve iniş durakları farklı olmalı." |
| Uygun hat yok | "Bu duraklar arasında hat yok" ve öneri |
| Kart numarası eksik | "Kart numarası 10 haneli olmalıdır." |
| Yükleme sınırı aşıldı | Neden pencerenin içinde yazılır |

## 9. Diğer Modüllerle İlişki

[Ana Sayfa](dashboard.md) sol panelinden açılır. Harita ve konum altyapısını [Harita ve Takip](map-and-tracking.md) ile paylaşır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-15.1 | Geliş saatleri kalkış ve durak süresinden doğru hesaplanır. | `transport_screen_test.dart` (7) |
| AC-15.2 | Yoldaki bütün otobüsler haritada ve durak listesinde aynı yerde görünür. | `live_buses_test.dart` (10)<br>`transport_screen_test.dart` (5) |
| AC-15.3 | Biniş ve iniş durağı listeden, haritadan ya da konumla seçilir; uygun hatlar listelenir. | `stops_screen_test.dart` (11) |
| AC-15.4 | Kart eklenir, bakiye yüklenir, kaldırılıp geri eklenir; gerçek ödeme alınmaz. | `sign_out_test.dart` (1)<br>`transport_card_test.dart` (4) |
| AC-15.5 | Hatlar aranır; yükleniyor, hata ve boş durumları vardır. | `transport_screen_test.dart` (4) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Zaman hesapları `TransitLine` ve `TransitNetwork` içindedir; ekranda hesap yapılmaz.
- Para kuruş cinsinden tam sayıdır, `money_text.dart` ile yazılır.
- Saate bağlı bölümler `NowBuilder` ile yenilenir.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-15.1](../prompts/modules/15-transportation.md) Depolar | `transit_repository.dart`, `transit_card_repository.dart` |
| [P-15.2](../prompts/modules/15-transportation.md) Ulaşım girişi ve ortak bileşenler | `transport_screen.dart`, `transport_widgets.dart` |
| [P-15.3](../prompts/modules/15-transportation.md) Hatlar, hat ayrıntısı ve yoldaki otobüsler | `transport_lines_screen.dart`, `transport_line_detail.dart`, `transport_map.dart`, `live_buses.dart` |
| [P-15.4](../prompts/modules/15-transportation.md) Duraklar | `transport_stops_screen.dart`, `stop_list_sheet.dart` |
| [P-15.5](../prompts/modules/15-transportation.md) Ulaşım Kartım | `transit_card_screen.dart`, `transit_card_sheets.dart`, `transit_card_visual.dart` |
