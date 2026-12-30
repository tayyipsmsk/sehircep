# 03 – Teknik Mimari

## 1. Genel Yapı

ŞehirCep katmanlı bir Flutter uygulamasıdır. Verisi Cloud Firestore'da durur; ayrı bir sunucu uygulaması yoktur. Sunucu tarafındaki denetimi Firestore Security Rules yapar.

```mermaid
flowchart TB
  subgraph Uygulama["Flutter uygulaması"]
    UI["screens / widgets<br>Arayüz"]
    PR["providers<br>Oturum, yetki, talepler, birimler"]
    RE["repositories<br>Firestore okuma ve yazma"]
    SE["services<br>Kimlik, konum, fotoğraf, telefon"]
    MO["models / core<br>Veri modelleri, tema, ortak kurallar"]
  end
  subgraph Firebase
    AU["Authentication"]
    RU["Security Rules"]
    FS[("Cloud Firestore")]
  end
  EX["Open-Meteo,<br>exchange-api"]
  OS["OpenStreetMap"]
  UI --> PR
  UI --> RE
  UI --> SE
  UI --> OS
  PR --> RE
  PR --> SE
  RE --> RU --> FS
  SE --> AU
  SE --> EX
  UI -.-> MO
  PR -.-> MO
  RE -.-> MO
```

## 2. Katmanlar

| Katman | Klasör | Sorumluluk | Kural |
|---|---|---|---|
| Arayüz | `lib/screens/`, `lib/widgets/` | Ekranlar ve ortak bileşenler | Firestore'a doğrudan erişmez |
| Durum | `lib/providers/` | Birden çok ekranın paylaştığı veri | `ChangeNotifier` ile değişikliği duyurur |
| Veri erişimi | `lib/repositories/` | Koleksiyon okuma ve yazma, belge–model dönüşümü | Hataları `AppFailure` olarak iletir |
| Servisler | `lib/services/` | Kimlik doğrulama, konum, kamera, paylaşma, dış veriler | Cihaz ve internet erişimini soyutlar |
| Modeller | `lib/models/` | Veri sınıfları ve hesapları | Firebase'i tanımaz |
| Çekirdek | `lib/core/` | Tema, erişim kuralları, tarih ve para yazımı, gezinme | Ekranlardan bağımsızdır |

`screens/` role ve modüle göre ayrılır: `auth`, `citizen`, `funeral`, `transport`, `profile`, `field`, `manager`, `admin`, `observer`, `staff` (personel panellerinin ortak parçaları).

## 3. Durum Yönetimi

Harici bir durum yönetimi paketi kullanılmaz; Flutter'ın `ChangeNotifier` ve `ListenableBuilder` sınıfları yeterlidir.

| Sınıf | Görevi |
|---|---|
| `SessionStore` | Oturumdaki kullanıcı ya da misafir |
| `AccessControl` | Rol–yetki tablosu |
| `OrganizationStore` | Birimler, rol yetkileri, kullanıcılar |
| `OperationsStore` | Personelin görebildiği talepler ve işlem geçmişi |
| `CitizenFeedStore` | Vatandaşın bildirimleri, destekleri ve beğenileri |
| `ProfileStore` | Profil bilgileri |
| `CityStoryStore` | Görülen durumlar |
| `LiveData<T>` | Canlı bir sorgunun ekrandaki hâli: yükleniyor, hata, veri |

## 4. Veri Akışı

Talepler, bildirimler, cenaze duyuruları ve şehir içeriği canlı izlenir; veri değişince ekran kendiliğinden yenilenir. Birbirine bağlı kayıtlar tek bir Firestore işleminde (transaction) yazılır: ya hepsi kaydedilir ya hiçbiri.

Birim Yöneticisinin bir talebi ataması:

