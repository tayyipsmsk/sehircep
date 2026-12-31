# Bildirimler – Yerleşim ve Ölçüler

Küme: [13-notifications.md](../modules/13-notifications.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir. Kodu yazarken prompt metniyle birlikte kullanılır:
davranışı prompt, görünümü bu döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur (`child`) |
| girintili satırlar | çocuklar (`children`) sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `x ise:` … `değilse:` | koşula göre gösterilen parça |
| `her … için:` | listedeki her öğe için yinelenen parça |
| `ipucu`, `örnek yazı`, `etiket` | `tooltip`, `hintText`, `labelText` |
| `_Ad(…):` | yalnızca o dosyada kullanılan yardımcı bileşen |

`onTap → …`, `onPressed → …` dokununca çalışan işlevi, `denetim(v) → …` alanın `validator` kuralını verir. Alt çizgiyle başlayan işlevler
(`_save` gibi) o ekrana özeldir; ne yaptıkları promptta anlatılır.

## P-13.3 · `lib/screens/citizen/notifications_screen.dart`

```text
NotificationsScreen:
  feed = CitizenFeedStore.instance
  ListenableBuilder:
    Scaffold(zemin background, body _buildBody(feed)):
      appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
        title: Text('Bildirimler', w800 ink)
        actions: 
          feed.unreadCount > 0 ise:
            TextButton(onPressed → feed.markRead(feed.notifications)) > Text('Tümünü okundu say')
          · 8
  _buildBody(feed):
    feed.loading ise:
      Center > LoadingView(message 'Bildirimler yükleniyor…')
    list = feed.notifications
    feed.error case final message? when list.isEmpty ise:
      Center > ErrorRetryView(message message, onRetry → feed.retry)
    list.isEmpty ise:
      _EmptyNotifications
    now = DateTime.now()
    groups = <String, List<AppNotification>>{}
    ListView(dolgu 20,4,20,24):
      her final MapEntry(key: group, value: entries) in groups.entries için:
        Padding(dolgu 4,10,4,8) > Text(group, 13/w700 muted)
        her final item in entries için:
          _NotificationTile(item item, now now)
_NotificationTile(item, now):
  kind = item.kind
  Padding(dolgu alt 10) > Material(renk card, biçim yarıçap 16 kenar 1px item.read ? cardBorder : kind.color.withValues(alpha: .55)) > InkWell(yarıçap 16, onTap → _open(context)) > Padding(dolgu 14) > Row(çapraz start):
    Container(en 42, boy 42, renk kind.color.withValues(alpha: .12), yarıçap 12) > Icon(kind.icon, renk kind.color, 22)
    · 12
    Expanded > Column(çapraz start):
      Row:
        Text(kind.label, 11/w700 kind.color)
        Spacer
        Text(relativeTime(item.createdAt, now), 11 muted)
        !item.read ise:
          · 6
          Semantics(label 'Okunmadı') > CircleAvatar(radius 4, zemin kind.color)
      · 3
      Text(item.title, 14/w700 ink)
      · 3
      Text(item.body, 13 muted satır 1.35)
      kind.relatesToRequest ise:
        · 8
        Text('Bildirimi aç ›', 12/w700 primary)
_EmptyNotifications:
  Center > Padding(dolgu 32) > Column(mainAxisSize min):
    Icon(notifications_none_rounded, 56, renk fieldBorder)
    · 12
    Text('Henüz bildiriminiz yok', 17/w800 ink)
    · 6
    Text('Taleplerinizin durumu değiştiğinde ve belediye duyuru yayımladığında burada göreceksiniz.', textAlign center, 14 muted satır 1.4)
```
