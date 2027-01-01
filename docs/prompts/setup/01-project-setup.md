# 01 – Proje Kurulumu

**Amaç:** Katmanlı klasör yapısı, paketleri, Firebase bağlantısı ve ortak yardımcılarıyla çalışan, Türkçe bir Flutter projesi kurmak.

**Bağlam:** İlk kümedir. Mimari kararlar [03 – Teknik Mimari](../../03-technical-architecture.md) belgesindedir.

## Promptlar

### P-1.1 – Proje ve paketler

```text
"sehircep" adında bir Flutter projesi oluştur. Uygulama kimliği com.sehircep.app, görünen adı ŞehirCep,
sürümü 1.0.0+1. Hedef platformlar Android ve iOS; geliştirme sırasında macOS ve web'de de açılabilsin.

pubspec.yaml açıklaması: belediye hizmetlerini tek uygulamada toplayan akıllı şehir uygulaması.
Dart SDK ^3.13.4. Yalnızca şu paketleri kullan:
- flutter_localizations, flutter_web_plugins (SDK), cupertino_icons ^1.0.8
- firebase_core ^5.3.0, firebase_auth ^7.2.0, cloud_firestore ^7.3.0
- image_picker ^1.2.4, image ^4.13.1            (fotoğraf seçme ve küçültme)
- geolocator ^14.2.0, geocoding ^5.1.0           (konum ve adres)
- flutter_map ^8.4.0, latlong2 ^0.10.1           (OpenStreetMap haritası)
- url_launcher ^6.3.3, share_plus ^13.3.1        (arama, yol tarifi, paylaşma)
- http ^1.7.0                                    (hava durumu ve kurlar)
- geliştirme: flutter_test, flutter_lints ^6.0.0

Durum yönetimi, yönlendirme ya da kod üretimi için başka paket ekleme.
analysis_options.yaml flutter_lints'i kullansın; build ve platform klasörlerini incelemesin.
assets/images/ klasörünü pubspec.yaml'da klasör olarak bildir (görsel yerleri P-2.7'dedir).
```

### P-1.2 – Klasörler ve katman kuralları

```text
lib/ klasörünü şu katmanlara ayır:

core/          tema, erişim kuralları, metin ve tarih yardımcıları (Firestore'u bilmez)
models/        değişmez veri sınıfları ve enum'lar
services/      Firebase Authentication, cihaz özellikleri ve internet servisleri
repositories/  Firestore okuma ve yazma; belge ↔ model çevirisi yalnızca burada
providers/     uygulama durumu (ChangeNotifier)
screens/       role ve modüle göre klasörlenmiş ekranlar: auth, citizen, transport, funeral,
               profile, staff, manager, field, observer, admin
widgets/       birden çok ekranın kullandığı arayüz parçaları

Kurallar:
- Bağımlılık yönü: screens/widgets → providers → repositories/services → models.
- Ekranlar Firestore'a ve Authentication'a doğrudan erişmez.
- Her servis ve depo soyut bir sınıftır; gerçek sınıfın tek örneğine, değiştirilebilen static instance alanıyla
  ulaşılır. Testler bu alana bellekte çalışan sahte sınıf koyar.
- Ortak durum tutan sınıflar ChangeNotifier'dır; kurucuları gizlidir, tek örnekleri static final instance alanındadır.
  Ekranlar ListenableBuilder ile dinler. Yalnızca tek ekranı ilgilendiren durum StatefulWidget içinde kalır.
- İçe aktarmalar paket yoluyla (package:sehircep/) yazılır.
- Sınıf ve değişken adları İngilizce, kullanıcıya görünen metinler ve açıklama yorumları Türkçedir.
```

### P-1.3 – Firebase ve platform ayarları

