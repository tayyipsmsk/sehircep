# 13 – Bildirimler

**Amaç:** Vatandaşa talebinin ilerlediğini uygulama içinde haber vermek ve ilgili kaydı tek dokunuşla açmak.

**Bağlam:** P-3.2 AppNotification ve ReportTransition, P-4.4 kuralları, P-10.1 CitizenFeedStore. Gereksinimler: FR-9.1, FR-9.2.

## Promptlar

### P-13.1 – Bildirim deposu

```text
// lib/repositories/notification_repository.dart
// `notifications` koleksiyonu: talebin durumu değiştikçe sahibine yazılan bildirimler. Yeni bildirimi, işlemi
// yapan personelin kaydı oluşturur.
abstract class NotificationRepository {
  static NotificationRepository instance = FirestoreNotificationRepository();
  // Kullanıcının bildirimleri, yeniden eskiye.
  Stream<List<AppNotification>> watch(String userId);
  Future<void> markRead(Iterable<String> ids);
}

- watch: userId eşitliğiyle canlı izlenir, telefonda createdAt azalan sıralanır.
- markRead: toplu yazma (batch), yalnızca read → true. Hata: "Bildirim güncellenemedi. Lütfen tekrar deneyin."

Bildirimi uygulama, personelin işlemiyle aynı Firestore işleminde yazar (P-9.2 apply); belge kimliği işlem kaydının
kimliğidir. Yalnızca üç adım bildirim üretir (metinler P-11.1'de OperationsStore tarafından hazırlanır):
| adım | tür | başlık | metin |
| ekip atandı | fieldTeam | Saha ekibi atandı | {başlık} ({adres}) için {birim} birimi görevlendirildi. |
| çalışma başladı | fieldTeam | Çalışma başladı | Ekip {başlık} ({adres}) için çalışmaya başladı. |
| onaylandı | requestStatus | Bildiriminiz çözüldü | {başlık} ({adres}) tamamlandı. Yapılan çalışmayı bildirimin ayrıntısında görebilirsiniz. |
```

### P-13.2 – Okunmamış sayısı ve tercihler

```text
CitizenFeedStore'un bildirim bölümünü tamamla:
- notifications: kişinin kapattığı konular (P-17.1 NotificationTopic) listeden çıkarılır. Türü bir talebe bağlıysa
  (relatesToRequest) requestStatus, değilse announcements tercihine bakılır.
- Kurucuda ProfileStore dinlenir; tercih değişince CitizenFeedStore da dinleyenlerine haber verir.
- unreadCount: listede kalan okunmamışlar. markRead zaten okunmuşları göndermez; yazılamazsa sessizce geçer.

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/providers/citizen_feed_store.dart (dışa aktarır: models/app_notification.dart)
- CitizenFeedStore._() · ChangeNotifier → Oturumdaki vatandaşa ait canlı veriler: bildirimleri ve bildirimlere verdiği
  destek/beğeniler.
        static final CitizenFeedStore instance
        void connect(AppUser user)
        void disconnect()
        bool get loading
        String? get error
        void retry()
        List<AppNotification> get notifications
        int get unreadCount
        Future<void> markRead(Iterable<AppNotification> items) async
        bool hasReacted(Report report)
        bool isPending(Report report)
        Future<String?> toggleReaction(Report report) async
```

### P-13.3 – Bildirimler ekranı

```text
lib/screens/citizen/notifications_screen.dart – NotificationsScreen, başlık "Bildirimler".
- Okunmamış varsa sağ üstte "Tümünü okundu say".
- Bildirimler gün gruplarıyla (dayGroupOf: Bugün, Dün, …) listelenir; grup adı 13/w700 muted.
- Kart 16 yarıçap, dolgu 14: 42'lik kutuda türün simgesi (rengin %12'si zemin), tür adı 11/w700 türün renginde, sağda
  relativeTime 11 muted, okunmamışsa 8'lik nokta ("Okunmadı") ve kart kenarı türün renginde (%55); başlık 14/w700,
  metin 13 muted; talebe bağlıysa "Bildirimi aç ›" 12/w700 primary.
- Dokununca okundu olur; talebe bağlıysa MapReportDetailScreen(reportId), kayıt kimliği yoksa İşlemlerim açılır.
- "Bildirimler yükleniyor…"; hatada "Tekrar dene"; boşken notifications_none_rounded simgesi (56), "Henüz bildiriminiz yok",
  "Taleplerinizin durumu değiştiğinde ve belediye duyuru yayımladığında burada göreceksiniz."

Dışa açık imzalar (parametre adları ve varsayılanlar aynen):
lib/screens/citizen/notifications_screen.dart
- NotificationsScreen() → Vatandaşın bildirimleri.
```

### Yerleşim ve ölçüler

Bu kümedeki ekranların bütün boşluk, yazı, renk ve boyut değerleri [screens/13-notifications.md](../screens/13-notifications.md) dosyasındadır.
Ekranı yazmadan önce o dosyayı oku ve ölçüleri aynen uygula.

## Kabul Kriterleri

- **AC-13.1** Bildirimler gün gruplarıyla ve türleriyle listelenir.
- **AC-13.2** Talep bildirimi okundu sayılır ve kaydı açar.
- **AC-13.3** Okunmamış sayısı ana sayfadaki zilde görünür.
- **AC-13.4** Profilde kapatılan konunun bildirimi gösterilmez.
- **AC-13.5** Bildirim yoksa boş durum görünür.

## Kapsam Dışı

Telefonun bildirim çubuğuna düşen anlık bildirim (push), e-posta ve SMS bildirimi.

## Çıktılar

| Prompt | Dosyalar |
|---|---|
| P-13.1 | `lib/repositories/notification_repository.dart` |
| P-13.2 | `lib/providers/citizen_feed_store.dart` |
| P-13.3 | `lib/screens/citizen/notifications_screen.dart` |

**Test senaryoları** – test adları kabul kriterinin numarasıyla başlar.

`test/home_and_notifications_test.dart`

- AC-13.1 Bildirimler: Bildirimler gün gruplarıyla ve türleriyle listelenir
- AC-13.2 Bildirimler: Talep bildirimi okundu sayılır ve kaydı açar
- AC-13.3 Bildirimler: Okunmamış sayısı ana sayfadaki zilde görünür
- AC-13.4 Bildirimler: Profilde kapatılan konunun bildirimi gösterilmez
- AC-13.5 Bildirimler: Bildirim yoksa boş durum gösterilir
