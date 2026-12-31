# Rol ve Yetki Yönetimi

| | |
|---|---|
| **Gereksinimler** | FR-10.3 |
| **Roller** | Sistem Yöneticisi |
| **Promptlar** | [06 – Yetkilendirme](../prompts/security/06-authorization.md), [18 – Kullanıcı, Rol ve Birim Yönetimi](../prompts/modules/18-user-role-management.md) |

## 1. Amaç ve Kapsam

Her rolün hangi işlemleri yapabileceğini tek ekrandan belirler. Yetki, rol adına göre değil işlem bazında verilir.

Kapsam dışı: Yeni rol oluşturma, kişiye özel yetki, süreli yetki.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `Permission` | 13 yetki; adı ve grubu (Talepler, Vatandaş işlemleri, Raporlama, Yönetim) | P-3.1 |
| `UserRole` | Beş rol | P-3.1 |

## 3. Firestore Koleksiyonları

`roles` – belge kimliği rolün adı, `permissions` açık yetkilerin listesidir. Belge yoksa varsayılan yetkiler geçerlidir.

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Roller ve Yetkiler** | Her rolün kullanıcı ve yetki sayısı |
| **Rolün yetkileri** | Gruplara ayrılmış anahtarlar; değişiklik hemen kaydedilir |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Varsayılan yetkiler [06 – Yetki Matrisi](../06-authentication-authorization.md#4-yetki-matrisi) tablosundadır.
2. Sistem Yöneticisinin yetkileri kilitlidir; yönetim erişimi kaybedilemez.
3. Kapatılan yetki sunucuda hemen, kişinin ekranında sonraki girişte geçerli olur.
4. `createRequests` ya da `supportReports` kapalıysa vatandaşa form açılmaz, işlemin kapalı olduğu yazılır.
5. `viewStatistics` kapalıysa Raporlar sekmesi ve özet sayılar çıkmaz.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `OrganizationStore` | `setPermission`: tabloyu günceller ve `roles` belgesine yazar; yazılamazsa değişikliği geri alır |
| `OrganizationRepository` | `fetchRolePermissions`, `saveRolePermissions` |
| `AccessControl` | Bellekteki rol–yetki tablosu; `can(role, permission)` |

## 7. Kimlik Doğrulama ve Yetki

- Ekran `manageRoles` yetkisi ister.
- Security Rules `roles` belgesini yalnızca aktif Sistem Yöneticisine yazdırır; `systemAdmin` belgesi ve tanınmayan yetki adı reddedilir.
- Talep, bildirim ve cenaze kuralları `can(...)` işleviyle aynı belgeyi okur.

## 8. Hata Yönetimi ve Doğrulama

- Yetki yazılamazsa anahtar eski yerine döner ve neden yazılır.
- Tanınmayan yetki adı okunurken yok sayılır.
- Yetki tablosu okunamazsa oturum açılmaz; eski ya da eksik yetkiyle işlem yapılmaz.

## 9. Diğer Modüllerle İlişki

Bütün modüller yetki denetimini `AccessControl` ile yapar. Rolün kişiye verilmesi [Kullanıcı Yönetimi](user-management.md) modülündedir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-6.8 | Görünürlük ve işlem yetkisi role ve birime göre denetlenir. | `access_control_test.dart` (8) |
| AC-6.9 | Rolden kaldırılan yetki anında uygulanır; Sistem Yöneticisinin yetkileri kilitlidir. | `access_control_test.dart` (2)<br>`organization_test.dart` (2) |
| AC-6.10 | Yetkisi kapatılan vatandaş form açamaz, destek veremez; nedeni açıklanır. | `closed_permissions_test.dart` (6) |
| AC-18.4 | Rol yetkileri kaydedilir; Sistem Yöneticisinin yetkileri kilitlidir. | `admin_panel_test.dart` (1)<br>`organization_test.dart` (2) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Ekranda `user.can(Permission.x)` kullanılır; rol karşılaştırmasıyla yetki verilmez.
- Yeni yetki eklenince `Permission`, varsayılan tablo, Security Rules ve 06 numaralı belge birlikte güncellenir.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-6.3](../prompts/security/06-authorization.md) Yetki tablosu, birimler ve roller | `organization_repository.dart`, `organization_store.dart`, `access_control.dart`, `access_rules.dart` |
| [P-6.8](../prompts/security/06-authorization.md) Giriş ve yetki kapısı | `auth_gate.dart` |
| [P-18.3](../prompts/modules/18-user-role-management.md) Roller ve yetkiler | `role_management_screen.dart` |