```text
Projeyi FlutterFire CLI ile bir Firebase projesine bağla: Authentication (e-posta ve şifre) ile Cloud
Firestore (bölge europe-west3). Ücretsiz Spark planı kullanılır; Storage, Functions ve Cloud Messaging yoktur.

lib/services/firebase_emulator.dart içinde öykünücü ayarlarını yaz:
- useFirebaseEmulator sabiti (bool): USE_FIREBASE_EMULATOR derleme değişkeninden okunur, verilmezse kapalıdır.
- authEmulatorPort sabiti 9099, firestoreEmulatorPort sabiti 8085.
- firebaseEmulatorHost getter'ı: Android'de 10.0.2.2, diğerlerinde localhost.
firebase.json öykünücü kapılarını, firestore.rules ve firestore.indexes.json yollarını içersin.

Android: INTERNET, ACCESS_COARSE_LOCATION ve ACCESS_FINE_LOCATION izinleri; uygulama etiketi ŞehirCep; Java 17.
iOS Info.plist açıklamaları:
- Kamera: "Arıza bildirimi ya da profiliniz için fotoğraf çekebilmeniz amacıyla kamera kullanılır."
- Konum (kullanırken): "Bildirdiğiniz sorunun yerini belirlemek, haritayı çevrenizde açmak ve size yakın
  yerleri göstermek için konumunuz kullanılır."
- Fotoğraflar: "Arıza bildirimine ya da profilinize galerinizden fotoğraf ekleyebilmeniz için kullanılır."
iOS'ta uygulamanın desteklediği dil Türkçedir (CFBundleLocalizations: tr).

.gitignore hizmet hesabı anahtarlarını engellesin: *-firebase-adminsdk-*.json ve service-account*.json.

firebaseEmulatorHost: Android'de 10.0.2.2, diğerlerinde localhost.
```

### P-1.4 – Uygulama girişi

```text
lib/main.dart: Flutter'ı hazırla, Firebase'i DefaultFirebaseOptions ile başlat. useFirebaseEmulator açıksa
Authentication ve Firestore'u burada, main içinde öykünücüye bağla (web'de Persistence.NONE). Sonra SmartCityApp'i çalıştır.

lib/app.dart – SmartCityApp:
- MaterialApp; başlık AppBrand.appName, hata ayıklama şeridi kapalı.
- Dil yalnızca tr_TR; GlobalMaterialLocalizations.delegates eklensin (takvim, seçim menüsü Türkçe olsun).
- Material 3, ColorScheme.fromSeed(AppBrand.primary), sayfa zemini AppBrand.background.
- Metin alanları: beyaz dolgu, 22 yarıçaplı kenarlık; normalde AppBrand.fieldBorder, seçiliyken
  AppBrand.primary (1.5 kalınlık).
- Açılış ekranı StartupScreen (P-6.5).
```

### P-1.5 – Ortak yardımcılar

```text
lib/core/ altında şu dosyaları yaz. Bu işlevler yan etkisizdir ve birim testiyle denenir.

lib/core/app_failure.dart içinde Exception'ı uygulayan değişmez AppFailure(message) sınıfını yaz. message, kullanıcıya
gösterilecek Türkçe açıklamadır; toString de onu döndürür. Depo ve servisler kendi hatalarını bu türe çevirir.

lib/core/date_texts.dart içinde Türkçe tarih ve saat metinlerini üreten işlevleri yaz (time ve now DateTime'dır,
hepsi String döndürür):
- greetingFor(time): 05–11 "Günaydın", 11–17 "İyi günler", 17–22 "İyi akşamlar", diğer saatler "İyi geceler".
- longDate(time): "18 Aralık Cuma"; shortDate(time): "18 Aralık"; fullDate(time): "18 Aralık 2026".
- clockTime(time): "13.15" (saat ve dakika iki haneli); dateAndTime(time): "24 Aralık Perşembe, 13.15".
- nearDay(time, now): takvim gününe göre "Bugün", "Yarın", "Dün"; diğer günler shortDate.
- dayGroupOf(time, now): "Bugün", "Dün"; diğer bütün tarihler "Daha önce".
- relativeTime(time, now): 1 dakikadan az ya da gelecekteki zaman "Şimdi"; aynı gün "5 dk önce", "2 saat önce"; dün
  "Dün 14.30"; 7 günden az "3 gün önce"; sonrası "2 Aralık". Gün farkı geçen 24 saatle değil, takvim günüyle hesaplanır.

lib/core/distance_text.dart içinde distanceLabel(double meters) işlevini yaz: bir kilometreden azı yuvarlanıp "240 m",
fazlası tek ondalık ve virgülle "1,2 km" yazılır.

lib/core/money_text.dart içinde para metinlerini yaz. Yuvarlama hatası olmasın diye para her yerde kuruş cinsinden tam
sayıdır (int kurus):
- liraText(kurus): 125000 → "1.250,00 ₺". Eksi tutarın işareti kısa çizgi değil, eksi karakteridir (U+2212): "−0,05 ₺".
- shortLiraText(kurus): 1.000 ₺'nin altında liraText; üstünde en yakın liraya yuvarlanır, ",00" yazılmaz: 602829 →
  "6.028 ₺".

lib/core/search_text.dart içinde Türkçe aramayı yaz:
- searchKey(text): Türkçe harf ve büyük/küçük harf farkını yok sayan anahtar; baştaki ve sondaki boşluk kırpılır.
  "ŞEHİR" ile "sehir" aynı sonucu verir.
- longestSearchPrefix sabiti 15.
- searchPrefixes(name) → List<String>: addaki her sözcüğün 2 ile longestSearchPrefix harf arasındaki önekleri, yinelenmeden;
  "meh" yazınca "Mehmet" bulunur. graves belgelerindeki searchKeys alanı aynı kuralla üretilir (P-5.3).

Ay adları: Ocak, Şubat, Mart, Nisan, Mayıs, Haziran, Temmuz, Ağustos, Eylül, Ekim, Kasım, Aralık. Gün adları: Pazartesi, Salı,
Çarşamba, Perşembe, Cuma, Cumartesi, Pazar. searchKey harf eşlemesi: İ I ı → i, Ö ö → o, Ü ü → u, Ş ş → s, Ç ç → c,
Ğ ğ → g; diğerleri küçük harfe çevrilir.
```

