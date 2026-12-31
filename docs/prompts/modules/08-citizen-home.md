# 08 – Vatandaş Ana Sayfası

**Amaç:** Hava durumu, şehir durumları, gelişmeler ve kurları tek ekranda, kaydırma gerektirmeden göstermek; bütün hizmetlere yol vermek.

**Bağlam:** P-7.x içerik kaynakları, P-6.8 giriş kapısı, P-2.2 logo. Gereksinimler: FR-1.5, FR-8.3, FR-8.4, FR-8.8, FR-9.2.

## Promptlar

### P-8.1 – Hava durumu ve kur servisleri

```text
// lib/services/weather_service.dart
// Uygulamayı kullanan şehrin hava durumu.
abstract class WeatherService {
  static WeatherService instance = OpenMeteoWeatherService();
  // Veri kaynağının sayfası; kullanım şartı gereği hava durumunun yanında bağlantısı verilir.
  static final source = Uri.parse('https://open-meteo.com/');
  // Şimdiki hava; ekran açık kaldıkça yenilenir.
  Stream<CityWeather> watch();
}
// Open-Meteo cevabını okur; eksik cevapta [FormatException] fırlatır.
CityWeather weatherFrom(Map<String, dynamic> data);
Open-Meteo (anahtar gerektirmez): https://api.open-meteo.com/v1/forecast; latitude ve longitude AppBrand.mapCenter,
current=temperature_2m,apparent_temperature,weather_code,is_day, daily=weather_code,temperature_2m_max,
temperature_2m_min, forecast_days=5, timezone=auto. 30 dakikada bir yenilenir (P-1.6 polled). Sıcaklıklar tam sayıya
yuvarlanır; eksik cevap FormatException.

// lib/services/market_service.dart
// Döviz ve değerli maden fiyatları.
abstract class MarketService {
  static MarketService instance = OpenMarketService();
  // Günün fiyatları; ekran açık kaldıkça yenilenir.
  Stream<MarketRates> watch();
}
// Kur cevabını okur. Cevap 1 liranın karşılığını verir (1 ₺ = 0,019 dolar); burada birimin lira fiyatına
// çevrilir. Eksik cevapta [FormatException] fırlatır.
MarketRates ratesFrom(Map<String, dynamic> data);
Para birimi verisi: https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/try.min.json; açılamazsa
https://latest.currency-api.pages.dev/v1/currencies/try.min.json. Saatte bir yenilenir. 1 TL'nin karşılıkları gelir:
usd ve eur kuruşu = 100 / değer; gram altın = 100 / xau / 31.1034768, gram gümüş aynı biçimde xag ile. Değerler pozitif
değilse ya da eksikse FormatException.
Kurucular test için istemci alabilir: OpenMeteoWeatherService([http.Client? client]), OpenMarketService([http.Client? client]).

FormatException açıklamaları: "Hava durumu cevabı eksik", "Kur cevabı eksik".

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/services/weather_service.dart
- CityWeather weatherFrom(Map<String, dynamic> data) → Open-Meteo cevabını okur; eksik cevapta FormatException
  fırlatır.
lib/services/market_service.dart
- MarketRates ratesFrom(Map<String, dynamic> data) → Kur cevabını okur.
```

### P-8.2 – Hava durumu ve kur kartları

