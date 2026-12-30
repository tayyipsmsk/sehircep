<p align="center">
  <img src="docs/images/logo.png" width="112" alt="ŞehirCep logosu">
</p>

<h1 align="center">ŞehirCep</h1>

<p align="center">
  <strong>Belediye hizmetleri cebinizde</strong><br>
  Flutter ve Firebase ile geliştirilmiş akıllı şehir uygulaması
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white" alt="Flutter 3.47">
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white" alt="Dart 3.13">
  <img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-DD2C00?logo=firebase&logoColor=white" alt="Firebase Authentication ve Cloud Firestore">
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20iOS-3DDC84" alt="Android ve iOS">
</p>

## Proje Hakkında

ŞehirCep, vatandaş ile belediyeyi tek bir mobil uygulamada buluşturur. Vatandaş, şehirde gördüğü sorunu fotoğraf ve konumla bildirir. Bildirim sorumlu birime düşer, saha ekibi işi yürütür, birim yöneticisi onaylar ve vatandaş süreci adım adım izler. Ulaşım, eczaneler, cenaze hizmetleri, acil toplanma alanları ve kent rehberi de aynı uygulamadadır.

Bu depo, **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilen bir bitirme projesidir.

## Ekran Görüntüleri

**Vatandaş**

| Ana sayfa | Harita | İşlemlerim | Hat detayı |
|:---:|:---:|:---:|:---:|
| <img src="docs/images/ana-sayfa.jpg" width="190" alt="Vatandaş ana sayfası"> | <img src="docs/images/harita.jpg" width="190" alt="Arıza bildirimleri haritası"> | <img src="docs/images/islemlerim.jpg" width="190" alt="Vatandaşın bildirimleri"> | <img src="docs/images/hat-detayi.jpg" width="190" alt="Otobüs hattı ve yoldaki otobüsler"> |

**Belediye personeli**

| Birim Yöneticisi | Saha Ekibi | Sistem Yöneticisi | Gözlemci |
|:---:|:---:|:---:|:---:|
| <img src="docs/images/birim-yoneticisi.jpg" width="190" alt="Birim Yöneticisi paneli"> | <img src="docs/images/saha-ekibi.jpg" width="190" alt="Saha Ekibi paneli"> | <img src="docs/images/sistem-yoneticisi.jpg" width="190" alt="Sistem Yöneticisi paneli"> | <img src="docs/images/gozlemci.jpg" width="190" alt="Gözlemci paneli"> |

## Özellikler

- **Arıza bildirimi:** Fotoğraf, konum ve kategoriyle üç adımda bildirim. 150 metre içinde aynı kategoride açık bir bildirim varsa uygulama uyarır ve onu desteklemeyi önerir.
- **Talep yönetimi:** Atama, saha çalışması, onay ve geri gönderme. Her adım değiştirilemeyen işlem geçmişine yazılır, vatandaşa uygulama içi bildirim gider.
- **Cenaze hizmetleri:** Vefat bildirimi, cenaze programı, Cenaze Duyuruları ve mezar yeri sorgulama.
- **Ulaşım:** Hatlar, duraklar, sefer saatlerinden hesaplanan varış süreleri ve otobüs konumları. Ulaşım kartı deneme amaçlıdır, gerçek ödeme alınmaz.
- **Eczaneler:** Gündüz açık olanlar ve nöbetçiler; arama, uzaklığa göre sıralama ve yol tarifi.
- **Şehir bilgileri:** Kesinti ve yol çalışması durumları, Şehirdeki Gelişmeler, Kent Rehberi, Şehrimizi Keşfet, Tesisler, hava durumu ve kurlar.
- **Yönetim ve raporlar:** Kullanıcı, rol, yetki ve birim yönetimi; birim ve kategori dağılımları.

## Kullanıcı Rolleri

| Rol | Yapabildikleri |
|---|---|
| **Vatandaş** | Arıza bildirir, bildirimleri destekler, süreci izler, cenaze duyurusu yayımlar |
| **Birim Yöneticisi** | Kendi biriminin taleplerini ekibe atar, biten işi onaylar ya da geri gönderir |
| **Saha Ekibi** | Ekibine atanan görevi başlatır, not ve fotoğrafla onaya gönderir |
| **Sistem Yöneticisi** | Kullanıcıları, rolleri, yetkileri ve birimleri yönetir; tüm talepleri görür |
| **Gözlemci** | Talepleri, raporları ve istatistikleri yalnızca görüntüler |

