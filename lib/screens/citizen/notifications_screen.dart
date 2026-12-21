import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';

/// Mevcut örnek bildirimler; veri adımında kullanıcının bildirim kayıtları
/// buraya gelecek.
List<AppNotification> sampleNotifications(DateTime now) => [
  AppNotification(
    kind: NotificationKind.requestStatus,
    title: 'Talebiniz inceleniyor',
    body: 'Sokak lambası bildiriminiz ilgili birime iletildi.',
    createdAt: now.subtract(const Duration(hours: 2)),
  ),
  AppNotification(
    kind: NotificationKind.fieldTeam,
    title: 'Saha ekibi atandı',
    body: 'Yaralı hayvan bildiriminiz için ekip görevlendirildi.',
    createdAt: now.subtract(const Duration(days: 1)),
  ),
  AppNotification(
    kind: NotificationKind.announcement,
    title: 'Yeni belediye duyurusu',
    body: 'Merkez Park yenileme çalışmalarını inceleyin.',
    createdAt: now.subtract(const Duration(days: 2)),
  ),
];

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.items});

  /// Verilmezse örnek bildirimler gösterilir.
  final List<AppNotification>? items;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final list = [...(items ?? sampleNotifications(now))]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final groups = <String, List<AppNotification>>{};
    for (final item in list) {
      groups.putIfAbsent(dayGroupOf(item.createdAt, now), () => []).add(item);
    }
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Bildirimler',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
      ),
      body: list.isEmpty
          ? const _EmptyNotifications()
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final MapEntry(key: group, value: entries)
                    in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                    child: Text(
                      group,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final item in entries)
                    _NotificationTile(item: item, now: now),
                ],
              ],
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.now});
  final AppNotification item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final kind = item.kind;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppBrand.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppBrand.cardBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // Talep bildirimleri ilgili kaydın bulunduğu İşlemlerim'i açar.
          onTap: kind.relatesToRequest
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MyRequestsScreen(),
                  ),
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: kind.color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(kind.icon, color: kind.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            kind.label,
                            style: TextStyle(
                              color: kind.color,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            relativeTime(item.createdAt, now),
                            style: const TextStyle(
                              color: AppBrand.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.body,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                      if (kind.relatesToRequest) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'İşlemlerimde gör ›',
                          style: TextStyle(
                            color: AppBrand.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 56,
            color: AppBrand.fieldBorder,
          ),
          SizedBox(height: 12),
          Text(
            'Henüz bildiriminiz yok',
            style: TextStyle(
              color: AppBrand.ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Taleplerinizin durumu değiştiğinde ve belediye duyuru '
            'yayımladığında burada göreceksiniz.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppBrand.muted, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    ),
  );
}
