<p align="center">
  <img src="docs/images/logo.png" width="112" alt="ŞehirCep logosu">
</p>

<h1 align="center">ŞehirCep</h1>

<p align="center">
  <strong>Belediye hizmetleri cebinizde</strong><br>
  Flutter ve Firebase ile geliştirilmiş akıllı şehir uygulaması
</p>

<p align="center">
  Flutter 3.47 · Dart 3.13 · Firebase Authentication ve Cloud Firestore · Android ve iOS
</p>

## Proje Hakkında

ŞehirCep, vatandaş ile belediyeyi tek bir mobil uygulamada buluşturur. Vatandaş, şehirde gördüğü sorunu fotoğraf ve konumla bildirir. Bildirim sorumlu birime düşer, saha ekibi işi yürütür, birim yöneticisi onaylar ve vatandaş süreci adım adım izler. Ulaşım, eczaneler, cenaze hizmetleri, acil toplanma alanları ve kent rehberi de aynı uygulamadadır.

Bu depo, **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilen bir bitirme projesidir.

## Özellikler

- **Arıza bildirimi:** Fotoğraf, konum ve kategoriyle üç adımda bildirim. 150 metre içinde aynı kategoride açık bir bildirim varsa uygulama uyarır ve onu desteklemeyi önerir. (Prompt [09](docs/prompts/09-infrastructure-report.md), [10](docs/prompts/10-map-and-tracking.md))
- **Talep yönetimi:** Atama, saha çalışması, onay ve geri gönderme. Her adım değiştirilemeyen işlem geçmişine yazılır, vatandaşa uygulama içi bildirim gider. (Prompt [11](docs/prompts/11-ticket-management.md), [12](docs/prompts/12-field-tasks.md), [13](docs/prompts/13-notifications.md))
- **Cenaze hizmetleri:** Vefat bildirimi, cenaze programı, Cenaze Duyuruları ve mezar yeri sorgulama. (Prompt [14](docs/prompts/14-funeral-services.md))
- **Ulaşım:** Hatlar, duraklar, sefer saatlerinden hesaplanan varış süreleri ve otobüs konumları. Ulaşım kartı deneme amaçlıdır, gerçek ödeme alınmaz. (Prompt [15](docs/prompts/15-transportation.md))
- **Eczaneler:** Gündüz açık olanlar ve nöbetçiler; arama, uzaklığa göre sıralama ve yol tarifi. (Prompt [16](docs/prompts/16-pharmacies.md))
- **Şehir bilgileri:** Kesinti ve yol çalışması durumları, Şehirdeki Gelişmeler, Kent Rehberi, Şehrimizi Keşfet, Tesisler, hava durumu ve kurlar. (Prompt [07](docs/prompts/07-city-information.md), [08](docs/prompts/08-citizen-home.md))
- **Yönetim ve raporlar:** Kullanıcı, rol, yetki ve birim yönetimi; birim ve kategori dağılımları. (Prompt [18](docs/prompts/18-user-role-management.md), [19](docs/prompts/19-reporting.md))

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
| PDD dokümantasyonu | 6 temel belge, 15 modül belgesi, 20 prompt kümesi; gereksinim, prompt, kod ve test eşlemesi | [Promptlar](docs/prompts/README.md) |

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
├── docs/                   # Gereksinim, tasarım, modül ve prompt belgeleri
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

Vatandaş hesabı uygulamadan açılır; misafir girişi hesap istemez. Personel hesaplarını Sistem Yöneticisi oluşturur.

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
| [Modül Belgeleri](docs/modules/README.md) | 15 modülün verisi, ekranları, kuralları ve testleri |
| [Promptlar](docs/prompts/README.md) | Projeyi üreten 20 prompt kümesi, kabul kriterleri ve izlenebilirlik tablosu |

Proje **Prompt Driven Development (PDD)** ile geliştirilmiştir: kaynak dosyalar kendilerini üreten prompta, testler doğruladıkları kabul kriterine bağlıdır.

## Geliştirici

Tayyip Şimşek
