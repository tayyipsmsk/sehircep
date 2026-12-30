# 06 – Kimlik Doğrulama ve Yetkilendirme

## 1. Yaklaşım

Yetki iki yerde denetlenir:

1. **Uygulamada:** Menü, ekran ve düğmeler kullanıcının yetkisine göre açılır.
2. **Sunucuda:** Firestore Security Rules her okuma ve yazmayı yeniden denetler. Uygulama atlanarak yapılan istek de reddedilir.

Kuralı yazılmamış her koleksiyon kapalıdır.

## 2. Kimlik Doğrulama

Firebase Authentication, e-posta ve şifre yöntemiyle kullanılır. Şifreler uygulamada ya da Firestore'da tutulmaz.

| İşlem | Akış |
|---|---|
| **Kayıt** | Hesap açılır, `users` belgesi Vatandaş rolüyle yazılır. Belge yazılamazsa hesap geri silinir. |
| **Giriş** | Hesap doğrulanır; kullanıcı belgesi, birimler ve yetkiler okunur; rolün ekranı açılır. |
| **Oturum** | Firebase oturumu telefonda saklar; uygulama açılınca geri yüklenir. |
| **Şifre sıfırlama** | E-postaya bağlantı gönderilir. |
| **Şifre değiştirme** | Mevcut şifre doğrulandıktan sonra yapılır. |
| **Personel hesabı** | Sistem Yöneticisi oluşturur; kişi şifresini e-postasındaki bağlantıyla belirler. |
| **Çıkış** | Oturum, canlı sorgular ve bellekteki kişisel veriler kapatılır. |

```mermaid
flowchart LR
  A["E-posta ve şifre"] --> B{"Firebase<br>doğruladı mı?"}
  B -->|Hayır| X["Hata mesajı"]
  B -->|Evet| C["users belgesi okunur"]
  C --> D{"Belge var ve<br>hesap aktif mi?"}
  D -->|Hayır| Y["Oturum kapatılır,<br>neden açıklanır"]
  D -->|Evet| E["Birimler ve rol yetkileri okunur"]
  E --> F["Role özel ekran"]
```

## 3. Roller

| Rol | Kimlik | Birim | Hesabı açan |
|---|---|---|---|
| Vatandaş | `citizen` | Yok | Kendisi |
| Birim Yöneticisi | `unitManager` | Zorunlu | Sistem Yöneticisi |
| Saha Ekibi | `fieldTeam` | Zorunlu | Sistem Yöneticisi |
| Sistem Yöneticisi | `systemAdmin` | Yok | Sistem Yöneticisi |
| Gözlemci | `observer` | Yok | Sistem Yöneticisi |

**Misafir** oturum açmamış kullanıcıdır. Harita, ulaşım, eczaneler, şehir bilgileri, Cenaze Duyuruları ve mezar yeri aramasını kullanır. Arıza bildirme, destekleme, vefat bildirme, ulaşım kartı, bildirimler ve profil giriş ister.

## 4. Yetki Matrisi

Varsayılan yetkiler:

| Yetki | Vatandaş | Birim Yön. | Saha Ekibi | Sistem Yön. | Gözlemci |
|---|:---:|:---:|:---:|:---:|:---:|
| `createRequests` – Arıza ve vefat bildirimi yapma | ✓ | | | | |
| `supportReports` – Bildirimi destekleme | ✓ | | | | |
| `viewDepartmentTickets` – Biriminin taleplerini görme | | ✓ | | | |
| `viewTeamTasks` – Ekibinin görevlerini görme | | | ✓ | | |
| `viewAllTickets` – Tüm talepleri görme | | | | ✓ | ✓ |
| `assignTickets` – Talebi ekibe atama | | ✓ | | ✓ | |
| `reviewTickets` – Onaylama ve geri gönderme | | ✓ | | ✓ | |
| `workOnTasks` – Görevi başlatma ve onaya gönderme | | | ✓ | | |
| `viewStatistics` – Özet ve istatistikler | | ✓ | | ✓ | ✓ |
| `manageUsers` – Kullanıcı yönetimi | | | | ✓ | |
| `manageRoles` – Rol ve yetki yönetimi | | | | ✓ | |
| `manageDepartments` – Birim yönetimi | | | | ✓ | |
| `manageNotices` – Cenaze duyurularını kaldırma | | | | ✓ | |

