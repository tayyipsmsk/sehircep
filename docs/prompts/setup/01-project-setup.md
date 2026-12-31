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
- Her servis ve depo soyut bir sınıftır; `static X instance = ...` alanıyla ulaşılır. Testler bu alana
  bellekte çalışan sahte sınıf koyar.
- Ortak durum tutan sınıflar ChangeNotifier'dır, `static final instance` ile tektir; ekranlar
  ListenableBuilder ile dinler. Yalnızca tek ekranı ilgilendiren durum StatefulWidget içinde kalır.
- İçe aktarmalar `package:sehircep/...` biçimindedir.
- Sınıf ve değişken adları İngilizce, kullanıcıya görünen metinler ve açıklama yorumları Türkçedir.
```

### P-1.3 – Firebase ve platform ayarları

```text
Projeyi FlutterFire CLI ile bir Firebase projesine bağla: Authentication (e-posta ve şifre) ile Cloud
Firestore (bölge europe-west3). Ücretsiz Spark planı kullanılır; Storage, Functions ve Cloud Messaging yoktur.

lib/services/firebase_emulator.dart:
- const useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR')
- const authEmulatorPort = 9099, firestoreEmulatorPort = 8085; String get firebaseEmulatorHost: adres Android öykünücüsünde 10.0.2.2, diğerlerinde localhost.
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

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/main.dart
- Future<void> main()
lib/app.dart
- SmartCityApp()
```

### P-1.5 – Ortak yardımcılar

```text
lib/core/ altında şu dosyaları yaz. Bu işlevler yan etkisizdir ve birim testiyle denenir.

// lib/core/app_failure.dart
// Kullanıcıya gösterilecek işlem hatası (giriş, kayıt, veri okuma/yazma). [message] doğrudan ekranda
// gösterilecek Türkçe metindir.
class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;
  String toString() => message;
}
AppFailure, kullanıcıya gösterilecek Türkçe açıklamayı taşıyan tek hata türüdür; depo ve servisler
kendi hatalarını buna çevirir.

// lib/core/date_texts.dart
// Tarih ve saatle ilgili kullanıcıya gösterilen Türkçe metinler.
// Günün saatine göre selamlama: Günaydın, İyi günler, İyi akşamlar, İyi geceler.
String greetingFor(DateTime time);
// Örnek: "18 Aralık Cuma".
String longDate(DateTime time) => '${time.day} ${_months[time.month - 1]} ${_weekdays[time.weekday - 1]}';
// Gün ve ay, ör. "18 Aralık".
String shortDate(DateTime time) => '${time.day} ${_months[time.month - 1]}';
// Yılıyla birlikte, ör. "18 Aralık 2026".
String fullDate(DateTime time) => '${shortDate(time)} ${time.year}';
// Saat, ör. "13.15".
String clockTime(DateTime time) => '${time.hour.toString().padLeft(2, '0')}.${time.minute.toString().padLeft(2,
    '0')}';
// Gün ve saat, ör. "24 Aralık Perşembe, 13.15".
String dateAndTime(DateTime time) => '${longDate(time)}, ${clockTime(time)}';
// Yakın günler adıyla, diğerleri tarihiyle: Bugün, Yarın, Dün, "2 Aralık".
String nearDay(DateTime time, DateTime now);
// Bildirim listelerinde kullanılan grup adı: Bugün, Dün, Daha önce.
String dayGroupOf(DateTime time, DateTime now);
// Örnek: "5 dk önce", "2 saat önce", "Dün 14.30", "3 gün önce", "2 Aralık".
String relativeTime(DateTime time, DateTime now);
greetingFor: 05–11 Günaydın, 11–17 İyi günler, 17–22 İyi akşamlar, diğer saatler İyi geceler.
relativeTime: 1 dakikadan az "Şimdi"; aynı gün "5 dk önce", "2 saat önce"; dün "Dün 14.30"; 7 günden az
"3 gün önce"; sonrası "2 Aralık". Gün farkı geçen saatle değil, takvim günüyle hesaplanır.