Giriş yapmayan misafir, herkese açık bilgileri görebilir. Kişisel işlemler giriş ister.

## Proje Gereksinimleri

| Gereksinim | Projedeki karşılığı | Ayrıntı |
|---|---|---|
| En az 15 koleksiyon | 23 Firestore koleksiyonu | [Veritabanı tasarımı](docs/04-database-design.md) |
| En az 15 ekran | 40'tan fazla ekran | [Arayüz kuralları](docs/05-ui-ux-guidelines.md) |
| Online backend | Firebase Authentication ve Cloud Firestore | [Teknik mimari](docs/03-technical-architecture.md) |
| Kimlik doğrulama ve yetkilendirme | İşlem bazında yetkiler, sunucuda Security Rules | [Kimlik ve yetki](docs/06-authentication-authorization.md) |
| Çoklu rol | 5 rol, uygulamadan yönetilen yetki tablosu | [Kimlik ve yetki](docs/06-authentication-authorization.md) |
| Android veya iOS | İkisi de | [Kurulum](#kurulum) |

## Teknolojiler

| Alan | Kullanılan |
|---|---|
| Mobil uygulama | Flutter, Dart, Material 3 |
| Backend | Firebase Authentication, Cloud Firestore |
| Güvenlik | Firestore Security Rules |
| Harita ve konum | OpenStreetMap (`flutter_map`), `geolocator`, `geocoding` |
| Hava durumu ve kurlar | Open-Meteo, fawazahmed0/exchange-api |
| Test | `flutter_test`, Firebase Emulator Suite |

## Mimari

Ekranlar Firestore'a doğrudan erişmez. Okuma ve yazma `repositories/` katmanından geçer, ortak durum `providers/` katmanında tutulur.

```mermaid
flowchart LR
  A["screens / widgets<br>Arayüz"] --> B["providers<br>Uygulama durumu"]
  A --> D
  B --> C["services<br>Oturum, konum, fotoğraf"]
  B --> D["repositories<br>Firestore erişimi"]
  A --> C
  C --> F[("Firebase<br>Authentication")]
  D --> E[("Cloud Firestore<br>+ Security Rules")]
```

```
sehircep/
├── docs/                   # Proje dokümanları
├── lib/
│   ├── core/               # Tema, erişim kuralları ve ortak yardımcılar
│   ├── models/             # Veri modelleri
│   ├── services/           # Oturum, konum, fotoğraf, hava durumu ve kur servisleri
│   ├── repositories/       # Firestore okuma ve yazma
│   ├── providers/          # Uygulama durumu
│   ├── screens/            # Ekranlar (role ve modüle göre)
│   └── widgets/            # Ortak arayüz parçaları
├── test/                   # Birim ve widget testleri
├── tool/firebase/          # Başlangıç verisi ve güvenlik kuralı testleri
├── firestore.rules         # Firestore güvenlik kuralları
└── firestore.indexes.json  # Firestore dizinleri
```

## Kurulum

**Gerekenler:** Flutter 3.47 ve üzeri; Android için Android Studio, iOS için Xcode.

```bash
git clone https://github.com/tayyipsmsk/sehircep.git
cd sehircep
flutter pub get
flutter run
```

Giriş ekranındaki demo düğmeleriyle beş rolün her biri tek dokunuşla denenebilir.

## Testler

```bash
flutter analyze
flutter test
```

Güvenlik kuralı testleri yerel Firestore öykünücüsünde çalışır (Node.js, Java ve Firebase CLI gerekir):

```bash
npm --prefix tool/firebase ci
firebase emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
```

## Dokümantasyon

| Belge | İçerik |
|---|---|
| [01 – Proje Genel Bakış](docs/01-project-overview.md) | Amaç, kapsam, roller ve modüller |
| [02 – Fonksiyonel Gereksinimler](docs/02-functional-requirements.md) | Gereksinimler ve iş kuralları |
| [03 – Teknik Mimari](docs/03-technical-architecture.md) | Katmanlar, veri akışı, hata yönetimi, testler |
| [04 – Veritabanı Tasarımı](docs/04-database-design.md) | Koleksiyonlar, alanlar ve ilişkiler |
| [05 – Arayüz ve Deneyim](docs/05-ui-ux-guidelines.md) | Ekran listesi, navigasyon, tasarım kuralları |
| [06 – Kimlik ve Yetki](docs/06-authentication-authorization.md) | Oturum, yetki matrisi, Security Rules |

## Geliştirici

Tayyip Şimşek