- Tablo `roles` koleksiyonunda durur. Sistem Yöneticisi **Roller ve Yetkiler** ekranından değiştirir; güvenlik kuralları talep işlemlerinde aynı tabloyu okur.
- `viewStatistics` kapalıysa Gözlemcide Raporlar sekmesi ve özet sayılar, Birim Yöneticisinde birim durumu sayıları gösterilmez.
- `createRequests` ya da `supportReports` kapalıysa Vatandaş ilgili düğmeye dokununca form açılmaz; işlemin kapalı olduğu yazılır.
- Yetki değişikliği kişiye uygulamayı yeniden açınca yansır; güvenlik kuralları ise hemen uygular.
- Sistem Yöneticisi rolünün yetkileri kilitlidir.
- Yönetim işlemleri sunucuda yalnızca aktif Sistem Yöneticisine açıktır.
- Bir talepte işlem yapmak için hem yetki hem de o talebi görme hakkı gerekir. Bir birimin yöneticisi başka birimin talebinde işlem yapamaz.

## 5. Koleksiyon Erişimi

| Koleksiyon | Okuma | Oluşturma | Güncelleme | Silme |
|---|---|---|---|---|
| `users` | Kendisi, Sistem Yön. | Kendisi (yalnızca Vatandaş), Sistem Yön. | Kendisi (sınırlı alan), Sistem Yön. | – |
| `profile_photos` | Sahibi | Sahibi | Sahibi | Sahibi |
| `departments` | Oturum açanlar | Sistem Yön. | – | Sistem Yön. |
| `roles` | Oturum açanlar | Sistem Yön. | Sistem Yön. | – |
| `report_categories` | Oturum açanlar | – | – | – |
| `reports` | Herkes | `createRequests` | Adıma göre yetki; bildiren (yalnızca iptal) | – |
| `report_photos` | Herkes (tek tek) | Bildiren, görevli ekip | Görevli ekip (çalışma fotoğrafı) | – |
| `report_supports` | Sahibi | `supportReports` | – | Sahibi |
| `ticket_activities` | Talebi gören personel | İşlemi yapan | – | – |
| `notifications` | Alıcısı | İşlemi yapan personel | Alıcısı (yalnızca okundu) | – |
| `death_notices` | Herkes | `createRequests` | Bildiren | Bildiren, Sistem Yön. |
| `graves` | Herkes (en çok 50 kayıt) | Duyuruyu bildiren | Duyuruyu bildiren | Duyuruyla birlikte |
| `transit_cards` | Sahibi | Sahibi | Sahibi | – |
| `card_transactions` | Sahibi | Sahibi (yalnızca yükleme) | – | – |
| `cemeteries`, `transit_stops`, `transit_lines`, `news`, `city_stories`, `pharmacies`, `duty_pharmacies`, `city_places`, `help_articles` | Herkes | – | – | – |

## 6. Kuralların Denetlediği Başlıca Durumlar

| Denetim | Örnek |
|---|---|
| **Rol yükseltme** | Kullanıcı kendi rolünü, birimini ya da hesap durumunu değiştiremez |
| **Pasif hesap** | Yetki isteyen işlemlerin hiçbiri yapılamaz |
| **Durum sırası** | Talep yalnızca izin verilen adıma geçer; "Atama Bekliyor"dan "Tamamlandı"ya atlanamaz |
| **İptal** | Bildirimi yalnızca sahibi, ekip atanmadan önce iptal eder; iptal edilen bildirim yeniden açılamaz |
| **İz bırakma** | Geçmiş kaydı yazılmadan talebin durumu değişmez |
| **Alan listesi** | Belgeye tanımlı olmayan alan eklenemez; herkese açık kayıtlara ad ya da telefon yazılamaz |
| **Sayaç ve bakiye** | Destek sayısı ve kart bakiyesi karşılığı olan kayıt olmadan değişmez |
| **Boyut ve tür** | Fotoğraf JPEG olmalı, sınırı aşmamalıdır |
| **Zaman** | Tarihler sunucu saatiyle aynı olmalıdır |

Talep durumunu değiştiren kuraldan bir bölüm:

```js
function validApproval() {
  return moves(['awaitingApproval'], 'completed', ['completedAt', 'resolutionNote'])
    && can('reviewTickets')
    && request.resource.data.completedAt == request.time
    && validText(request.resource.data.resolutionNote, 0, 1000)
    && logged('approved');
}
```

## 7. Kişisel Verilerin Korunması

- Herkese açık bildirim ve duyurularda bildirenin adı ve telefonu bulunmaz.
- Personelin çalışma ve düzeltme notlarının geçmişini yalnızca talebi gören personel okur. Onaylanan işin çözüm notu vatandaşa gösterilir.
- Profil fotoğrafını yalnızca sahibi görür.
- Hava durumu için kullanıcının konumu değil, şehir merkezi gönderilir.

## 8. Testler

`tool/firebase/firestore_rules.test.mjs` içindeki 76 test, izin verilen ve reddedilmesi gereken erişimleri yerel Firestore öykünücüsünde dener. Uygulama tarafındaki yetkiler `test/access_control_test.dart`, giriş ve kayıt akışı `test/auth_flow_test.dart` ile sınanır.
