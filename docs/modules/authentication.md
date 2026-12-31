# Kimlik Doğrulama

| | |
|---|---|
| **Gereksinimler** | FR-1.1 – FR-1.7 |
| **Roller** | Bütün roller ve misafir |
| **Promptlar** | [06 – Kimlik Doğrulama](../prompts/security/06-authentication.md), [06 – Yetkilendirme](../prompts/security/06-authorization.md) |

## 1. Amaç ve Kapsam

Kullanıcının kayıt olmasını, giriş yapmasını, rolüne uygun ekrana yönlenmesini ve oturumunun korunmasını sağlar. Misafir girişi, şifre yenileme ve kişisel işlemlerden önce açılan giriş penceresi de bu modüldedir.

Kapsam dışı: Google, Apple ya da e-Devlet ile giriş, SMS doğrulaması, uygulamadan hesap silme.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `AppUser` | Kimlik, ad, e-posta, rol, birim, etkinlik durumu | P-3.1 |
| `UserRole` | Beş rol; ad ve açıklama | P-3.1 |
| `Permission` | 13 yetki; ad ve grup | P-3.1 |
| `ProfileDetails` | Telefon, mahalle, bildirim tercihleri | P-3.1 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `users` | Kayıtta oluşturulur, girişte okunur; belge kimliği Authentication kullanıcı kimliğidir |
| `departments` | Girişte birim adları için okunur |
| `roles` | Girişte rol yetkileri için okunur |

