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

Proje **Prompt Driven Development (PDD)** yöntemiyle geliştirilmiştir: her özellik `docs/prompts/` klasöründeki numaralı bir prompt kümesinden türetilir.

## Özellikler

| Özellik | Kapsam | Prompt |
|---|---|---|
| **Arıza bildirimi** | Fotoğraf, konum ve kategoriyle üç adımda bildirim; 150 metre içindeki benzer bildirim için uyarı ve destekleme önerisi | [09](docs/prompts/modules/09-infrastructure-report.md) |
| **Harita ve takip** | Şehirdeki bildirimlerin haritası, destekleme ve bildirimin adım adım izlenmesi | [10](docs/prompts/modules/10-map-and-tracking.md) |
| **Talep yönetimi** | Ekibe atama, saha çalışması, onay ve geri gönderme; her adım değiştirilemeyen işlem geçmişine yazılır | [11](docs/prompts/modules/11-ticket-management.md), [12](docs/prompts/modules/12-field-tasks.md) |
| **Bildirimler** | Talepteki gelişmeler için uygulama içi bildirim | [13](docs/prompts/modules/13-notifications.md) |
| **Cenaze hizmetleri** | Vefat bildirimi, cenaze programı, Cenaze Duyuruları ve mezar yeri sorgulama | [14](docs/prompts/modules/14-funeral-services.md) |
| **Ulaşım** | Hatlar, duraklar, sefer saatlerinden hesaplanan varış süreleri ve otobüs konumları, ulaşım kartı | [15](docs/prompts/modules/15-transportation.md) |
| **Eczaneler** | Gündüz açık olanlar ve nöbetçiler; arama, uzaklığa göre sıralama ve yol tarifi | [16](docs/prompts/modules/16-pharmacies.md) |
| **Şehir bilgileri** | Kesinti ve yol çalışması durumları, acil toplanma alanları, haberler, Kent Rehberi, görülecek yerler ve tesisler | [07](docs/prompts/modules/07-city-information.md) |
| **Ana sayfa** | Hava durumu, döviz ve değerli madenler, durumlar ve haberler tek ekranda | [08](docs/prompts/modules/08-citizen-home.md) |
| **Hesap ve profil** | Kayıt, giriş, misafir kullanımı, profil fotoğrafı ve bildirim tercihleri | [06](docs/prompts/security/06-authentication.md), [17](docs/prompts/modules/17-profile-settings.md) |
| **Yönetim ve raporlar** | Kullanıcı, rol, yetki ve birim yönetimi; birim ve kategori dağılımları | [18](docs/prompts/modules/18-user-role-management.md), [19](docs/prompts/modules/19-reporting.md) |

Ulaşım kartına yükleme deneme amaçlıdır; gerçek ödeme alınmaz.

## Kullanıcı Rolleri

| Rol | Yapabildikleri |
|---|---|
| **Vatandaş** | Arıza bildirir, bildirimleri destekler, süreci izler, cenaze duyurusu yayımlar |
| **Birim Yöneticisi** | Kendi biriminin taleplerini ekibe atar, biten işi onaylar ya da geri gönderir |
| **Saha Ekibi** | Ekibine atanan görevi başlatır, not ve fotoğrafla onaya gönderir |
| **Sistem Yöneticisi** | Kullanıcıları, rolleri, yetkileri ve birimleri yönetir; tüm talepleri görür |
| **Gözlemci** | Talepleri, raporları ve istatistikleri yalnızca görüntüler |

Misafir, giriş yapmadan herkese açık bilgileri görür. Kişisel işlemler giriş ister.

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
├── docs/                   # Gereksinim, mimari ve tasarım belgeleri
│   ├── modules/            # Modül belgeleri
│   └── prompts/            # Promptlar: setup, security, modules, screens, rules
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

## Veri ve Güvenlik

- Veriler 23 Firestore koleksiyonunda tutulur. Birbirine bağlı kayıtlar tek işlemde yazılır.
- Erişim, role verilen yetkilere göre açılır. Yetki tablosunu Sistem Yöneticisi uygulamadan düzenler.
- Her okuma ve yazmayı Firestore Security Rules sunucuda yeniden denetler.
- Herkese açık bildirim ve duyurularda bildirenin adı ve telefonu bulunmaz.

Ayrıntılar: [Veritabanı Tasarımı](docs/04-database-design.md), [Kimlik ve Yetki](docs/06-authentication-authorization.md)

## Kurulum

**Gerekenler:** Flutter 3.47 ve üzeri; Android için Android Studio, iOS için Xcode.

```bash
git clone https://github.com/tayyipsmsk/sehircep.git
cd sehircep
flutter pub get
flutter run
```

Android paketi:

```bash
flutter build apk --release --split-per-abi --target-platform android-arm64
```

Vatandaş hesabı uygulamadan açılır; misafir girişi hesap istemez. Personel hesaplarını Sistem Yöneticisi oluşturur. Yerel Firebase öykünücüsüyle çalıştırma [Teknik Mimari](docs/03-technical-architecture.md#10-ortamlar) belgesindedir.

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
| [Modül Belgeleri](docs/modules/README.md) | Her modülün verisi, ekranları, kuralları ve testleri |
| [Promptlar](docs/prompts/README.md) | Prompt kümeleri, kabul kriterleri ve izlenebilirlik tablosu |

Gereksinim, prompt, kod ve test birbirine bağlıdır: kaynak dosyanın ilk satırı onu üreten promptu (`// P-9.4 – …`), test adı doğruladığı kabul kriterini (`AC-9.4 …`) gösterir.

## Geliştirici

Tayyip Şimşek
