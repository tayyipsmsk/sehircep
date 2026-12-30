# 04 – Veritabanı Tasarımı

ŞehirCep'in verisi Cloud Firestore'da **23 koleksiyonda** tutulur. Bütün koleksiyonlar kök düzeydedir; ilişkiler belge kimlikleriyle kurulur.

## 1. Koleksiyonlar

| # | Koleksiyon | İçerik | Uygulamadan yazma |
|---|---|---|---|
| 1 | `users` | Kullanıcı, rol, birim ve tercihler | Oluşturma, güncelleme |
| 2 | `profile_photos` | Profil fotoğrafları | Oluşturma, güncelleme, silme |
| 3 | `departments` | Belediye birimleri | Oluşturma, silme |
| 4 | `roles` | Rollerin yetkileri | Oluşturma, güncelleme |
| 5 | `report_categories` | Arıza kategorileri ve sorumlu birimleri | – |
| 6 | `reports` | Arıza bildirimleri | Oluşturma, güncelleme |
| 7 | `report_photos` | Bildirim ve çalışma fotoğrafları | Oluşturma, güncelleme |
| 8 | `report_supports` | Destek ve beğeniler | Oluşturma, silme |
| 9 | `ticket_activities` | Değiştirilemeyen işlem geçmişi | Oluşturma |
| 10 | `notifications` | Vatandaşa giden bildirimler | Oluşturma, okundu yapma |
| 11 | `death_notices` | Cenaze duyuruları | Oluşturma, güncelleme, silme |
| 12 | `cemeteries` | Mezarlıklar | – |
| 13 | `graves` | Mezar kayıtları | Oluşturma, güncelleme, silme |
| 14 | `transit_stops` | Otobüs durakları | – |
| 15 | `transit_lines` | Hatlar ve sefer bilgileri | – |
| 16 | `transit_cards` | Ulaşım kartları | Oluşturma, güncelleme |
| 17 | `card_transactions` | Kart hareketleri | Oluşturma |
| 18 | `news` | Şehirdeki Gelişmeler | – |
| 19 | `city_stories` | Kesinti, yol çalışması ve toplanma durumları | – |
| 20 | `pharmacies` | Eczaneler ve çalışma saatleri | – |
| 21 | `duty_pharmacies` | Haftalık nöbet çizelgesi | – |
| 22 | `city_places` | Görülecek yerler ve tesisler | – |
| 23 | `help_articles` | Sık sorulan sorular | – |

"–" ile gösterilenler şehir içeriğidir; uygulamada yalnızca okunur, Firebase konsolundan yönetilir. Silinmesi iz kaybettirecek kayıtlar (kullanıcı, bildirim, geçmiş, kart hareketi) uygulamadan silinemez.

## 2. İlişkiler

```mermaid
erDiagram
  departments ||--o{ users : "personeli"
  departments ||--o{ report_categories : "sorumlu olduğu"
  departments ||--o{ reports : "yürüttüğü"
  roles ||--o{ users : "yetkileri"
  users ||--o| profile_photos : "fotoğrafı"
  users ||--o{ reports : "bildirdiği"
  users ||--o{ report_supports : "desteği"
  users ||--o{ notifications : "aldığı"
  users ||--o{ death_notices : "yayımladığı"
  users ||--o{ transit_cards : "kartı"
  report_categories ||--o{ reports : "türü"
  reports ||--|{ report_photos : "fotoğrafları"
  reports ||--o{ report_supports : "destekleri"
  reports ||--|{ ticket_activities : "geçmişi"
  ticket_activities ||--o| notifications : "duyurusu"
  cemeteries ||--o{ death_notices : "defin yeri"
  cemeteries ||--o{ graves : "mezarları"
  death_notices ||--o| graves : "mezar kaydı"
  transit_lines }o--o{ transit_stops : "durakları"
  transit_cards ||--o{ card_transactions : "hareketleri"
```

`news`, `city_stories`, `pharmacies`, `duty_pharmacies`, `city_places` ve `help_articles` bağımsız içerik koleksiyonlarıdır.

## 3. Kimlik ve Organizasyon

**`users`** – belge kimliği Firebase Authentication kullanıcı kimliğidir (uid).

| Alan | Tür | Açıklama |
|---|---|---|
| `name` | string | Ad soyad, 2–80 karakter |
| `email` | string | Giriş adresi, değiştirilemez |
| `role` | string | `systemAdmin`, `unitManager`, `fieldTeam`, `citizen`, `observer` |
| `departmentId` | string / null | Birim Yöneticisi ve Saha Ekibi için zorunlu, diğerlerinde boş |
| `active` | bool | Pasif hesap uygulamaya giremez |
| `phone`, `district` | string | Telefon ve mahalle |
| `notificationPrefs` | map | Bildirim tercihleri |
| `seenStories` | map | Görülen durumlar ve yayım zamanları |
| `createdAt`, `updatedAt` | timestamp | Sunucu saati |