// lib/core/distance_text.dart
// "240 m", bir kilometreden sonra "1,2 km".
String distanceLabel(double meters) => meters < 1000 ? '${meters.round()} m' : '${(meters /
    1000).toStringAsFixed(1).replaceAll('.', ',')} km';
// lib/core/money_text.dart
// Kuruş cinsinden tutarın ekrandaki yazımı: 125000 → "1.250,00 ₺". Tutarlar yuvarlama hatası olmasın diye her
// yerde tam sayı kuruş olarak tutulur.
String liraText(int kurus);
// Dar alanlar için kısa yazım: 1.000 ₺ ve üstünde kuruş yazılmaz, 602829 → "6.028 ₺".
String shortLiraText(int kurus);
Para her yerde kuruş cinsinden tam sayıdır.

// lib/core/search_text.dart
// Türkçe harf ve büyük/küçük harf farkını yok sayan arama anahtarı; "ŞEHİR" ile "sehir" aynı sonucu verir.
String searchKey(String text);
// `graves` belgelerindeki `searchKeys` alanının en uzun öneki (`tool/firebase/city_data.mjs` ile aynı).
const longestSearchPrefix = 15;
// Addaki her sözcüğün iki harften başlayan önekleri: "meh" yazınca "Mehmet" bulunur.
List<String> searchPrefixes(String name);
searchKey: İ, I, ı → i; ö → o; ü → u; ş → s; ç → c; ğ → g; kalanı küçük harf.
searchPrefixes: addaki her sözcüğün 2 ile 15 harf arasındaki önekleri; "meh" yazınca "Mehmet" bulunur.
nearDay: takvim gününe göre "Bugün", "Yarın", "Dün", diğer günler shortDate. dayGroupOf: bugün, dün, diğer bütün tarihler
"Daha önce". shortLiraText: 1.000 ₺'nin altında liraText; üstünde en yakın liraya yuvarlanır, ",00" yazılmaz. Eksi tutarın işareti
kısa çizgi değil, eksi karakteridir (U+2212): "−0,05 ₺".
relativeTime: gelecekteki zaman da "Şimdi" olur; dünden önceki günlerde geçen 24 saat değil takvim günü sayılır.

Ay adları: Ocak, Şubat, Mart, Nisan, Mayıs, Haziran, Temmuz, Ağustos, Eylül, Ekim, Kasım, Aralık. Gün adları: Pazartesi, Salı,
Çarşamba, Perşembe, Cuma, Cumartesi, Pazar. searchKey harf eşlemesi: İ I ı → i, Ö ö → o, Ü ü → u, Ş ş → s, Ç ç → c,
Ğ ğ → g; diğerleri küçük harfe çevrilir.
```

### P-1.6 – Cihaz ve internet servisleri

```text
Her biri soyut sınıf + cihaz sınıfı olacak şekilde yaz. Hiçbiri ekrana istisna sızdırmaz.

// lib/services/directions_service.dart
// Yol tarifini telefonun harita uygulamasında açar.
abstract class DirectionsService {
  static DirectionsService instance = DeviceDirectionsService();
  // Açılamazsa `false` döner.
  Future<bool> openTo(LatLng destination);
  // Harita verisinin telif sayfası gibi web adresleri.
  Future<bool> openPage(Uri page);
}
iOS ve macOS'ta Apple Haritalar (maps.apple.com ?daddr=), diğerlerinde Google Haritalar yol tarifi adresi
(www.google.com/maps/dir/?api=1&destination=) açılır.

// lib/services/phone_service.dart
// Telefonun arama ekranını numara yazılı olarak açar; aramayı kişi başlatır.
abstract class PhoneService {
  static PhoneService instance = DevicePhoneService();
  // Açılamazsa (telefon özelliği olmayan cihaz) `false` döner.
  Future<bool> dial(String number);
}
Numaradaki boşlukları temizle, `tel:` adresini aç; aramayı kişi kendisi başlatır.

// lib/services/share_service.dart
// Metni telefondaki uygulamalarla (mesaj, e-posta vb.) paylaşır.
abstract class ShareService {
  static ShareService instance = DeviceShareService();
  // Paylaşım penceresi açılamazsa metin panoya kopyalanır ve `false` döner. [origin], iPad'de pencerenin
  // açılacağı düğmenin yeridir.
  Future<bool> shareText(String text, {String? subject, Rect? origin});
}

