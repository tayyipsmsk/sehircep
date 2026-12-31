# Saha Görevleri

| | |
|---|---|
| **Gereksinimler** | FR-5.1 – FR-5.4 |
| **Roller** | Saha Ekibi |
| **Promptlar** | [12 – Saha Görevleri](../prompts/modules/12-field-tasks.md) |

## 1. Amaç ve Kapsam

Saha ekibinin yalnızca kendi görevlerini görmesini, işe başlamasını ve biten işi not ve fotoğrafla yönetici onayına göndermesini sağlar.

Kapsam dışı: Ekip içinde kişiye görev bölme, canlı ekip konumu, malzeme takibi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `OperationTicket` | Görev olarak gösterilen talep | P-3.2 |
| `OperationStatus` | Görevin süreçteki yeri | P-3.2 |
| `FieldTaskGroup` | Aktif, Onayda, Tamamlanan | P-12.2 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `reports` | Ekibin birimine atanan kayıtlar |
| `ticket_activities` | Başlatma ve onaya gönderme kaydı, çalışma notu |
| `report_photos` | Çalışma sonrası fotoğraf (`{reportId}_after`) |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Ana sayfa** | Sıradaki ya da süren görev, görev sayıları, son işlemler |
| **Görevlerim** | Arama ve üç grup |
| **Görev Detayı** | Bilgiler, harita ve yol tarifi, süreç, başlatma ya da onaya gönderme |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Ekip yalnızca kendi birimine atanmış görevleri görür.
2. **Görevi Başlat** görevi "İşlemde" yapar.
3. **Yönetici Onayına Gönder** için çalışma notu zorunlu, fotoğraf isteğe bağlıdır.
4. Geri gönderilen görev Aktif grubuna döner; yöneticinin düzeltme notu üstte görünür.
5. Ana sayfada önce süren görev, yoksa en eski atanmış görev öne çıkar.

## 6. Backend İletişimi

`OperationsStore.start` ve `OperationsStore.submitForApproval`, `ReportRepository.apply` ile yazar. Fotoğraf, durum değişikliği ve işlem kaydı aynı işlemdedir.

## 7. Kimlik Doğrulama ve Yetki

- Görmek için `viewTeamTasks`, işlem için `workOnTasks` yetkisi ve görevin kendi ekibinde olması gerekir.
- Security Rules çalışma fotoğrafını yalnızca görev onaya gönderilirken kabul eder.

## 8. Hata Yönetimi ve Doğrulama

| Durum | Davranış |
|---|---|
| Not boş | "Lütfen yapılan iş için kısa bir not ekleyin." |
| Görev başka ekibe aktarılmış | "Görev bulunamadı." ve açıklama |
| Yetki kapatılmış | "Bu rolün görev üzerinde işlem yetkisi yok." |
| Gönderilemedi | Neden yazılır; not ve fotoğraf ekranda kalır |

## 9. Diğer Modüllerle İlişki

Görevler [Talep Yönetimi](ticket-management.md) modülündeki atamayla gelir. Onaylanan çalışmanın notu ve fotoğrafı [Harita ve Takip](map-and-tracking.md) modülünde vatandaşa görünür.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-12.1 | Ekip yalnızca kendi görevlerini görür; başlatır, notla onaya gönderir, düzeltme notunu görür. | `field_team_panel_test.dart` (10) |
| AC-12.2 | Not yazılmadan onaya gönderilemez; fotoğraf isteğe bağlıdır. | `field_team_panel_test.dart` (2) |
| AC-12.3 | Onaya gönderilen görevin notu ve fotoğrafı, yönetici onaylayınca vatandaşa görünür. | `operations_store_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Görev listesi `fieldTasksFor(user)` işlevinden alınır; ekranda ayrıca süzülmez.
- Talep başlığı, fotoğraf, süreç ve düğmeler `operation_widgets.dart` bileşenleridir.
- Fotoğraf ekleme `pickPhotoWithSheet` ile yapılır.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-12.1](../prompts/modules/12-field-tasks.md) Saha paneli | `field_team_panel.dart` |
| [P-12.2](../prompts/modules/12-field-tasks.md) Görev listesi | `field_task_list.dart` |
| [P-12.3](../prompts/modules/12-field-tasks.md) Görev ayrıntısı | `field_task_detail.dart` |
