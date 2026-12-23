# ŞehirCep

**ŞehirCep**, vatandaşların şehirdeki altyapı ve çevre sorunlarını harita üzerinden fotoğraf ve konumla kolayca bildirebildiği, taleplerinin sürecini adım adım takip edebildiği ve cenaze/defin, nöbetçi eczane, acil toplanma alanları ile duyurular gibi temel belediye hizmetlerine tek bir arayüzden ulaşabildiği bir mobil vatandaş hizmetleri uygulamasıdır.

Bu proje, bitirme projesi kapsamında **Flutter** ve **Firebase** kullanılarak **PDD (Prompt Driven Development)** yaklaşımıyla geliştirilmektedir.

## Teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil uygulama | Flutter, Dart |
| Platform | Android, iOS |
| Kimlik doğrulama | Firebase Authentication |
| Veritabanı | Cloud Firestore |
| Dosya depolama | Firebase Storage |
| Yetkilendirme | Firestore Security Rules + rol tabanlı erişim |
| Dokümantasyon | Markdown (PDD) |

## Kullanıcı Rolleri

| Rol | Açıklama |
|---|---|
| Vatandaş | Talep/arıza bildirir, bildirimleri destekler, süreci takip eder |
| Yönetici | Talepleri inceler, saha ekiplerine atar, içerik ve personel yönetir |
| Saha Ekibi | Kendisine atanan görevleri yürütür, ilerleme ve kanıt ekler |

## Ana Modüller

- İstek, şikâyet ve arıza bildirimi (fotoğraf + konum + destekleme)
- Saha görev yönetimi (atama, durum takibi, kalite kontrol)
- Vefat bildirimi, cenaze programı, vefat ilanları ve mezar yeri sorgulama
- Ulaşım, durak bilgileri ve ulaşım kartı
- Duyurular, kesintiler ve bildirimler
- Nöbetçi eczane ve acil toplanma alanları
- Profil ve hesap yönetimi

## Proje Yapısı

```
sehircep/
├── docs/        # PDD dokümanları (gereksinimler, mimari, veri modeli, prompt'lar)
├── lib/         # Flutter kaynak kodu
├── test/        # Widget ve birim testleri
├── assets/      # Görseller
└── android/ ios/  # Platform dosyaları
```

PDD dokümantasyonunun içeriği için [docs/README.md](docs/README.md) dosyasına bakınız.

## Çalıştırma

```bash
flutter pub get
flutter run
```

Testler:

```bash
flutter test
```

## Proje Durumu

- [x] Arayüz prototipi (vatandaş, yönetici ve saha ekibi akışları)
- [x] Widget testleri
- [ ] PDD dokümantasyonu
- [ ] Firebase entegrasyonu (Auth, Firestore, Storage)
- [ ] Rol tabanlı yetkilendirme ve Security Rules
- [ ] Mimari düzenleme (katmanlı klasör yapısı)

## Geliştirici

Tayyip Şimşek