**`profile_photos`** – belge kimliği kullanıcının uid'sidir.

| Alan | Tür | Açıklama |
|---|---|---|
| `data` | bytes | JPEG, en çok 200 KB |
| `contentType` | string | `image/jpeg` |
| `updatedAt` | timestamp | |

**`departments`**

| Alan | Tür | Açıklama |
|---|---|---|
| `name` | string | Birimin adı |
| `order` | int | Listeleme sırası |
| `createdAt` | timestamp | |

**`roles`** – belge kimliği rolün adıdır.

| Alan | Tür | Açıklama |
|---|---|---|
| `permissions` | string[] | Rolün yetkileri |
| `updatedAt` | timestamp | |

## 4. Arıza Bildirimleri

**`report_categories`**

| Alan | Tür | Açıklama |
|---|---|---|
| `name`, `description` | string | Ad ve kısa örnek |
| `departmentId` | string | Sorumlu birim |
| `order` | int | Listeleme sırası |

**`reports`** – herkese açıktır; ad, telefon ve personel notu içermez.

| Alan | Tür | Açıklama |
|---|---|---|
| `ownerId` | string | Bildiren vatandaş |
| `categoryId`, `category` | string | Kategorinin kimliği ve adı |
| `title` | string | Kategoriden üretilen başlık |
| `address` | string | Konumun adresi |
| `location` | geopoint | Haritadaki yeri |
| `note` | string | Vatandaşın açıklaması |
| `status` | string | `received`, `assigned`, `inProgress`, `awaitingApproval`, `completed`, `cancelled` |
| `departmentId` | string | Sorumlu birim |
| `supportCount`, `likeCount` | int | Destek ve beğeni sayısı |
| `hasPhoto`, `hasAfterPhoto` | bool | Fotoğraf var mı |
| `resolutionNote` | string | Ekibin vatandaşa gösterilen notu |
| `previousReportTitle` | string / null | Sorun yeniden bildirildiyse önceki başlık |
| `lastActivityId` | string | Son işlem kaydı |
| `createdAt`, `updatedAt` | timestamp | |
| `completedAt` | timestamp / null | Çözülme zamanı |

**`report_photos`** – belge kimliği `{reportId}_before` ya da `{reportId}_after`.

| Alan | Tür | Açıklama |
|---|---|---|
| `reportId` | string | Ait olduğu bildirim |
| `kind` | string | `before` ya da `after` |
| `data` | bytes | JPEG, en çok 700 KB |
| `contentType` | string | `image/jpeg` |
| `uploadedBy` | string | Yükleyen kullanıcı |
| `createdAt` | timestamp | |

**`report_supports`** – belge kimliği `{reportId}_{userId}_{kind}`; aynı kişi ikinci kez destekleyemez.

| Alan | Tür | Açıklama |
|---|---|---|
| `reportId`, `userId` | string | Bildirim ve kullanıcı |
| `kind` | string | `support` ya da `like` |
| `createdAt` | timestamp | |

**`ticket_activities`**

| Alan | Tür | Açıklama |
|---|---|---|
| `ticketId` | string | İlgili bildirim |
| `type` | string | `received`, `assigned`, `started`, `submitted`, `approved`, `returned`, `cancelled` |
| `departmentId` | string | İşlemin yapıldığı birim |
| `actorId` | string | İşlemi yapan |
| `note` | string | Çalışma ya da düzeltme notu |
| `createdAt` | timestamp | |

**`notifications`** – belge kimliği ilgili işlem kaydınınkiyle aynıdır.

| Alan | Tür | Açıklama |
|---|---|---|
| `userId` | string | Alıcı |
| `kind` | string | `requestStatus` ya da `fieldTeam` |
| `title`, `body` | string | Başlık ve metin |
| `reportId` | string | İlgili bildirim |
| `read` | bool | Okundu mu |
| `createdAt` | timestamp | |

## 5. Cenaze Hizmetleri

**`death_notices`** – herkese açık duyurudur; bildirenin adını ve telefonunu içermez.

| Alan | Tür | Açıklama |
|---|---|---|
| `ownerId` | string | Bildiren vatandaş |
| `name` | string | Vefat edenin adı soyadı |
| `ceremonyAt` | timestamp / null | Cenaze namazının zamanı; belli değilse boş |
| `prayer`, `mosque` | string | Vakit ve cami |
| `cemeteryId` | string / null | Mezarlık |
| `cemetery`, `cemeteryLocation` | string, geopoint | Mezarlığın adı ve yeri |
| `condolence` | string | Taziye adresi, isteğe bağlı |
| `graveLocation` | geopoint / null | İşaretlenen mezar yeri |
| `listedAt` | timestamp | Duyurunun listelendiği tarih |
| `createdAt`, `updatedAt` | timestamp | |

**`cemeteries`**

