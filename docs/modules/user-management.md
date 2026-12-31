# Kullanıcı ve Birim Yönetimi

| | |
|---|---|
| **Gereksinimler** | FR-10.1, FR-10.2, FR-10.4, BR-10, BR-11 |
| **Roller** | Sistem Yöneticisi |
| **Promptlar** | [18 – Kullanıcı, Rol ve Birim Yönetimi](../prompts/modules/18-user-role-management.md) |

## 1. Amaç ve Kapsam

Sistem Yöneticisinin personel hesabı açmasını, kullanıcıların rolünü, birimini ve hesap durumunu düzenlemesini, belediye birimlerini eklemesini ve silmesini sağlar.

Sistem Yöneticisi kişileri ve iş akışını yönetir; şehir içeriğini uygulamadan değiştirmez.

Kapsam dışı: Kullanıcı hesabını silme (pasif yapılır), toplu kullanıcı yükleme, birim adını değiştirme.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `AppUser` | Ad, e-posta, rol, birim, etkinlik durumu | P-3.1 |
| `Department` | Birim kimliği, adı, sırası | P-3.1 |
| `UserRole` | Birim gerektiren roller: Birim Yöneticisi ve Saha Ekibi | P-3.1 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `users` | Hesap oluşturma ve düzenleme |
| `departments` | Birim ekleme ve silme |
| `reports`, `report_categories` | Birim silinmeden önce bağlı kayıt denetimi |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Yönetim** | Yetkisi olan bölümler: Kullanıcılar, Roller ve Yetkiler, Birimler ve Ekipler, Cenaze Duyuruları |
| **Kullanıcılar** | Arama ve sayılı rol süzgeci; pasif hesaplar etiketli |
| **Yeni Kullanıcı / Kullanıcıyı Düzenle** | Kişi bilgileri, rol ve birim, hesap durumu |
| **Birimler ve Ekipler** | Yönetici, personel ve açık talep sayıları; ekleme ve silme |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Yeni hesapta yönetici şifre belirlemez; kişi e-postasına gelen bağlantıyla kendi belirler.
2. Hesap açılırken yöneticinin oturumu kapanmaz.
3. Birim Yöneticisi ve Saha Ekibi için birim zorunlu, diğer rollerde boştur.
4. Sistemde en az bir aktif Sistem Yöneticisi bulunur; kimse kendi rolünü ve hesap durumunu değiştiremez (BR-11).
5. Bağlı kullanıcısı, talebi ya da kategorisi olan birim silinemez (BR-10).

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `OrganizationStore` | `loadUsers`, `addUser`, `updateUser`, `addDepartment`, `removeDepartment` |
| `OrganizationRepository` | `fetchUsers`, `createUser`, `updateUser`, `addDepartment`, `removeDepartment` |
| `AuthService` | `createStaffAccount`, `sendPasswordReset` |

Personel hesabı ikinci bir Firebase bağlantısıyla açılır. Kullanıcı belgesi yazılamazsa açılan hesap silinir.

## 7. Kimlik Doğrulama ve Yetki

- Bölümler `manageUsers` ve `manageDepartments` yetkisiyle açılır.
- Security Rules bu yazmaları yalnızca aktif Sistem Yöneticisinden kabul eder; e-posta ve oluşturma tarihi değiştirilemez.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Ad boş | "Ad soyad girin." |
| E-posta hatalı | "Geçerli bir e-posta adresi girin." |
| Birim seçilmedi | "Birim seçin." |
| Birim adı boş | "Birim adı girin." |
| Birime bağlı kullanıcı var | "Bu birime bağlı kullanıcılar var; önce onları başka birime taşıyın." |
| Birime ait talep var | "Bu birime ait talepler var; birim silinemez." |
| Kendi rolü | Alanlar kilitli, neden yazılır |
| Kaydedilemedi | Liste değişmez, neden yazılır |

## 9. Diğer Modüllerle İlişki

- Birimler [Talep Yönetimi](ticket-management.md) atamalarında ve kategori eşlemesinde kullanılır.
- Yetkiler [Rol Yönetimi](role-management.md) modülündedir.
- Duyuru kaldırma ekranı [Cenaze Hizmetleri](funeral-services.md) modülünden gelir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-18.1 | Panel belediye genelini özetler; bütün birimlerin talepleri görülür ve açılır. | `admin_panel_test.dart` (6) |
| AC-18.2 | Personel hesabı uygulamadan açılır, düzenlenir, pasif yapılır; pasif hesap giriş yapamaz. | `access_control_test.dart` (2)<br>`admin_panel_test.dart` (3)<br>`organization_test.dart` (6) |
| AC-18.3 | Yönetici kendi rolünü ve hesap durumunu değiştiremez. | `access_control_test.dart` (1)<br>`admin_panel_test.dart` (1) |
| AC-18.5 | Birim eklenir; bağlı kaydı olmayan birim silinir. | `access_control_test.dart` (1)<br>`admin_panel_test.dart` (1)<br>`organization_test.dart` (2) |
| AC-18.6 | Yanlış cenaze duyurusunu yalnızca Sistem Yöneticisi, mezar kaydıyla birlikte kaldırır. | `admin_panel_test.dart` (2) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Ekranlar kullanıcı ve birim listesini `OrganizationStore`'dan okur; değişiklik önce sunucuya yazılır.
- Birim kimliği adından `departmentSlug` ile üretilir.
- Yönetim ekranları `admin_widgets.dart` bileşenlerini kullanır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-18.1](../prompts/modules/18-user-role-management.md) Yönetici paneli ve ortak bileşenler | `admin_panel.dart`, `admin_widgets.dart` |
| [P-18.2](../prompts/modules/18-user-role-management.md) Yönetim sekmesi ve kullanıcılar | `admin_management_view.dart`, `user_management_screen.dart` |
| [P-18.4](../prompts/modules/18-user-role-management.md) Birimler ve ekipler | `department_management_screen.dart` |