```text
lib/screens/citizen/home_live_cards.dart. Ortak kart: AppBrand.card, 16 yarıçap, cardBorder.

WeatherBadge: dolgu 8,8,12,8; hava simgesi 26 primaryDark, sıcaklık "18°" 17/w800, altında şehir adı 11 muted.
- Yüklenirken gri yer tutucu (0xFFDDE7E6), hata olursa refresh_rounded ve "Yenile" (dokununca yeniden dener).
- Ekran okuyucu: "Hava durumu, {şehir}, {n} derece, {durum}" / "Hava durumu alınamadı. Yeniden dene" / "Hava durumu
  yükleniyor".
- Dokununca alt pencere: "Hava Durumu" 20/w800, "{şehir} · saat {saat}", softTint kutuda simge 44, sıcaklık 38/w800,
  durum 15/w700, "Hissedilen {n}°"; altında 5 gün (gün adı nearDay ya da longDate, durum, en yüksek 15/w800, en düşük
  muted) ve "Hava verileri: Open-Meteo.com" bağlantısı.
- Simgeler: açık wb_sunny / gece nightlight, az ve parçalı bulutlu wb_cloudy / gece nights_stay, bulutlu cloud, sis
  foggy, yağış water_drop, kar ac_unit, fırtına thunderstorm.

MarketTicker: dolgu 14,12,14,12; currency_exchange_rounded 18, "Döviz & Değerli Madenler" 13/w800, sağda verinin
tarihi (shortDate) 11 muted. Altında dört eşit sütun, aralarında ince çizgi: USD, EUR, Gram Altın, Gram Gümüş; ad
11/w600 muted, değer 14/w800 (shortLiraText), sığmazsa küçülür. Hatada "Fiyatlar şu an alınamıyor." ve "Yenile".
Kart yüksekliği yüklenirken, hatada ve veriyle aynı kalır.

Hava simgeleri tam adlarıyla: wb_sunny_outlined, nightlight_outlined, wb_cloudy_outlined, nights_stay_outlined, cloud_outlined,
foggy, water_drop_outlined, ac_unit_rounded, thunderstorm_outlined. Pencere açıkken veri gelmediyse "Bilgi yükleniyor".

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/home_live_cards.dart
- homeCardDecoration (değeri yerleşim dosyasında) → Ana sayfadaki kartların ortak görünümü.
- WeatherBadge() → Selamlamanın yanındaki kısa hava durumu; dokununca günlük tahmin açılır.
- MarketTicker() → Döviz ve değerli maden şeridi; her değer kendi kutusunda.
```

### P-8.3 – Ana sayfa

