# Bildirimler

| | |
|---|---|
| **Gereksinimler** | FR-9.1, FR-9.2 |
| **Roller** | Vatandaş |
| **Promptlar** | [13 – Bildirimler](../prompts/modules/13-notifications.md) |

## 1. Amaç ve Kapsam

Vatandaşa talebinin ilerlediğini uygulama içinde haber verir ve ilgili kaydı tek dokunuşla açar.

Kapsam dışı: Uygulama kapalıyken gelen anlık bildirim, SMS ve e-posta bildirimi.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `AppNotification` | Başlık, metin, tür, zaman, okundu bilgisi, ilgili bildirim | P-3.2 |
| `NotificationKind` | Talep durumu, Saha ekibi, Duyuru | P-3.2 |
| `NotificationTopic` | Kişinin açıp kapattığı konular | P-3.1 |

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `notifications` | Belge kimliği, bildirimi doğuran işlem kaydının kimliğidir; aynı işlem iki bildirim üretemez |
| `users.notificationPrefs` | Bildirim tercihleri |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Bildirimler** | Bugün, Dün ve önceki günler olarak gruplanır; "Tümünü okundu say" |
| **Ana sayfa zili** | Okunmamış sayısını gösterir |

## 5. Kullanıcı İşlemleri ve İş Kuralları

| Personelin işlemi | Vatandaşa giden bildirim |
|---|---|
| Ekip atandı | Saha ekibi atandı |
| Çalışma başladı | Çalışma başladı |
| Çalışma onaylandı | Bildiriminiz çözüldü |

1. Onaya gönderme ve geri gönderme belediyenin iç işidir; vatandaşa bildirilmez.
2. Bildirime dokununca okundu sayılır ve kaydın ayrıntısı açılır.
3. Kapatılan konunun bildirimi listede ve sayıda yer almaz.

## 6. Backend İletişimi

| Sınıf | İşlem |
|---|---|
| `NotificationRepository` | `watch` (canlı), `markRead` (toplu yazma) |
| `CitizenFeedStore` | `notifications`, `unreadCount`, `markRead` |
| `ReportRepository.apply` | Bildirimi durum değişikliğiyle aynı işlemde yazar |

## 7. Kimlik Doğrulama ve Yetki

- Bildirimi yalnızca alıcısı okur ve yalnızca "okundu" yapabilir.
- Oluşturma, aynı işlemde durum değiştiren personele açıktır; alıcı bildirimin sahibi olmak zorundadır.

## 8. Hata Yönetimi ve Doğrulama

- Liste okunamazsa neden ve "Tekrar dene" görünür.
- Okundu bilgisi yazılamazsa kullanıcı engellenmez; bildirim okunmamış kalır.
- İlgili kaydın kimliği yoksa İşlemlerim açılır.

## 9. Diğer Modüllerle İlişki

Bildirimleri [Talep Yönetimi](ticket-management.md) ve [Saha Görevleri](field-tasks.md) işlemleri doğurur. Tercihler [Profil ve Ayarlar](profile-settings.md) ekranındadır.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-13.1 | Bildirimler gün gruplarıyla ve türleriyle listelenir. | `home_and_notifications_test.dart` (1) |
| AC-13.2 | Talep bildirimi okundu sayılır ve kaydı açar. | `home_and_notifications_test.dart` (1) |
| AC-13.3 | Okunmamış sayısı ana sayfadaki zilde görünür. | `home_and_notifications_test.dart` (1) |
| AC-13.4 | Profilde kapatılan konunun bildirimi gösterilmez. | `home_and_notifications_test.dart` (1) |
| AC-13.5 | Bildirim yoksa boş durum görünür. | `home_and_notifications_test.dart` (1) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Bildirim metni yalnızca `OperationsStore` içinde hazırlanır.
- Göreli zaman ve gün grubu `core/date_texts.dart` işlevleridir.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-13.1](../prompts/modules/13-notifications.md) Bildirim deposu | `notification_repository.dart` |
| [P-13.2](../prompts/modules/13-notifications.md) Okunmamış sayısı ve tercihler | `citizen_feed_store.dart` |
| [P-13.3](../prompts/modules/13-notifications.md) Bildirimler ekranı | `notifications_screen.dart` |
