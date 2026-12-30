# 20 – Test ve Kalite

**Amaç:** Kabul kriterlerinin tamamını internete ve Firebase'e bağlanmadan doğrulayan testleri ve teslim öncesi kalite adımlarını tanımlamak.

**Bağlam:** Bütün kümeler. Her kümenin sonunda o kümeye ait test senaryolarının adları listelidir; testler kümeyle birlikte yazılır.

## Promptlar

### P-20.1 – Test altyapısı

```text
Mock paketi kullanma. test/support/ altında her soyut servis ve depo için bellekte çalışan bir sahte sınıf yaz
(implements); gerçek davranışın kurallarını taşısın: örneğin sahte rapor deposu geçişte beklenen durumu denetler, işlem
kaydını ve bildirimi birlikte yazar; sahte giriş servisi yanlış şifreyi reddeder.

- fake_backend.dart: FakeBackend (sahte nesnelerin tamamı ve install()), FakeAuthService, FakeUserRepository,
  FakeProfilePhotoRepository, FakeOrganizationRepository. Her rolden en az bir hazır hesap, P-5.2 birimleri ve
  AccessControl.defaults yetkileri.
- fake_reports.dart: LiveSource (önce son değeri, sonra her değişikliği gönderen canlı kaynak), FakeReportRepository (beş
  hazır bildirim: biri yeni, biri atanmış, üçü işlemde), FakeReportPhotoRepository, FakeNotificationRepository,
  FakeLocationService, FakePhotoService, FakeDirectionsService; 8x8 geçerli JPEG testPhoto.
- fake_death_notices.dart: iki mezarlık, dört örnek mezar kaydı, FakeDeathNoticeRepository, FakeCemeteryRepository,
  FakePhoneService, FakeShareService.
- fake_transit.dart: dört durak; hat 101 (3 durak, 0/5/12. dakika, 06.30–23.00, 15 dk) ve hat 102 (3 durak, 0/6/14.
  dakika, 06.45–22.45, 20 dk); FakeTransitRepository, FakeTransitCardRepository.
- fake_city_content.dart: haberler, durumlar, yedi günlük 19.00–09.00 nöbet, dört eczane, dört yer, üç yardım sorusu;
  FakeCityContentRepository. fake_city_today.dart: FakeWeatherService, FakeMarketService.

Ortak kurallar: failNext bir sonraki işlemde, streamFailure/failure doluyken izlemede hata verir; çağrılar listelerde
tutulur (aranan numaralar, paylaşılan metinler, açılan adresler). test/flutter_test_config.dart her testten önce
FakeBackend.install çağırır: bütün instance alanlarına sahteleri koyar, mağazaları sıfırlar, CityMap.tilesEnabled = false
yapar.
```

### P-20.2 – Test yazım kuralları

```text
- Ekran testleri önemli akışı kullanıcı gibi yürütür: dokunur, yazar, görünen Türkçe metni denetler.
- Her ekran dar ekranda (320–360 genişlik) ve büyük yazıda (1.3–1.6) taşma hatası vermeden açılır.
- Yükleniyor, hata + tekrar dene ve boş durumlar ayrı denenir.
- Yetki testleri hem izin verilen hem reddedilen kullanıcıyla yapılır.
- Test adı "AC-x.y …" ile başlar ve Türkçe tam cümledir.
- Rastgele değer ve gerçek saat kullanılacaksa saat dışarıdan verilir.

test/widget_test.dart uçtan uca vatandaş akışlarını dener: giriş, kayıt, ana sayfadan bildirim oluşturup İşlemlerim'de
görme, haritada süzme ve destekleme, profil ekranları.
```

### P-20.3 – Güvenlik kuralı testleri

```text
P-4.7'deki testleri Firebase öykünücüsünde çalıştır (firebase.json: auth 9099, firestore 8085):

npx firebase-tools@14 emulators:exec --only firestore "npm --prefix tool/firebase run test:rules"
```

### P-20.4 – Teslim öncesi kalite adımları

```text
Her değişiklikten sonra sırayla:
1. dart format (yalnızca değişen dosyalar)
2. flutter analyze – uyarı kalmaz
3. flutter test – bütün testler geçer
4. Güvenlik kuralları değiştiyse P-20.3
5. Değişiklik önceki davranışı bozduysa nedeni bulunur; test silinerek ya da gevşetilerek geçirilmez
6. İlgili prompt ve belge güncellenir

Android paketi: flutter build apk --release --split-per-abi --target-platform android-arm64
```

## Kabul Kriterleri

- **AC-20.1** Testler internete ve Firebase'e bağlanmadan çalışır.
- **AC-20.2** Uygulama Türkçe sistem yazılarıyla açılır; temel vatandaş akışları uçtan uca geçer.
- **AC-20.3** `flutter analyze` uyarısızdır; birim, ekran ve güvenlik kuralı testlerinin tamamı geçer.

## Kapsam Dışı

Görüntü karşılaştırma (golden) testleri, yük testi, cihaz çiftliği.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-20.1 | `test/flutter_test_config.dart`, `test/support/fake_backend.dart`, `test/support/fake_reports.dart`, `test/support/fake_death_notices.dart`, `test/support/fake_transit.dart`, `test/support/fake_city_content.dart`, `test/support/fake_city_today.dart` |
| P-20.2 | `test/widget_test.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/widget_test.dart`

- AC-20.2 Ana sayfa hava durumu, haber ve piyasa alanlarını gösterir
- AC-20.2 Profil tercihleri ve destek ekranları dar ekranda açılır
- AC-20.2 Profil bilgileri bu ekran açıkken güncellenir
- AC-20.2 Giriş ekranı temel öğeleri gösterir
- AC-20.2 Vatandaş menüsü ve doğrudan arıza bildirimi açılır
