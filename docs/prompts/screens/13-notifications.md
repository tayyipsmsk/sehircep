# Bildirimler – Yerleşim ve Ölçüler

Küme: [13-notifications.md](../modules/13-notifications.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir; promptla birlikte kullanılır: davranışı prompt, görünümü bu
döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir. Kodu sen yazarsın.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur |
| girintili satırlar | çocuklar, sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `mesaj varsa:` … `değilse:` | koşula göre gösterilen parça |
| `… içindeki her … için:` | listedeki her öğe için yinelenen parça |
| `(a ise 8, değilse 10)` | duruma göre değişen değer |
| `'{n} kayıt'` | süslü ayraç içi, o andaki değerle yazılır |
| `dokununca → …`, `basınca → …` | o işlev çalışır; ne yaptığı promptta anlatılır |
| `denetim (value) → …` | form alanının uyarı kuralı |
| `cardBorder %55` | rengin saydamlığı |

Promptta adı geçmeyen bileşen ve işlevler yalnızca o dosyada kullanılır; gizli (`_` ile başlayan) tanımlanır.

## P-13.3 · `lib/screens/citizen/notifications_screen.dart`

```text
NotificationsScreen:
  feed = CitizenFeedStore
  ListenableBuilder:
    Scaffold(zemin background, body buildBody(feed)):
      üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
        başlık: Text('Bildirimler', w800 ink)
        düğmeler: 
          feed.unreadCount > 0 ise:
            TextButton(basınca → feed.markRead(feed.notifications)) > Text('Tümünü okundu say')
          · 8
  buildBody(feed):
    feed.loading ise:
      Center > LoadingView(ileti 'Bildirimler yükleniyor…')
    list = feed.notifications
    feed.error var (message) ve list boşsa:
      Center > ErrorRetryView(ileti message, onRetry → feed.retry)
    list boşsa:
      EmptyNotifications
    now = şu an
    groups = boş eşleme
    ListView(dolgu 20,4,20,24):
      groups içindeki her group ve entries için:
        Padding(dolgu 4,10,4,8) > Text(group, 13/w700 muted)
        entries içindeki her item için:
          NotificationTile(item, now)
NotificationTile(item, now):
  kind = item.kind
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 16 kenar 1px (item.read ise cardBorder, değilse kind.color %55)) > InkWell(yarıçap 16, dokununca → open) > Padding(dolgu 14) > Row(çapraz start):
    Container(en 42, boy 42, renk kind.color %12, yarıçap 12) > Icon(kind.icon, renk kind.color, 22)
    · 12
    Expanded > Column(çapraz start):
      Row:
        Text(kind.label, 11/w700 kind.color)
        Spacer
        Text(relativeTime(item.createdAt, now), 11 muted)
        item.read değilse:
          · 6
          Semantics(okunan ad 'Okunmadı') > CircleAvatar(yarıçap 4, zemin kind.color)
      · 3
      Text(item.title, 14/w700 ink)
      · 3
      Text(item.body, 13 muted satır 1.35)
      kind.relatesToRequest ise:
        · 8
        Text('Bildirimi aç ›', 12/w700 primary)
EmptyNotifications:
  Center > Padding(dolgu 32) > Column(ana boyut min):
    Icon(notifications_none_rounded, 56, renk fieldBorder)
    · 12
    Text('Henüz bildiriminiz yok', 17/w800 ink)
    · 6
    Text('Taleplerinizin durumu değiştiğinde ve belediye duyuru yayımladığında burada göreceksiniz.', yazı hizası center, 14 muted satır 1.4)
```
