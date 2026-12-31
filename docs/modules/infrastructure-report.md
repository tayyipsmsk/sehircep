# Arıza Bildirimi

| | |
|---|---|
| **Gereksinimler** | FR-2.1 – FR-2.6, BR-1, BR-3, BR-4 |
| **Roller** | Vatandaş |
| **Promptlar** | [09 – Arıza Bildirimi](../prompts/modules/09-infrastructure-report.md) |

## 1. Amaç ve Kapsam

Vatandaşın gördüğü sorunu fotoğraf, konum ve kategoriyle üç adımda belediyeye iletmesini sağlar. Aynı sorunun birden çok kez kaydedilmesini azaltır.

Kapsam dışı: Video ekleme, birden çok fotoğraf, çevrimdışı taslak, bildirimin sonradan düzenlenmesi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `Report` | Bildirim; kategori, adres, konum, durum, sayaçlar | P-3.2 |
| `ReportDraft` | Gönderilecek yeni bildirim | P-3.2 |
| `ReportCategory` | Kategori ve sorumlu birim | P-3.2 |
| `ReportPhotoKind` | `before`, `after` | P-3.2 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `report_categories` | Kategori listesi ve bağlı birim |
| `reports` | Yeni bildirim |
| `report_photos` | Bildirim fotoğrafı (`{reportId}_before`) |
| `ticket_activities` | İlk işlem kaydı (`received`) |

Alanlar: [04 – Arıza Bildirimleri](../04-database-design.md#4-arıza-bildirimleri).

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Arıza Bildir** – 1. adım | Fotoğraf çekilir ya da seçilir; konum telefondan alınır, adres düzeltilebilir |
| **Arıza Bildir** – 2. adım | Altı kategoriden biri seçilir |
| **Arıza Bildir** – 3. adım | Bilgiler gözden geçirilir ve gönderilir |
| **Konumu Seçin** | Sabit iğnenin altında harita kaydırılır; adres aranır |
| **Benzer bildirim penceresi** | Yakındaki açık kaydı gösterir, desteklemeyi önerir |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Fotoğraf, konum ve kategori zorunludur; not isteğe bağlıdır ve en çok 250 karakterdir.
2. Aynı kategoride 150 metre içinde açık kayıt varsa benzer bildirim penceresi açılır (BR-1).
3. Bildirim, kategorisinin bağlı olduğu birime düşer (BR-3).
4. Başlık kategoriden üretilir: "{kategori} bildirimi".
5. Bildirim, fotoğrafı ve ilk işlem kaydı tek işlemde yazılır; biri yazılamazsa hiçbiri yazılmaz.
6. "Sorun devam ediyorsa bildir" ile açılan bildirim önceki kaydın yerini ve kategorisini taşır.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `ReportRepository` | `fetchCategories`, `fetchUnresolved` (benzer kayıt araması), `create` |
| `PhotoService` | Kamera ve galeri; küçültme, yön düzeltme, konum bilgisini silme |
| `LocationService` | Telefonun konumu ve adres araması |

## 7. Kimlik Doğrulama ve Yetki

- Giriş ve `createRequests` yetkisi gerekir; misafire giriş penceresi açılır.
- Security Rules başlığın, kategorinin ve birimin kategori belgesiyle aynı olmasını, fotoğrafın aynı işlemde yazılmasını denetler.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Fotoğraf eksik | "Devam etmek için bir fotoğraf ekleyin." |
| Konum eksik | "Sorunun yerini haritadan seçin." |
| Kategori eksik | "Lütfen bir sorun kategorisi seçin." |
| Kamera ya da konum izni kapalı | Neden yazılır; galeri ya da harita ile devam edilir |
| Benzer kayıt aranamadı | Bildirim engellenmez |
| Gönderilemedi | Neden yazılır, form olduğu gibi kalır |

## 9. Diğer Modüllerle İlişki

- [Harita ve Takip](map-and-tracking.md) bildirimi haritada ve İşlemlerim'de gösterir.
- [Talep Yönetimi](ticket-management.md) bildirimi birimin iş listesine alır.
- Konum seçme ekranını [Cenaze Hizmetleri](funeral-services.md) mezar yeri için kullanır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-9.1 | Fotoğraf en çok 300 KB'a iner, çekim yeri bilgisi silinir. | `device_services_test.dart` (5) |
| AC-9.2 | Konum izni yoksa yer haritadan seçilir. | `citizen_requests_test.dart` (1) |
| AC-9.3 | Fotoğraf alınamazsa ya da gönderim başarısızsa neden yazılır, form korunur. | `citizen_requests_test.dart` (2) |
| AC-9.4 | 150 metre içindeki benzer bildirim önerilir; desteklenince yeni kayıt açılmaz. | `citizen_requests_test.dart` (1)<br>`widget_test.dart` (1) |
| AC-9.5 | Gönderilen bildirim İşlemlerim'de "Açık" süzgecinde sayılır. | `citizen_requests_test.dart` (1)<br>`widget_test.dart` (1) |
| AC-9.6 | Bildirim, fotoğraf ve ilk işlem kaydı birlikte yazılır; biri yazılamazsa hiçbiri yazılmaz. | `firestore_rules.test.mjs` (3) |
| AC-9.7 | "Sorun devam ediyor" yeni bildirimi önceki kaydın bilgileriyle açar. | `widget_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir; `firestore_rules.test.mjs` ise `tool/firebase/` klasöründedir.

## 11. Kodlama Kuralları

- Fotoğraf sıkıştırma ekranı dondurmamak için ayrı iş parçacığında yapılır.
- Kategoriler koda yazılmaz, `report_categories` koleksiyonundan okunur; simge eşlemesi `reportCategoryIcon` işlevindedir.
- Birden çok belge yazan işlem `runWrite` ile yapılır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-9.1](../prompts/modules/09-infrastructure-report.md) Fotoğraf servisi | `photo_service.dart`, `photo_source_sheet.dart` |
| [P-9.2](../prompts/modules/09-infrastructure-report.md) Bildirim ve fotoğraf depoları | `report_repository.dart`, `report_photo_repository.dart` |
| [P-9.3](../prompts/modules/09-infrastructure-report.md) Konum seçme ekranı | `location_picker_screen.dart` |
| [P-9.4](../prompts/modules/09-infrastructure-report.md) Arıza Bildir ekranı | `infrastructure_report.dart`, `report_category_icon.dart` |