| Alan | Tür |
|---|---|
| `name`, `address` | string |
| `location` | geopoint |

**`graves`** – duyurudan kaydedilen mezarın kimliği duyurununkiyle aynıdır.

| Alan | Tür | Açıklama |
|---|---|---|
| `name` | string | Ad soyad |
| `cemeteryId`, `cemetery` | string | Mezarlık |
| `location` | geopoint | Mezarın yeri |
| `burialDate` | timestamp | Defin günü |
| `searchKeys` | string[] | Adla arama için sözcük başlangıçları |

## 6. Ulaşım

**`transit_stops`**

| Alan | Tür |
|---|---|
| `name` | string |
| `location` | geopoint |

**`transit_lines`**

| Alan | Tür | Açıklama |
|---|---|---|
| `number`, `name` | string | Hat numarası ve adı |
| `stops` | map[] | `stopId` ve kalkıştan sonraki `minutes` |
| `firstDeparture`, `lastDeparture` | int | Günün dakikası (06.30 → 390) |
| `headwayMinutes` | int | Sefer aralığı |

**`transit_cards`** – belge kimliği `{userId}_{number}`.

| Alan | Tür | Açıklama |
|---|---|---|
| `ownerId` | string | Kartın sahibi |
| `number` | string | 10 haneli numara |
| `balance` | int | Bakiye, kuruş |
| `active` | bool | Kaldırılan kartta `false` |
| `lastTransactionId` | string / null | Son hareket |
| `createdAt`, `updatedAt` | timestamp | |

**`card_transactions`**

| Alan | Tür | Açıklama |
|---|---|---|
| `cardId`, `ownerId` | string | Kart ve sahibi |
| `type` | string | `topUp` ya da `ride` |
| `amount` | int | Tutar, kuruş |
| `line` | string | Binişte hattın adı |
| `createdAt` | timestamp | |

## 7. Şehir İçeriği

| Koleksiyon | Alanlar |
|---|---|
| `news` | `title`, `category` (`project`, `event`, `transport`, `environment`), `summary`, `body`, `image`, `details`, `publishedAt`, `sample` |
| `city_stories` | `channel` (`outage`, `power`, `roadwork`, `assembly`), `headline`, `description`, `details`, `places`, `publishedAt`, `expiresAt`, `sample` |
| `pharmacies` | `name`, `address`, `phone`, `location`, `opensAt`, `closesAt`, `weekdays`, `order`, `sample` |
| `duty_pharmacies` | `weekday`, `startsAt`, `endsAt`, `pharmacies`, `sample` |
| `city_places` | `name`, `type`, `district`, `location`, `summary`, `body`, `image`, `details`, `order`, `sample` |
| `help_articles` | `question`, `answer`, `order` |

- Saatler günün dakikasıdır (09.00 → 540). Haftanın günleri 1 (pazartesi) ile 7 (pazar) arasındadır.
- `details`, etiket ve değer çiftleridir.
- `places`, `name`, `address`, `location` ve `phone` alanlı yerlerdir. Uzaklık ve yol tarifi `location` ile gösterilir; toplanma durumunda her yerin konumu yazılır.
- `sample: true` olan kayıtta ekranda örnek bilgi olduğu yazılır.

## 8. Veri Bütünlüğü

- **Tek işlemde yazma:** Bildirim, fotoğrafı ve ilk geçmiş kaydı birlikte yazılır. Durum değişikliği, geçmiş kaydı ve vatandaşa giden bildirim de birlikte yazılır.
- **Sayaçlar:** Destek sayısı yalnızca kişinin destek belgesiyle aynı işlemde bir artar ya da azalır.
- **Bakiye:** Kart bakiyesi yalnızca aynı işlemdeki yükleme kaydı kadar artar.
- **Tekrarı önleyen kimlikler:** Destek, kart ve fotoğraf belgelerinin kimliği kullanıcıyı ya da bildirimi içerir.
- **Tekrarlanan alanlar:** Kategori ve mezarlık adları okuma sayısını azaltmak için ilgili kayda da yazılır; kurallar asıl kayıtla aynı olmasını denetler.
- **Zaman:** Oluşturma ve güncelleme zamanları sunucu saatidir.

Bu denetimler `firestore.rules` dosyasındadır; ayrıntısı [06 – Kimlik ve Yetki](06-authentication-authorization.md) belgesindedir.

## 9. Dizinler

| Koleksiyon | Alanlar | Kullanım |
|---|---|---|
| `ticket_activities` | `departmentId` ↑, `createdAt` ↓ | Birimin son işlemleri |
| `graves` | `cemeteryId` ↑, `searchKeys` (dizi) | Mezarlığa göre mezar arama |
| `card_transactions` | `ownerId` ↑, `cardId` ↑, `createdAt` ↓ | Kart hareketleri |

Fotoğraf verisi (`report_photos.data`, `profile_photos.data`) dizinlenmez.