Alanlar: [04 – Kimlik ve Organizasyon](../04-database-design.md#3-kimlik-ve-organizasyon).

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Açılış** (`StartupScreen`) | Logo ve ad canlandırılırken oturum geri yüklenir. Bağlantı yoksa neden ve "Tekrar dene" görünür. |
| **Giriş** (`LoginScreen`) | E-posta, şifre, "Şifremi unuttum", kayıt ve misafir girişi. |
| **Kayıt Ol** (`CitizenRegistrationScreen`) | Ad soyad, e-posta, telefon, şifre ve KVKK onayı. |
| **Yasal metin penceresi** | KVKK Aydınlatma Metni ve Kullanım Koşulları kaydırılarak okunur. |
| **Giriş penceresi** (`requireSignIn`) | Misafir kişisel bir işleme dokununca nedenini açıklar. |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. **Kayıt:** Yalnızca Vatandaş hesabı açılır. Kullanıcı belgesi yazılamazsa Authentication hesabı silinir; yarım hesap kalmaz.
2. **Giriş:** Hesap doğrulanır, kullanıcı belgesi, birimler ve yetkiler okunur, rolün ekranı açılır.
3. **Yönlendirme:** Vatandaş → ana sayfa, Birim Yöneticisi, Saha Ekibi, Sistem Yöneticisi ve Gözlemci → kendi paneli.
4. **Oturum:** Uygulama yeniden açılınca giriş istenmez.
5. **Pasif hesap** ve kullanıcı belgesi bulunmayan hesap içeri alınmaz; oturumu kapatılır.
6. **Personel hesabını** yalnızca Sistem Yöneticisi açar ([Kullanıcı Yönetimi](user-management.md)).
7. **Çıkış:** Oturum, canlı izlemeler, fotoğraf ve kişisel veriler bellekten silinir.

## 6. Backend İletişimi

| Sınıf | İşlem | Hizmet |
|---|---|---|
| `AuthService` | `restoreSession`, `signIn`, `register`, `sendPasswordReset`, `changePassword`, `createStaffAccount`, `signOut` | Firebase Authentication |
| `UserRepository` | `fetch`, `createCitizen`, `saveProfile` | `users` |
| `OrganizationRepository` | `fetchDepartments`, `fetchRolePermissions` | `departments`, `roles` |
| `SessionStore` | Giriş akışının tamamını yönetir, oturumdaki kullanıcıyı duyurur | – |

## 7. Kimlik Doğrulama ve Yetki

- Yöntem: Firebase Authentication, e-posta ve şifre. Şifre Firestore'a yazılmaz.
- Kişi kendi `users` belgesini yalnızca `citizen` rolüyle oluşturabilir; rolünü, birimini ve hesap durumunu değiştiremez.
- Yetkiler `roles` koleksiyonundan okunur. Uygulama `AccessControl` ile, sunucu Security Rules ile aynı tabloyu kullanır.

Ayrıntı: [06 – Kimlik ve Yetki](../06-authentication-authorization.md).

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Yanlış e-posta ya da şifre | "E-posta adresi veya şifre hatalı." |
| Kayıtlı e-posta | "Bu e-posta adresiyle kayıtlı bir hesap var. Giriş yapmayı deneyin." |
| Çok deneme | "Çok sayıda deneme yapıldı. Lütfen biraz sonra tekrar deneyin." |
| Bağlantı yok | "İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin." |
| Alan doğrulama | Ad ve soyad birlikte, geçerli e-posta, 05 ile başlayan telefon, en az 8 karakterli, harf ve rakam içeren şifre, zorunlu KVKK onayı |

## 9. Diğer Modüllerle İlişki

- Bütün modüller oturumdaki kullanıcıyı `SessionStore`'dan okur.
- [Profil ve Ayarlar](profile-settings.md) şifre değiştirmeyi ve çıkışı bu modülün servisleriyle yapar.
- [Rol Yönetimi](role-management.md) yetki tablosunu değiştirir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-6.1 | Yanlış şifreyle girilemez ve nedeni yazılır; doğru şifre rolün ekranını açar. | `auth_flow_test.dart` (2)<br>`role_entry_test.dart` (4) |
| AC-6.2 | Kayıt hesap ve kullanıcı belgesi açar; belge yazılamazsa hesap silinir. | `auth_flow_test.dart` (3) |
| AC-6.3 | Kayıt alanları doğrulanır, telefon biçimlenir, KVKK onayı olmadan kayıt tamamlanmaz. | `widget_test.dart` (3) |
| AC-6.4 | Şifre yenileme bağlantısı gönderilir. | `auth_flow_test.dart` (1) |
| AC-6.5 | Önceki oturum açılışta hatırlanır; bağlantı hatası tekrar denenir. | `auth_flow_test.dart` (2)<br>`startup_screen_test.dart` (1) |
| AC-6.6 | Misafir herkese açık bilgileri görür, kişisel işlemde giriş penceresiyle karşılaşır. | `guest_mode_test.dart` (6) |
| AC-6.7 | Pasif hesap giremez; birimler okunamazsa oturum açılmaz. | `organization_test.dart` (1)<br>`role_entry_test.dart` (1) |
| AC-6.8 | Görünürlük ve işlem yetkisi role ve birime göre denetlenir. | `access_control_test.dart` (8) |
| AC-6.9 | Rolden kaldırılan yetki anında uygulanır; Sistem Yöneticisinin yetkileri kilitlidir. | `access_control_test.dart` (2)<br>`organization_test.dart` (2) |
| AC-6.10 | Yetkisi kapatılan vatandaş form açamaz, destek veremez; nedeni açıklanır. | `closed_permissions_test.dart` (6) |
| AC-6.11 | Çıkışta oturum, canlı izlemeler ve kişisel veriler kapanır. | `guest_mode_test.dart` (1)<br>`organization_test.dart` (1)<br>`sign_out_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Ekranlar `FirebaseAuth`'a erişmez; `SessionStore` ve `AuthService` kullanılır.
- Kişisel işlem başlatan her düğme önce `requireSignIn` çağırır; yetki gerekiyorsa `permission` verilir.
- Firebase hata kodları yalnızca `AuthService` içinde Türkçe açıklamaya çevrilir.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-6.1](../prompts/security/06-authentication.md) Kimlik doğrulama servisi | `auth_service.dart` |
| [P-6.2](../prompts/security/06-authentication.md) Kullanıcı deposu | `user_repository.dart` |
| [P-6.3](../prompts/security/06-authorization.md) Yetki tablosu, birimler ve roller | `organization_repository.dart`, `organization_store.dart`, `access_control.dart`, `access_rules.dart` |
| [P-6.4](../prompts/security/06-authentication.md) Oturum | `session_store.dart`, `navigation.dart` |
| [P-6.5](../prompts/security/06-authentication.md) Açılış ekranı | `startup_screen.dart` |
| [P-6.6](../prompts/security/06-authentication.md) Giriş ekranı | `login_screen.dart` |
| [P-6.7](../prompts/security/06-authentication.md) Vatandaş kaydı | `citizen_registration_screen.dart`, `legal_text_sheet.dart`, `turkish_phone_formatter.dart` |
| [P-6.8](../prompts/security/06-authorization.md) Giriş ve yetki kapısı | `auth_gate.dart` |
