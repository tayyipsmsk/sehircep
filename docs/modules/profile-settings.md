# Profil ve Ayarlar

| | |
|---|---|
| **Gereksinimler** | FR-9.3 – FR-9.6 |
| **Roller** | Vatandaş; fotoğraf ve şifre bütün roller |
| **Promptlar** | [17 – Profil ve Ayarlar](../prompts/modules/17-profile-settings.md) |

## 1. Amaç ve Kapsam

Kullanıcının bilgilerini, bildirim tercihlerini, şifresini ve profil fotoğrafını yönetmesini; yardım ve yasal metinlere ulaşmasını sağlar.

Kapsam dışı: E-posta adresini değiştirme, uygulamadan hesap silme, dil ve koyu tema seçimi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `ProfileDetails` | Telefon, mahalle, bildirim tercihleri | P-3.1 |
| `NotificationTopic` | Dört bildirim konusu | P-3.1 |
| `HelpArticle` | Soru ve yanıt | P-3.5 |
| `PhotoCrop` | Fotoğrafın seçilen kare bölümü | P-9.1 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `users` | Ad, telefon, mahalle, `notificationPrefs` |
| `profile_photos` | Profil fotoğrafı; belge kimliği kullanıcı kimliğidir |
| `help_articles` | Sık sorulan sorular |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Profil ve Ayarlar** | Kişi kartı; Hesap, Tercihler ve Destek grupları; çıkış |
| **Kişisel Bilgiler** | Ad, telefon ve mahalle düzenlenir; e-posta salt okunurdur |
| **Bildirim Tercihleri** | Konu başına anahtar; değişiklik hemen kaydedilir |
| **Fotoğrafı yerleştir** | Kare çerçevede kaydırma ve yakınlaştırma |
| **Şifre Değiştir** | Mevcut ve yeni şifre |
| **Gizlilik ve İzinler** | İzinlerin nedenleri ve yasal metinler |
| **Yardım ve Destek** | Aranabilir sorular ve Belediye Çağrı Merkezi |

Personel aynı bileşenleri panelindeki **Hesabım** sekmesinde kullanır.

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Kaydedilen ad ana sayfaya ve menüye hemen yansır.
2. Profil fotoğrafını yalnızca sahibi görür; fotoğraf yoksa rol renginde baş harf gösterilir.
3. Fotoğraf kare kesilir ve en çok 200 KB olarak saklanır.
4. Şifre değiştirmek için önce mevcut şifre doğrulanır.
5. Yeni şifre en az 8 karakterdir, harf ve rakam içerir, eskisinden farklıdır.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `SessionStore.saveProfile` → `UserRepository` | Kişisel bilgiler |
| `ProfileStore` | `setNotification`, `loadPhoto`, `savePhoto`, `removePhoto` |
| `ProfilePhotoRepository` | `profile_photos` okuma ve yazma |
| `AuthService.changePassword` | Yeniden doğrulama ve şifre değişikliği |

## 7. Kimlik Doğrulama ve Yetki

- Ekran giriş ister. Kişi yalnızca kendi belgesinin izin verilen alanlarını değiştirir; rol, birim ve hesap durumu kapalıdır.
- `profile_photos` belgesini yalnızca sahibi okur, yazar ve siler; listelenemez.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Ad boş | "Ad ve soyad girin." |
| Telefon hatalı | "0 5XX XXX XX XX biçiminde bir cep telefonu girin." |
| Tercih kaydedilemedi | Anahtar eski yerine döner, neden yazılır |
| Fotoğraf kaydedilemedi | Eski fotoğraf kalır |
| Fotoğraf okunamadı | Giriş engellenmez, baş harf gösterilir |

## 9. Diğer Modüllerle İlişki

Tercihler [Bildirimler](notification.md) listesini süzer. Şifre ve çıkış [Kimlik Doğrulama](authentication.md) modülünün servisleridir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-17.1 | Kişisel bilgiler kaydedilir; değişen ad ana sayfaya ve menüye hemen yansır. | `profile_screen_test.dart` (3) |
| AC-17.2 | Bildirim tercihleri kalıcıdır. | `auth_flow_test.dart` (1)<br>`profile_screen_test.dart` (1) |
| AC-17.3 | Çıkış yapınca oturum kapanır ve giriş ekranı açılır. | `profile_screen_test.dart` (1) |
| AC-17.4 | Yeni şifre kuralları denetlenir. | `auth_flow_test.dart` (1)<br>`profile_screen_test.dart` (1) |
| AC-17.5 | Yasal metinler, yardım soruları ve çağrı merkezi çalışır. | `profile_screen_test.dart` (4) |
| AC-17.6 | Profil fotoğrafı yerleştirilir, kaydedilir, kaldırılır; hata eskisini bozmaz ve girişi engellemez. | `profile_photo_test.dart` (9) |
| AC-17.7 | Fotoğraf yoksa baş harf, rolün renginde görünür. | `user_avatar_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Kullanıcı görseli her yerde `UserAvatar` ile çizilir.
- Fotoğraf önce depoya yazılır, başarılıysa ekrana yansıtılır.
- Çağrı merkezi numarası `AppBrand.callCenter` alanından okunur.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-17.1](../prompts/modules/17-profile-settings.md) Profil deposu | `profile_store.dart`, `profile_photo_repository.dart` |
| [P-17.2](../prompts/modules/17-profile-settings.md) Profil ve Ayarlar ekranı | `profile_screen.dart`, `profile_widgets.dart` |
| [P-17.3](../prompts/modules/17-profile-settings.md) Profil fotoğrafı | `profile_photo.dart`, `user_avatar.dart` |
| [P-17.4](../prompts/modules/17-profile-settings.md) Şifre, gizlilik ve yardım | `profile_support_screens.dart` |