```mermaid
sequenceDiagram
  actor Y as Birim Yöneticisi
  participant E as Talep Detayı
  participant O as OperationsStore
  participant R as ReportRepository
  participant F as Firestore + Rules
  actor V as Vatandaş
  Y->>E: Ekibe Ata
  E->>O: assign(talep, birim)
  O->>O: Yetki ve durum kontrolü
  O->>R: apply(geçiş)
  R->>F: Talep + işlem geçmişi + bildirim (tek işlem)
  F->>F: Security Rules denetimi
  F-->>R: Kaydedildi
  F-->>E: Canlı sorgu yeni durumu getirir
  F-->>V: Uygulama içi bildirim görünür
```

## 5. Hata Yönetimi

- Firebase hataları depo katmanında Türkçe açıklamalı `AppFailure` nesnesine çevrilir; ham hata ekrana çıkmaz.
- Okuma başarısızsa ekranda açıklama ve "Tekrar dene" düğmesi görünür.
- Yazma başarısızsa hiçbir şey değişmez, neden kullanıcıya bildirilir.
- İnternet yokken yazma başarılıymış gibi gösterilmez; işlem 30 saniye içinde bitmezse hata verir.
- Telefondaki kayıttan gelen boş liste "içerik yok" sayılmaz, sunucunun cevabı beklenir.
- Konsoldan eksik girilmiş içerik kaydı atlanır, listenin geri kalanı çalışır.

## 6. Fotoğraflar

Firebase Storage ücretli plan gerektirdiği için fotoğraflar Firestore'da tutulur.

1. Fotoğraf telefonda küçültülür ve JPEG'e çevrilir.
2. Bildirim fotoğrafı `report_photos`, profil fotoğrafı `profile_photos` koleksiyonuna yazılır.
3. Listeler fotoğrafları indirmez; fotoğraf yalnızca detay açılınca okunur.
4. Boyut ve tür sınırını Security Rules da denetler (700 KB ve 200 KB).

## 7. Dış Servisler

| Servis | Kullanım | Not |
|---|---|---|
| OpenStreetMap | Harita | Telif yazısı haritanın üstünde gösterilir |
| Open-Meteo | Hava durumu | Kullanıcının değil, şehir merkezinin konumu gönderilir |
| fawazahmed0/exchange-api | Dolar, euro, altın, gümüş | Birinci sunucuya ulaşılamazsa yedeği denenir |

Bu servisler üyelik ya da anahtar istemez. Yol tarifi telefonun harita uygulamasında açılır.

## 8. Kodlama Standartları

- `flutter_lints` kuralları geçerlidir; `flutter analyze` sorunsuz olmalıdır.
- Kod `dart format` ile biçimlendirilir.
- Sınıf ve değişken adları İngilizce, ekran metinleri ve açıklamalar Türkçedir.
- Yetki kararı rol adına göre değil, `Permission` listesine göre verilir.
- Renk, uygulama adı ve slogan `lib/core/theme/app_brand.dart` dosyasından alınır.
- Depolar ve servisler soyut sınıftır; testler yerlerine sahte nesne koyar.
- Dosyanın ilk satırı onu üreten promptu (`// P-9.4 – …`), test adı doğruladığı kriteri (`AC-9.4 …`) gösterir.

## 9. Testler

| Tür | Konum | Kapsam |
|---|---|---|
| Birim ve widget testleri | `test/` | Oturum, yetkiler, talep akışı, bütün paneller, ulaşım, cenaze, eczane, şehir içeriği; 361 test |
| Güvenlik kuralı testleri | `tool/firebase/firestore_rules.test.mjs` | Koleksiyonlara izin verilen ve verilmeyen erişimler; 76 test |

Uygulama testleri internete bağlanmaz. Güvenlik kuralı testleri yerel Firestore öykünücüsünde çalışır.

## 10. Ortamlar

| Ortam | Kullanım |
|---|---|
| Canlı | `sehircep-app` Firebase projesi, Firestore bölgesi `europe-west3` (Frankfurt) |
| Yerel | Firebase Emulator Suite; uygulama `--dart-define=USE_FIREBASE_EMULATOR=true` ile bağlanır |

Başlangıç verisi `tool/firebase/` içindeki betiklerle yazılır.