```text
lib/screens/citizen/citizen_home.dart – CitizenHomeScreen.

Düzen (dolgu 20,4,20,14; CustomScrollView içinde SliverFillRemaining(hasScrollBody: false)). Olağan telefonlarda
sayfa kaydırma gerektirmez: haber alanı kalan yüksekliği doldurur, en az 190'dır (özel RenderObject ile en küçük iç
yükseklik). Yukarıdan aşağıya:
1. Üst satır: "Menüyü aç" (menu_rounded 28), SmartCityLogo 32, uygulama adı 20/w800, bildirim zili (okunmamış sayısı
   rozetle; ipucu "Bildirimler, {n} okunmamış"), profil görseli (UserAvatar; misafirde kişi simgesi).
2. "{Günaydın…}, {ad}" (saat DateTime.now()'dan; NowBuilder yalnızca halkalar için) headlineMedium/w800 (misafirde "Hoş geldiniz"), altında uzun tarih 14 muted; sağda WeatherBadge.
3. Durum halkaları: yatay, her biri 78 genişlik, 66'lık halka. StoryChannel sırasıyla ve yalnızca yayında durumu olan
   kanal için görünür; hiçbiri yoksa satır yer kaplamaz.
   - Yeni durum: 0xFF095A62 → 0xFF18A48F → 0xFFE8B773 geçişli halka; görülmüş: 0xFFB6C2BF; yükleniyor ya da hatalı:
     ince 0xFFCBD8D5 kenar (hatada yenile simgesi, dokununca yeniden dener). Kanal simgesi 29, ad 11, iki satır.
   - Dokununca CityStoryViewer yayındaki bütün halkalarla açılır.
   - Anahtar: story_ring_{kanal}_{unseen|seen|pending|failed}. Ekran okuyucu: "{kanal}, {n} durum, yenisi var" …
     Halkada ve hava rozetinde Semantics excludeSemantics: true ile yazılır; içteki yazılar ayrıca okunmaz.
4. "Şehirdeki Gelişmeler" 19/w800 ve "Tümü". Altında son 5 haber yana kaydırılan kartlarda (PageView, viewportFraction .94;
   padEnds varsayılan true kalır, ilk kart ortada durur):
   NewsImage, konu etiketi, tarih, başlık 14/w700 (iki satır). Altında sayfa noktaları (seçili 22x8 primaryDark, diğer
   8x8 0xFFB3C0C0). Yüklenirken "Haberler yükleniyor…", boşken "Henüz haber yok. Belediyenin duyuruları burada
   görünecek.", hatada neden ve "Tekrar dene" (haberleri ve
   hata alan bütün durum halkalarını birlikte yeniler: _news.retry ve CityStatus.retryFailed).
5. MarketTicker.

Alt çubuk (beyaz): Ana sayfa (seçili, primaryDark zemin, 14 yarıçap), Harita, ortada 52'lik primaryDark daire içinde
artı ve "Arıza Bildir", İşlemlerim, Profil. Yazılar 10, simgeler 24.

Sol panel (Drawer): üstte profil görseli 25 yarıçap, ad 17/w800, "Vatandaş Hesabı" (misafirde "Misafir" ve "Tüm
hizmetler için giriş yapın"). İki başlık altında öğeler (TintedIcon 38, ad 15/w600, 50 yükseklik):
| başlık | öğe | simge | ekran |
| Hizmetler | Ulaşım & Akıllı Durak | directions_bus_outlined | TransportScreen |
| Hizmetler | Eczaneler | medication_outlined | PharmaciesScreen |
| Hizmetler | Acil Toplanma Alanları | location_on_outlined | CityInfoScreen(assembly) |
| Hizmetler | Cenaze Hizmetleri | spa_outlined | FuneralServicesScreen |
| Şehir Yaşamı | Şehirdeki Gelişmeler | campaign_outlined | NewsScreen |
| Şehir Yaşamı | Kent Rehberi | map_outlined | CityGuideScreen |
| Şehir Yaşamı | Şehrimizi Keşfet | photo_camera_outlined | CityPlacesScreen(sight) |
| Şehir Yaşamı | Tesisler | apartment_rounded | CityPlacesScreen(facility) |
En altta sabit "Çıkış Yap" (misafirde "Giriş Yap / Kayıt Ol"); ikisi de returnToLogin.

Arıza Bildir, İşlemlerim, Bildirimler ve Profil requireSignIn ile açılır; Arıza Bildir createRequests yetkisi de ister.
Ad ya da fotoğraf profilde değişince ana sayfa ve sol panel hemen güncellenir (SessionStore dinlenir). Ekran son
bilinen kullanıcıyı tutar: oturum kapanınca, ekran kaybolana kadar ad "Misafir"e dönmez.
Alt çubuk ortak bir bileşen değildir: ana sayfa, Harita, İşlemlerim, Ulaşım ve Profil aynı görünümü kendi dosyalarındaki
özel sınıfla çizer (ölçüler yerleşim dosyalarında). "Ana sayfa": Ulaşım'da pop; Harita'da geri dönülebiliyorsa pop, yoksa pushReplacement(CitizenHomeScreen);
İşlemlerim ve Profil'de pushAndRemoveUntil(CitizenHomeScreen). TransportScreen'in onMap, onReport, onRequests ve onProfile geri çağrılarına ana
sayfa kendi açma işlevlerini (aynı giriş kapılarıyla) verir. Profil her yerden ProfileScreen(name, roleLabel: "Vatandaş hesabı",
initials: initialsOf(name)) ile açılır.

Profil düğmesi misafirde 18 yarıçaplı daire: zemin 0xFFD9E5E5, simge person_outline_rounded 0xFF18282A. Halkaların ekran okuyucu
açıklaması: "{n} durum, yenisi var", "{n} durum, görüldü", "yükleniyor" ya da "yüklenemedi, yeniden denemek için dokunun".
Simgeler: alt çubuk home_rounded, map_outlined, add_rounded, format_list_bulleted_rounded, person_outline_rounded; panelde
logout_rounded / login_rounded.
Diğer simgeler: bildirim zili notifications_none_rounded, "Şehirdeki Gelişmeler" boş kartı newspaper_outlined. Halkanın
içi: durum varken 0xFFE4EAE7 zemin ve primaryDark kanal simgesi (29), yokken zeminsiz ve 0xFF9DB0AE; hatada
refresh_rounded. Kanal adı 11.
Ortadaki düğmenin artı simgesi add_rounded 34, beyaz. Haber kartında tarih 11.5 muted. WeatherBadge yer tutucusu 34x17.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/citizen_home.dart
- CitizenHomeScreen()
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/08-citizen-home.md](../screens/08-citizen-home.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-8.1** Olağan telefon ekranlarında ana sayfa kaydırma gerektirmez.
- **AC-8.2** Halka yalnızca yayında durum varken görünür; görülen ve görülmeyen durum ayırt edilir.
- **AC-8.3** Hava durumu ve kurlar yüklenir, yenilenir; alınamazsa yeniden denenir.
- **AC-8.4** Sol paneldeki her öğe, adıyla aynı başlıklı ekranı açar.
- **AC-8.5** Bildirim zilinde okunmamış sayısı görünür, bildirimler okundu yapılınca azalır. Testi P-13 kümesindedir (AC-13.3).
- **AC-8.6** Selamlama saate göre değişir; misafirde ad yerine "Hoş geldiniz" yazar.

## Kapsam Dışı

Anlık bildirim (push), ana sayfa düzenini kişiselleştirme.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-8.1 | `lib/services/weather_service.dart`, `lib/services/market_service.dart` |
| P-8.2 | `lib/screens/citizen/home_live_cards.dart` |
| P-8.3 | `lib/screens/citizen/citizen_home.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/city_news_test.dart`

- AC-8.4 Menüdeki haber, eczane ve toplanma alanı sayfaları açılır

`test/city_places_test.dart`

- AC-8.4 Menüde Keşfet, Kent Rehberi ve Tesisler ayrı ayrı açılır
- AC-8.4 Menüdeki her madde aynı adlı sayfayı açar
- AC-8.4 Menü küçük telefonda ve büyük yazıda taşmaz, kaydırılır

`test/city_stories_test.dart`

- AC-8.2 Yalnızca durumu olan halkalar görünür
- AC-8.2 Durum yayımlanınca halka oluşur, süresi dolunca kalkar
- AC-8.2 Elektrik kesintisi ve yol çalışması da halka olur
- AC-8.2 Sığmayan halkalar yana kaydırılınca açılır
- AC-8.2 Yüklenirken soluk daireler yer tutar
- AC-8.2 Yeni duyuru gelince halka renklenir ve ondan başlar
- AC-8.2 Yüklenemeyen halka dokununca yeniden denenir
- AC-8.2 Ekran okuyucu halkanın durumunu söyler

`test/home_and_notifications_test.dart`

- AC-8.6 Ana sayfa: Selamlama, tarih ve il adı görünür; bozuk "--" değer yok

`test/home_layout_test.dart`

- AC-8.1 Ana sayfa $name ekranına kaydırmadan sığar
- AC-8.1 Uzun selamlama dar ekranda tek satırda kalır
- AC-8.1 Küçük ekranda içerik kesilmez, sayfa kaydırılır

`test/home_live_cards_test.dart`

- AC-8.3 Ana sayfa: Sıcaklık, kurlar ve kurların günü görünür
- AC-8.3 Ana sayfa: Hava durumuna dokununca günlük tahmin ve kaynak açılır
- AC-8.3 Ana sayfa: Alınamayan bilgi dokununca yeniden denenir
- AC-8.3 Ana sayfa: Dar ekranda ve büyük yazıda taşmaz
- AC-8.3 Hava durumu servisi: Cevap okunur, tahmini eksik gün atlanır
- AC-8.3 Hava durumu servisi: Kullanıcının değil şehir merkezinin konumu gönderilir
- AC-8.3 Hava durumu servisi: Sunucu hatası dinleyene hata olarak ulaşır
- AC-8.3 Kur servisi: Bir liranın karşılığı birim fiyata çevrilir
- AC-8.3 Kur servisi: İlk sunucu cevap vermezse yedeği kullanılır
- AC-8.3 Kur servisi: Büyük tutarda kuruş yazılmaz
