# Ana Sayfa

| | |
|---|---|
| **Gereksinimler** | FR-1.5, FR-4.4, FR-8.3, FR-8.4, FR-8.8 |
| **Roller** | Bütün roller ve misafir |
| **Promptlar** | [08 – Vatandaş Ana Sayfası](../prompts/modules/08-citizen-home.md), [11 – Talep Yönetimi](../prompts/modules/11-ticket-management.md), [12 – Saha Görevleri](../prompts/modules/12-field-tasks.md), [18 – Kullanıcı, Rol ve Birim Yönetimi](../prompts/modules/18-user-role-management.md), [19 – İzleme ve Raporlar](../prompts/modules/19-reporting.md) |

## 1. Amaç ve Kapsam

Her rolün uygulamayı açtığında gördüğü ilk ekrandır. Vatandaşa şehrin güncel durumunu ve hizmetleri, personele bekleyen işlerini gösterir.

Kapsam dışı: Ana sayfanın kişiye göre düzenlenmesi, bileşen ekleme ve kaldırma.

## 2. Veri Modelleri

| Model | Kullanım | Prompt |
|---|---|---|
| `CityWeather`, `DayForecast` | Hava durumu kartı ve beş günlük tahmin | P-3.5 |
| `MarketRates` | Dolar, euro, gram altın, gram gümüş | P-3.5 |
| `CityStory`, `StoryChannel` | Durum halkaları | P-3.5 |
| `NewsItem` | Şehirdeki Gelişmeler kartları | P-3.5 |
| `OperationTicket`, `OperationActivity` | Personel özetleri ve son işlemler | P-3.2 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `city_stories`, `duty_pharmacies`, `death_notices` | Durum halkaları |
| `news` | Son beş gelişme |
| `notifications` | Zildeki okunmamış sayısı |
| `reports`, `ticket_activities` | Personel ana sayfalarındaki sayılar ve son işlemler |

## 4. Ekranlar

| Rol | Ekran | İçerik |
|---|---|---|
| Vatandaş, misafir | `CitizenHomeScreen` | Selamlama, hava durumu, durum halkaları, gelişmeler, kurlar, alt çubuk, sol panel |
| Birim Yöneticisi | `UnitManagerPanel` | Bekleyen iş kartı, birim durumu, son işlemler |
| Saha Ekibi | `FieldTeamPanel` | Sıradaki görev, görev durumu, son işlemler |
| Sistem Yöneticisi | `AdminPanel` | Belediye geneli açık talep, birimlere göre dağılım, son işlemler |
| Gözlemci | `ObserverPanel` | Belediye geneli sayılar, açık talep aşamaları, son işlemler |

Beş ekran da aynı marka satırını, saate göre değişen selamlamayı ve kart dilini kullanır. Vatandaş ana sayfası olağan telefonlarda kaydırma gerektirmez.

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Durum halkası yalnızca yayında bir durum varken görünür; hiç durum yoksa satır yer kaplamaz.
2. Görülmemiş durum renkli, görülmüş durum gri halkayla ayrılır.
3. Sol panel iki gruptur: **Hizmetler** ve **Şehir Yaşamı**. Menü adı, açılan ekranın başlığıyla aynıdır.
4. Misafir herkese açık öğeleri kullanır; Arıza Bildir, İşlemlerim, Bildirimler ve Profil giriş ister.
5. Personel ana sayfasındaki her sayı, o sayının süzülmüş listesini açar.
6. `viewStatistics` yetkisi kapalıysa istatistik sayıları gösterilmez.

## 6. Backend İletişimi

| Kaynak | İçerik | Yenilenme |
|---|---|---|
| `CityStatus`, `CityContentRepository` | Durumlar ve haberler | Canlı |
| `OperationsStore` | Talepler ve işlemler | Canlı |
| `WeatherService` → Open-Meteo | Hava durumu | 30 dakikada bir |
| `MarketService` → currency-api | Kurlar | Saatte bir; birinci adres açılmazsa yedeği |

Hava durumu için kullanıcının değil, şehir merkezinin konumu gönderilir.

## 7. Kimlik Doğrulama ve Yetki

Şehir içeriği herkese açıktır. Bildirim sayısı yalnızca alıcısına, talep özetleri yalnızca o talepleri görebilen personele okunur ([06](../06-authentication-authorization.md#5-koleksiyon-erişimi)).

## 8. Hata Yönetimi ve Doğrulama

- Her bölüm kendi durumunu yönetir; hava durumu alınamazsa haberler ve kurlar çalışmaya devam eder.
- Kart yükseklikleri yüklenirken, hatada ve veriyle aynı kalır; sayfa zıplamaz.
- Hatalı bölümde "Yenile" ya da "Tekrar dene" bulunur.

## 9. Diğer Modüllerle İlişki

Bütün modüllerin giriş noktasıdır. Durumlar ve haberler [Şehir Bilgisi](city-information.md), bildirim sayısı [Bildirimler](notification.md), özetler [Talep Yönetimi](ticket-management.md) modülünden gelir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-8.1 | Olağan telefon ekranlarında ana sayfa kaydırma gerektirmez. | `home_layout_test.dart` (3) |
| AC-8.2 | Halka yalnızca yayında durum varken görünür; görülen ve görülmeyen durum ayırt edilir. | `city_stories_test.dart` (8) |
| AC-8.3 | Hava durumu ve kurlar yüklenir, yenilenir; alınamazsa yeniden denenir. | `home_live_cards_test.dart` (10) |
| AC-8.4 | Sol paneldeki her öğe, adıyla aynı başlıklı ekranı açar. | `city_news_test.dart` (1)<br>`city_places_test.dart` (3) |
| AC-8.5 | Bildirim zilinde okunmamış sayısı görünür, bildirimler okundu yapılınca azalır. | `home_and_notifications_test.dart` (AC-13.3) |
| AC-8.6 | Selamlama saate göre değişir; misafirde ad yerine "Hoş geldiniz" yazar. | `home_and_notifications_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Selamlama ve tarih metinleri `core/date_texts.dart` işlevleriyle üretilir.
- Dış servis cevabı eksikse `FormatException` verilir; ekranda uydurma değer gösterilmez.
- Personel ana sayfaları `StaffShell`, `StaffGreeting` ve `StaffStatusStrip` ile kurulur; aynı düzen yeniden yazılmaz.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-8.1](../prompts/modules/08-citizen-home.md) Hava durumu ve kur servisleri | `weather_service.dart`, `market_service.dart` |
| [P-8.2](../prompts/modules/08-citizen-home.md) Hava durumu ve kur kartları | `home_live_cards.dart` |
| [P-8.3](../prompts/modules/08-citizen-home.md) Ana sayfa | `citizen_home.dart` |
| [P-11.2](../prompts/modules/11-ticket-management.md) Personel iskeleti ve talep bileşenleri | `staff_shell.dart`, `operation_widgets.dart` |
| [P-11.3](../prompts/modules/11-ticket-management.md) Birim Yöneticisi paneli ve talep listesi | `unit_manager_panel.dart`, `manager_records_page.dart` |
| [P-12.1](../prompts/modules/12-field-tasks.md) Saha paneli | `field_team_panel.dart` |
| [P-18.1](../prompts/modules/18-user-role-management.md) Yönetici paneli ve ortak bileşenler | `admin_panel.dart`, `admin_widgets.dart` |
| [P-19.1](../prompts/modules/19-reporting.md) Gözlemci paneli | `observer_panel.dart` |
