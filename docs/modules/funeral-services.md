# Cenaze Hizmetleri

| | |
|---|---|
| **Gereksinimler** | FR-6.1 – FR-6.7, BR-5, BR-6 |
| **Roller** | Vatandaş, misafir (görüntüleme), Sistem Yöneticisi (kaldırma) |
| **Promptlar** | [14 – Cenaze Hizmetleri](../prompts/modules/14-funeral-services.md) |

## 1. Amaç ve Kapsam

Vatandaşın yakınının vefatını onay beklemeden duyurmasını, cenaze programını ve mezar yerini sonradan eklemesini sağlar. Duyurulara ve mezar yerlerine herkes ulaşır.

Nakil aracı, taziye çadırı, masa ve sandalye uygulamadan talep edilmez; Cenaze Hizmetleri Hattı aranır.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `DeathNotice`, `DeathNoticeDraft` | Duyuru; ad, program, taziye adresi, mezar yeri | P-3.3 |
| `NoticeStage` | Program Bekleniyor, Duyuru Yayında, Mezar Yeri Kayıtlı | P-3.3 |
| `FuneralPlan` | Zaman, vakit, cami, mezarlık | P-3.3 |
| `Cemetery`, `Grave` | Mezarlık ve mezar kaydı | P-3.3 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `death_notices` | Duyurular |
| `cemeteries` | Mezarlık seçimi |
| `graves` | Mezar yeri araması; duyurudan kaydedilen mezarın kimliği duyurununkiyle aynıdır |

Alanlar: [04 – Cenaze Hizmetleri](../04-database-design.md#5-cenaze-hizmetleri).

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Cenaze Hizmetleri** | Hat, üç hizmet kartı ve kişinin kendi duyuruları |
| **Vefat Bildir** | Bilgiler ve önizleme olmak üzere iki adım |
| **Programı Ekle / Düzenle** | Gün, saat, vakit, cami ve mezarlık |
| **Cenaze Duyuruları** | Yaklaşan törenler, programı bekleyenler, geçmişler; arama, gün süzgeci, paylaşma |
| **Vefat Bildirimi** | Duyurunun süreci ve sıradaki işi; başkası açınca **Cenaze Duyurusu** adıyla salt okunur |
| **Mezar Yeri Bul** | Adla arama, haritada gösterme, yol tarifi |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Bildirim onay beklemeden duyuru olarak yayımlanır.
2. Program belli değilse "Henüz değil" seçilir; belli olunca bildiren kişi ekler.
3. Mezar yeri cenaze gününden itibaren ve mezarlığın 3 km çevresinde işaretlenir (BR-6).
4. Mezar yeri kaydedilince program değiştirilemez.
5. Duyuruyu bildiren kişi kaldırır; yanlış ya da uygunsuz duyuruyu Sistem Yöneticisi kaldırır. Mezar kaydı birlikte silinir.
6. Duyuruda bildirenin adı ve telefonu yer almaz (BR-5).

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `DeathNoticeRepository` | `watchRecent`, `watchOwned`, `watchOne`, `create`, `savePlan`, `saveGrave`, `remove` |
| `CemeteryRepository` | `fetchCemeteries`, `searchGraves` |
| `ShareService`, `PhoneService`, `DirectionsService` | Paylaşma, arama, yol tarifi |

Mezar araması, adın sözcük başlangıçlarını tutan `searchKeys` alanıyla yapılır.

## 7. Kimlik Doğrulama ve Yetki

- Duyurular ve mezar araması misafire açıktır.
- Bildirme `createRequests` yetkisi ister. Programı ve mezar yerini yalnızca bildiren kişi yazar; ekleme, düzeltme ve kaldırma düğmeleri başkasına görünmez.
- Başkasının duyurusunu kaldırmak `manageNotices` yetkisi ister; sunucuda aktif Sistem Yöneticisine açıktır.
- Security Rules mezarlık adını ve yerini `cemeteries` kaydıyla, mezar yerini cenaze günü ve uzaklıkla denetler.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Ad eksik | "Ad ve soyadı girin." |
| Program eksik | İlgili alanın altında uyarı |
| Günü gelmemiş | "Mezar yeri cenaze gününden önce kaydedilemez." |
| Mezarlıktan uzak konum | "Seçtiğiniz yer {mezarlık} dışında görünüyor." |
| Paylaşma penceresi açılamadı | Duyuru metni panoya kopyalanır |

## 9. Diğer Modüllerle İlişki

- Duyurular [Şehir Bilgisi](city-information.md) modülünde durum olarak görünür.
- Kişinin duyuruları [Harita ve Takip](map-and-tracking.md) modülündeki İşlemlerim ekranında da listelenir.
- Mezar yeri, [Arıza Bildirimi](infrastructure-report.md) modülündeki konum seçme ekranıyla işaretlenir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-14.1 | Ekran üç hizmeti ve telefonla verilen hizmetleri gösterir; bildirim için giriş gerekir. | `funeral_services_test.dart` (2) |
| AC-14.2 | Bildirim onay beklemeden yayımlanır; program belli değilken de yayımlanabilir. | `death_notice_test.dart` (3) |
| AC-14.3 | Duyurular yaklaşana göre sıralanır, güne ve aramaya göre süzülür, paylaşılır. | `funeral_services_test.dart` (5) |
| AC-14.4 | Programı ve mezar yerini yalnızca bildiren kişi ekler; başkası duyuruyu açınca yalnızca okur ve paylaşır; duyuru mezar kaydıyla birlikte kaldırılır. | `death_notice_test.dart` (9) |
| AC-14.5 | Mezar yeri cenaze gününden itibaren ve mezarlığın 3 km çevresinde kaydedilir. | `death_notice_test.dart` (1) |
| AC-14.6 | Mezar adla ve mezarlıkla aranır, haritada gösterilir. | `funeral_services_test.dart` (3) |
| AC-14.7 | Vatandaş sıradaki işini Cenaze Hizmetleri ekranında görür. | `death_notice_test.dart` (4) |
| AC-14.8 | Ekranlar küçük ekranda ve büyük yazıda taşmaz. | `death_notice_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Program alanları tek yerde, `FuneralPlanController` ve `FuneralPlanFields` içindedir; yeni bildirim ve düzenleme aynı bileşeni kullanır.
- Mezar yeri denetimi `Cemetery.graveProblem` ile yapılır.
- Ekran metinlerinde "duyuru" sözcüğü kullanılır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-14.1](../prompts/modules/14-funeral-services.md) Depolar | `cemetery_repository.dart`, `death_notice_repository.dart` |
| [P-14.2](../prompts/modules/14-funeral-services.md) Cenaze Hizmetleri ekranı ve ortak bileşenler | `funeral_services.dart`, `funeral_widgets.dart` |
| [P-14.3](../prompts/modules/14-funeral-services.md) Vefat Bildir ve program | `death_notice_form.dart`, `funeral_plan_fields.dart`, `death_notice_plan.dart` |
| [P-14.4](../prompts/modules/14-funeral-services.md) Cenaze Duyuruları ve duyuru ayrıntısı | `death_notices_screen.dart`, `death_notice_detail.dart`, `notice_card.dart`, `own_notices.dart` |
| [P-14.5](../prompts/modules/14-funeral-services.md) Mezar Yeri Bul | `grave_search_screen.dart` |
