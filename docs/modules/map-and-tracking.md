# Harita ve Takip

| | |
|---|---|
| **Gereksinimler** | FR-2.7, FR-3.1 – FR-3.6, BR-2, BR-5, BR-12 |
| **Roller** | Vatandaş, misafir (yalnızca görüntüleme) |
| **Promptlar** | [10 – Harita ve Talep Takibi](../prompts/modules/10-map-and-tracking.md) |

## 1. Amaç ve Kapsam

Şehirdeki bildirimleri haritada gösterir; vatandaşın destek vermesini, kendi bildirimini izlemesini ve ekip atanmadan önce iptal etmesini sağlar.

Kapsam dışı: Yorum yazma, bildiren kişiyle iletişim, iptal edilen bildirimin yeniden açılması.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `Report`, `ReportStage` | Vatandaşın gördüğü durum: Açık, İnceleniyor, Çözüldü, İptal Edildi | P-3.2 |
| `ReactionKind` | `support` (açık bildirim), `like` (çözülmüş bildirim) | P-3.2 |
| `ReportTransition` | Durum değişikliği ve yazılacak kayıtlar | P-3.2 |
| `DeathNotice` | İşlemlerim'in ikinci sekmesi | P-3.3 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `reports` | Harita ve İşlemlerim, canlı |
| `report_photos` | Ayrıntı açılınca öncesi ve sonrası fotoğraf |
| `report_supports` | Kişinin destek ve beğenileri |
| `ticket_activities` | İptal kaydı |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Harita** | Duruma göre renkli iğneler, üç süzgeç, arama; iğneye dokununca bilgi kartı |
| **Bildirim Detayı** | Fotoğraf, konum, açıklama, üç adımlı süreç takibi, destek, yol tarifi, iptal |
| **Çözüm Detayı** | Çözülmüş bildirimde öncesi ve sonrası fotoğraf, ekibin çözüm notu |
| **İşlemlerim** | Arıza Bildirimleri ve Vefat Bildirimleri sekmeleri, durum süzgeci |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Bir kişi bir bildirimi bir kez destekler; kendi açık bildirimini destekleyemez (BR-2).
2. Çözülmemiş bildirim desteklenir, çözülmüş bildirim beğenilir.
3. İptal yalnızca sahibine ve yalnızca ekip atanmadan önce açıktır (BR-12). Kayıt silinmez; haritadan ve personel listelerinden kalkar, İşlemlerim'de "İptal Edildi" görünür.
4. Bildirenin adı ve telefonu hiçbir vatandaş ekranında yer almaz (BR-5).
5. Çözülmüş bildirimde sorun sürüyorsa yeni bildirim açılır.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `ReportRepository` | `watchAll`, `watchOwned`, `watchOne`, `watchReactions`, `setReaction`, `apply` (iptal) |
| `ReportPhotoRepository` | `fetch` |
| `CitizenFeedStore` | Tepkileri canlı tutar, aynı bildirime üst üste istek göndermez |

Destek belgesi ile sayaç aynı işlemde yazılır.

## 7. Kimlik Doğrulama ve Yetki

- Harita ve ayrıntı misafire açıktır. Destek `supportReports`, iptal `createRequests` yetkisi ve kaydın sahipliğini ister.
- Security Rules sayacın yalnızca destek belgesiyle birlikte ve bir birim değişmesine izin verir.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Aramada sonuç yok | "Aramanıza uyan bildirim bulunamadı." |
| Kayıt kaldırılmış | "Bildirim bulunamadı" ve açıklama |
| İptal sırasında ekip atanmış | "Bildiriminize ekip atandığı için iptal edilemedi." |
| Fotoğraf yüklenemedi | Fotoğraf alanına dokununca yeniden denenir |

## 9. Diğer Modüllerle İlişki

- Bildirimler [Arıza Bildirimi](infrastructure-report.md) ile açılır, [Talep Yönetimi](ticket-management.md) ve [Saha Görevleri](field-tasks.md) ile ilerler.
- [Bildirimler](notification.md) ekranından ilgili kaydın ayrıntısı açılır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-10.1 | Bildirimin durumu personel ilerlettikçe ekranda kendiliğinden değişir. | `citizen_requests_test.dart` (1) |
| AC-10.2 | Bir kişi bir bildirimi bir kez destekler; kendi açık bildirimini destekleyemez. | `widget_test.dart` (1) |
| AC-10.3 | Bildirim yalnızca ekip atanmadan önce iptal edilir; kayıt silinmez. | `citizen_requests_test.dart` (5) |
| AC-10.4 | Süzgeçte sonuç yoksa açıklama görünür. | `citizen_requests_test.dart` (1) |
| AC-10.5 | Bildirimler okunamazsa hata ve yeniden deneme görünür. | `citizen_requests_test.dart` (1)<br>`widget_test.dart` (1) |
| AC-10.6 | Bildirenin adı ve telefonu bildirim kaydına yazılmaz, hiçbir vatandaş ekranında görünmez. | `firestore_rules.test.mjs` (1) |
| AC-10.7 | Haritada bildirimler süzülür ve aranır; iğneden kartı, karttan ayrıntısı açılır. | `widget_test.dart` (4) |
| AC-10.8 | İşlemlerim yalnızca kişinin kendi kayıtlarını listeler ve duruma göre süzer. | `citizen_requests_test.dart` (1)<br>`sign_out_test.dart` (1)<br>`widget_test.dart` (2) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir; `firestore_rules.test.mjs` ise `tool/firebase/` klasöründedir.

## 11. Kodlama Kuralları

- Durum renkleri yalnızca `reportStatusColor` işlevinden alınır.
- Ayrıntı ekranı kaydı `watchOne` ile izler; listeden gelen kayıt yalnızca ilk görüntü içindir.
- Fotoğraflar listede indirilmez, ayrıntı açılınca okunur.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-10.1](../prompts/modules/10-map-and-tracking.md) Tepkiler | `citizen_feed_store.dart` |
| [P-10.2](../prompts/modules/10-map-and-tracking.md) Harita | `citizen_map.dart`, `report_status_chip.dart` |
| [P-10.3](../prompts/modules/10-map-and-tracking.md) Bildirim ayrıntısı | `map_report_detail.dart`, `report_photo_view.dart` |
| [P-10.4](../prompts/modules/10-map-and-tracking.md) İşlemlerim | `my_requests_screen.dart` |