### P-1.6 – Cihaz ve internet servisleri

```text
Her servisi soyut sınıf ve cihazda çalışan sınıf (DeviceDirectionsService, DevicePhoneService, DeviceShareService,
DeviceLocationService) olarak yaz; örneğine instance alanıyla ulaşılır (P-1.2). Hiçbiri ekrana istisna sızdırmaz.

lib/services/directions_service.dart: DirectionsService, yol tarifini telefonun harita uygulamasında açar.
- openTo(LatLng destination) → Future<bool>: iOS ve macOS'ta Apple Haritalar (maps.apple.com ?daddr=), diğerlerinde
  Google Haritalar yol tarifi adresi (www.google.com/maps/dir/?api=1&destination=). Açılamazsa false döner.
- openPage(Uri page) → Future<bool>: harita verisinin telif sayfası gibi web adreslerini açar.

lib/services/phone_service.dart: PhoneService.
- dial(number) → Future<bool>: numaradaki boşlukları temizleyip tel: adresini açar; aramayı kişi kendisi başlatır. Telefon
  özelliği olmayan cihazda false döner.

lib/services/share_service.dart: ShareService, metni telefondaki uygulamalarla paylaşır.
- shareText(text, {String? subject, Rect? origin}) → Future<bool>: paylaşım penceresi açılamazsa (istisna ya da
  ShareResultStatus.unavailable) metin panoya kopyalanır ve false döner. origin, iPad'de pencerenin açılacağı düğmenin yeridir.

lib/services/location_service.dart: LatLng'yi (latlong2) ve core/app_failure.dart dosyasını da dışa aktarsın.
- LocationFailure(message, {needsSettings}): AppFailure'dan türer. needsSettings (bool, varsayılan false) doğruysa izin
  yalnızca telefonun ayarlarından açılabilir.
- LocationService.current() → Future<LatLng>: şu anki konum; gerekirse izin ister, alınamazsa LocationFailure fırlatır.
- currentIfAllowed() → Future<LatLng?>: izin daha önce verildiyse konum; izin istemez, alınamazsa null.
- addressOf(LatLng point) → Future<String?>: konumun mahalle ve sokak adı; bulunamazsa ya da hata olursa null. Adres Türkçe
  (Geocoding, tr_TR) sorulur.
- openSettings() → Future: telefonun ŞehirCep izinlerini açar.
- Konum yüksek doğrulukla (LocationAccuracy.high) en çok 15 saniye, adres en çok 8 saniye beklenir.
- Hata açıklamaları: konum özelliği kapalı → "Telefonunuzun konum özelliği kapalı. Konumu açıp tekrar deneyin
  ya da yeri haritadan seçin."; izin kalıcı kapalı → "Konum izni kapalı. Ayarlardan izin verebilir ya da yeri
  haritadan seçebilirsiniz." (needsSettings); izin verilmedi → "Konum izni verilmedi. Yeri haritadan
  seçebilirsiniz."; diğer → "Konumunuz alınamadı. Tekrar deneyin ya da yeri haritadan seçin."
- addressFromPlacemark(Placemark place) → String?: "Kızılay Mah., Atatürk Bulvarı No: 28, Çankaya" biçiminde kısa adres.
  Parçalar sırasıyla: subLocality; cadde (thoroughfare, varsa " No: " ile subThoroughfare; thoroughfare boşsa street);
  ilçe (subAdministrativeArea, boşsa locality). "Mah." gibi ek eklenmez, boş ve yinelenen parça atlanır, parçalar ", " ile
  birleşir; hiç parça yoksa null.

lib/services/web_data.dart içinde internetten okuma işlevlerini yaz:
- fetchJson(client, Uri url): 12 saniye bekler (TimeoutException); 200 dışındaki cevapta http.ClientException, JSON nesnesi
  olmayan cevapta FormatException fırlatır.
- polled(read, {Duration every}): dinleme başlayınca hemen okur, sonra verilen aralıkla yeniler; okunamayan yenileme hata olarak
  iletilir ama akış sürer; dinleme bitince zamanlayıcı kapanır.

fetchJson 200 dışında "Beklenmeyen cevap", nesne olmayan cevapta "JSON nesnesi bekleniyordu" açıklamalı hata verir; ekranda bu
teknik metinler değil, P-8.2 açıklamaları görünür.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/01-project-setup.md](../screens/01-project-setup.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-1.1** Uygulama Türkçe sistem yazılarıyla açılır; metin alanının seçim menüsü de Türkçedir.
- **AC-1.2** Selamlama saate göre değişir; tarih ve göreli zaman Türkçe yazılır.
- **AC-1.3** Arama anahtarı Türkçe harf ve büyük/küçük harf farkını yok sayar.
- **AC-1.4** Kısa adres mahalle, sokak ve ilçe sırasıyla yazılır; eksik ve tekrar eden parçalar atlanır.
- **AC-1.5** Ekran dosyalarında Firestore ya da Authentication paketi içe aktarılmaz.

## Kapsam Dışı

Ücretli Firebase hizmetleri, telefon bildirimi (push), çoklu dil ve karanlık tema.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-1.1 | `pubspec.yaml`, `analysis_options.yaml` |
| P-1.3 | `lib/firebase_options.dart`, `lib/services/firebase_emulator.dart`, `firebase.json`, `firestore.indexes.json` |
| P-1.4 | `lib/main.dart`, `lib/app.dart` |
| P-1.5 | `lib/core/app_failure.dart`, `lib/core/date_texts.dart`, `lib/core/distance_text.dart`, `lib/core/money_text.dart`, `lib/core/search_text.dart` |
| P-1.6 | `lib/services/directions_service.dart`, `lib/services/phone_service.dart`, `lib/services/share_service.dart`, `lib/services/location_service.dart`, `lib/services/web_data.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/device_services_test.dart`

- AC-1.4 Kısa adres: Mahalle, sokak ve ilçe sırasıyla yazılır
- AC-1.4 Kısa adres: Eksik ve tekrar eden parçalar atlanır

`test/home_and_notifications_test.dart`

- AC-1.2 Tarih metinleri: Selamlama günün saatine göre değişir
- AC-1.2 Tarih metinleri: Uzun tarih Türkçe ay ve gün adıyla yazılır
- AC-1.2 Tarih metinleri: Göreli zaman ve gün grupları

`test/locale_test.dart`

- AC-1.1 Uygulama Türkçe sistem yazılarıyla açılır
- AC-1.1 Metin alanındaki seçim menüsü Türkçedir

`test/transport_screen_test.dart`

- AC-1.3 Arama anahtarı Türkçe harfleri sadeleştirir
