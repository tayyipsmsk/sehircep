# İzleme ve Raporlar

| | |
|---|---|
| **Gereksinimler** | FR-10.5 |
| **Roller** | Gözlemci |
| **Promptlar** | [19 – İzleme ve Raporlar](../prompts/modules/19-reporting.md) |

## 1. Amaç ve Kapsam

Gözlemcinin bütün birimlerdeki talepleri ve dağılımlarını, hiçbir kaydı değiştirmeden izlemesini sağlar.

Kapsam dışı: PDF ya da Excel çıktısı, tarih aralığı seçimi, cenaze kayıtlarının raporlanması.

## 2. Veri Modelleri

| Model | İçerik | Prompt |
|---|---|---|
| `OperationTicket`, `OperationStatus` | Sayılan talepler | P-3.2 |
| `OperationActivity` | Son işlemler | P-3.2 |

Rapor için ayrı kayıt tutulmaz; dağılımlar canlı talep listesinden hesaplanır.

## 3. Firestore Koleksiyonları

| Koleksiyon | Kullanım |
|---|---|
| `reports` | Bütün talepler, canlı |
| `ticket_activities` | Son işlemler |
| `departments` | Birim adları |

## 4. Ekranlar

| Ekran | Davranış |
|---|---|
| **Ana sayfa** | Toplam, açık ve tamamlanan talep; açık talep aşamaları; son işlemler |
| **Raporlar** | Süreç durumu, birimlere göre açık talepler, kategorilere göre talepler |
| **Talepler** | Bütün birimler, arama ve süzgeç |
| **Talep Detayı** | İşlem düğmesi olmadan |

## 5. Kullanıcı İşlemleri ve İş Kuralları

1. Rapordaki her satır, o satırın süzülmüş talep listesini açar.
2. İptal edilen bildirimler sayılmaz.
3. Birim dağılımı yalnızca açık talepleri sayar, çoktan aza sıralanır.
4. `viewStatistics` kapatılırsa Raporlar sekmesi ve özet sayılar çıkmaz.

## 6. Backend İletişimi

`OperationsStore.connect`, `viewAllTickets` yetkisiyle `ReportRepository.watchAll` ve `watchActivities` akışlarını dinler. Bu modül Firestore'a yazmaz.

## 7. Kimlik Doğrulama ve Yetki

- Gözlemcinin yetkileri `viewAllTickets` ve `viewStatistics`'tir.
- Yazma isteği uygulama atlanarak gönderilse de Security Rules reddeder.

## 8. Hata Yönetimi ve Doğrulama

- Veri okunamazsa üstte neden ve "Tekrar dene" görünür.
- Talep yokken grafik yerine "Henüz talep bulunmuyor." yazar; sıfıra bölme yapılmaz.

## 9. Diğer Modüllerle İlişki

Liste ve ayrıntı ekranlarını [Talep Yönetimi](ticket-management.md) ile paylaşır. Yetkiler [Rol Yönetimi](role-management.md) modülünden gelir.

## 10. Test Senaryoları

| Kriter | Doğrulanan davranış | Test |
|---|---|---|
| AC-19.1 | Panel belediye genelini özetler ve diğer rollerin işlemleriyle anında güncellenir. | `observer_panel_test.dart` (5) |
| AC-19.2 | Raporlar süreç, birim ve kategori dağılımını doğru sayar. | `observer_panel_test.dart` (3) |
| AC-19.3 | Gözlemci hiçbir kaydı değiştiremez. | `access_control_test.dart` (1)<br>`observer_panel_test.dart` (2) |
| AC-19.4 | İstatistik yetkisi kapalıysa raporlar ve özet sayılar çıkmaz. | `observer_panel_test.dart` (2) |

Parantez içindeki sayı, dosyada o kriteri doğrulayan test sayısıdır. Dosyalar `test/` klasöründedir.

## 11. Kodlama Kuralları

- Durum adı ve rengi `operation_widgets.dart` dosyasından alınır; raporda yeniden tanımlanmaz.
- Çubuklar ek grafik paketi olmadan, Flutter bileşenleriyle çizilir.

Modülü üreten promptlar ve dosyalar:

| Prompt | Dosyalar |
|---|---|
| [P-19.1](../prompts/modules/19-reporting.md) Gözlemci paneli | `observer_panel.dart` |
| [P-19.2](../prompts/modules/19-reporting.md) Raporlar | `observer_reports_view.dart` |
