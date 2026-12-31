# Talep Yönetimi

| | |
|---|---|
| **Gereksinimler** | FR-4.1 – FR-4.5, BR-3, BR-4 |
| **Roller** | Birim Yöneticisi, Sistem Yöneticisi; Gözlemci (salt okunur) |
| **Promptlar** | [11 – Talep Yönetimi](../prompts/modules/11-ticket-management.md) |

## 1. Amaç ve Kapsam

Vatandaş bildirimini belediyenin iş akışına alır: birim yöneticisi ekip atar, biten işi onaylar ya da düzeltme notuyla geri gönderir. Her adım geçmişe yazılır.

Kapsam dışı: Personelin talep açması, öncelik ve süre hedefi, talebin silinmesi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `OperationTicket`, `OperationStatus` | Personelin gördüğü talep ve altı durumu | P-3.2 |
| `OperationActivity`, `TicketActivity` | İşlem geçmişi | P-3.2 |
| `ReportTransition` | Durum geçişi, işlem kaydı ve vatandaş bildirimi | P-3.2 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `reports` | Durum, sorumlu birim ve çözüm notu |
| `ticket_activities` | Her adımın kaydı; değiştirilemez ve silinemez |
| `notifications` | Vatandaşa giden bildirim |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Birim Yöneticisi ana sayfası** | Bekleyen iş sayısı, birim durumu, son beş işlem |
| **Talepler** | Arama ve durum, birim, kategori süzgeci |
| **Talep Detayı** | Bilgiler, fotoğraf ve konum, ekip ve süreç; yetkiye göre işlem düğmeleri |
| **Hesabım** | Kişinin bilgileri ve roldeki yetkileri |

## 5. Kullanıcı İşlemleri ve İş Kuralları

| İşlem | Önceki durum | Yeni durum | Yetki |
|---|---|---|---|
| Ekibe ata | Atama Bekliyor (ya da birim değişikliği) | Ekibe Atandı | `assignTickets` |
| Görevi başlat | Ekibe Atandı | İşlemde | `workOnTasks` |
| Onaya gönder | İşlemde | Onay Bekliyor | `workOnTasks` |
| Onayla | Onay Bekliyor | Tamamlandı | `reviewTickets` |
| Geri gönder | Onay Bekliyor | Ekibe Atandı | `reviewTickets` |

1. Adım atlanamaz; durum bu sırada değiştiyse işlem yapılmaz ve güncel durum gösterilir.
2. Atamada kategorinin bağlı olduğu birim önerilir. Bütün talepleri görebilen her birime, diğerleri yalnızca kendi birimine atar.
3. Geri göndermede düzeltme notu zorunludur.
4. Onaylanınca ekibin notu ve fotoğrafı vatandaşa açılır.
5. Durum değişikliği, işlem kaydı ve vatandaş bildirimi tek işlemde yazılır (BR-4).

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `OperationsStore` | `connect`, `assign`, `start`, `submitForApproval`, `approve`, `returnForWork`, `ticketsFor`, `recentActivities` |
| `ReportRepository` | `watchAll`, `watchDepartment`, `watchActivities`, `apply` |

Bütün talepleri görebilen rol `watchAll`, diğer personel `watchDepartment` sorgusunu dinler; yetkisiz veri telefona hiç inmez.

## 7. Kimlik Doğrulama ve Yetki

- İşlem için hem yetki hem de talebi görme hakkı gerekir (`canActOnTicket`).
- Security Rules aynı tabloyu `roles` koleksiyonundan okur; önceki durumu, izin verilen alanları ve işlem kaydını denetler.
- Gözlemci aynı ayrıntı ekranını işlem düğmesi olmadan açar.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Durum değişmiş | "Talebin durumu değişti; güncel durumu kontrol edin." |
| Yetki yok | "Bu işlem için yetkiniz yok." |
| Aynı birime atama | "Talep zaten {birim} biriminde." |
| Düzeltme notu boş | "Düzeltme notu girin." |
| Vatandaş iptal etmiş | "Talep bulunamadı." ve açıklama |

## 9. Diğer Modüllerle İlişki

- Talepler [Arıza Bildirimi](infrastructure-report.md) modülünden gelir, [Saha Görevleri](field-tasks.md) ile yürütülür.
- [Bildirimler](notification.md) vatandaşa haber verir; [İzleme ve Raporlar](reporting.md) dağılımları gösterir.
- Birimler ve yetkiler [Kullanıcı](user-management.md) ve [Rol Yönetimi](role-management.md) modüllerindedir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-11.1 | Talep alındı → atandı → işlemde → onay → tamamlandı sırasıyla ilerler; adım atlanamaz. | `operations_store_test.dart` (7) |
| AC-11.2 | Son işlemler listesinde her talep bir kez, son işlemiyle yer alır. | `operations_activity_test.dart` (4) |
| AC-11.3 | Liste birime, duruma, kategoriye ve aramaya göre süzülür. | `ticket_records_test.dart` (7) |
| AC-11.4 | Yönetici yalnızca kendi biriminin taleplerini görür, atar ve onaylar. | `unit_manager_panel_test.dart` (8) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Durum yalnızca `OperationsStore` üzerinden değişir; ekran depoyu doğrudan çağırmaz.
- Her geçiş `ReportTransition` ile tanımlanır: beklenen önceki durum, işlem kaydı ve vatandaş bildirimi birlikte taşınır.
- Dört personel paneli de `StaffShell` iskeletini kullanır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-11.1](../prompts/modules/11-ticket-management.md) Ortak talep havuzu | `operations_store.dart` |
| [P-11.2](../prompts/modules/11-ticket-management.md) Personel iskeleti ve talep bileşenleri | `staff_shell.dart`, `operation_widgets.dart` |
| [P-11.3](../prompts/modules/11-ticket-management.md) Birim Yöneticisi paneli ve talep listesi | `unit_manager_panel.dart`, `manager_records_page.dart` |
| [P-11.4](../prompts/modules/11-ticket-management.md) Talep ayrıntısı | `manager_ticket_detail.dart` |