// lib/services/location_service.dart
// dışa aktarır (export): package:latlong2/latlong.dart show LatLng, core/app_failure.dart
// Konum alınamadı. [needsSettings] doğruysa izin yalnızca telefonun ayarlarından açılabilir.
class LocationFailure extends AppFailure {
  const LocationFailure(super.message, {this.needsSettings = false});
  final bool needsSettings;  // varsayılan: false
}
// Telefonun konumu ve konumdan adres bulma.
abstract class LocationService {
  static LocationService instance = DeviceLocationService();
  // Şu anki konum; gerekirse kullanıcıdan izin ister. Alınamazsa [LocationFailure] fırlatır.
  Future<LatLng> current();
  // İzin daha önce verildiyse şu anki konum; izin istemez, alınamazsa `null`.
  Future<LatLng?> currentIfAllowed();
  // Konumun mahalle ve sokak adı; bulunamazsa `null`.
  Future<String?> addressOf(LatLng point);
  // Telefonun ŞehirCep izinlerini açar.
  Future<void> openSettings();
}
// "Kızılay Mah., Atatürk Bulvarı No: 28, Çankaya" biçiminde kısa adres.
String? addressFromPlacemark(Placemark place);
- Konum LocationAccuracy.high ile en çok 15 saniye, adres en çok 8 saniye beklenir.
- Hata açıklamaları: konum özelliği kapalı → "Telefonunuzun konum özelliği kapalı. Konumu açıp tekrar deneyin
  ya da yeri haritadan seçin."; izin kalıcı kapalı → "Konum izni kapalı. Ayarlardan izin verebilir ya da yeri
  haritadan seçebilirsiniz." (needsSettings); izin verilmedi → "Konum izni verilmedi. Yeri haritadan
  seçebilirsiniz."; diğer → "Konumunuz alınamadı. Tekrar deneyin ya da yeri haritadan seçin."
- addressFromPlacemark: mahalle, "sokak No: kapı", ilçe; boş ve tekrar eden parçaları atla.

lib/services/web_data.dart:
- fetchJson(client, url): 12 saniye bekler (TimeoutException); 200 dışındaki cevapta http.ClientException, JSON nesnesi olmayan
  cevapta FormatException fırlatır.
- polled(read, every): dinleme başlayınca hemen okur, sonra verilen aralıkla yeniler; okunamayan yenileme
  hata olarak iletilir ama akış sürer; dinleme bitince zamanlayıcı kapanır.
shareText: paylaşım penceresi açılamazsa (istisna ya da ShareResultStatus.unavailable) metin panoya kopyalanır ve false döner.
addressFromPlacemark alanları: subLocality; thoroughfare + " No: " + subThoroughfare (thoroughfare boşsa street);
subAdministrativeArea, boşsa locality. "Mah." gibi ek eklenmez.
addressFromPlacemark parçaları sırasıyla subLocality, cadde (thoroughfare varsa "{cadde} No: {subThoroughfare}", numara yoksa yalnız
cadde; thoroughfare boşsa street) ve ilçe (subAdministrativeArea, yoksa locality); boş ve yinelenen parça atlanır, ", " ile
birleşir, hiç parça yoksa null. Adres Geocoding(locale: Locale('tr', 'TR')) ile sorulur; bulunamazsa ya da hata olursa null.

fetchJson 200 dışında "Beklenmeyen cevap", nesne olmayan cevapta "JSON nesnesi bekleniyordu" açıklamalı hata verir; ekranda bu
teknik metinler değil, P-8.2 açıklamaları görünür.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/services/web_data.dart
- Future<Map<String, dynamic>> fetchJson(http.Client client, Uri url) → Herkese açık bir internet servisinden JSON
  okur.
- Stream<T> polled<T>(Future<T> Function() read, {required Duration every}) → Canlı izlenemeyen bir kaynağı (ör.
  internet servisi) hemen okur, dinlendiği sürece every aralığıyla yeniler.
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
