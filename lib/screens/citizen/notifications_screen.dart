// P-13.3 – Bildirimler ekranı

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Vatandaşın bildirimleri. Talebinin durumu değiştikçe Firestore'dan
/// kendiliğinden gelir; dokununca okundu sayılır ve ilgili kayıt açılır.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = CitizenFeedStore.instance;
    return ListenableBuilder(
      listenable: feed,
      builder: (context, _) => Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          title: const Text(
            'Bildirimler',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
          ),
          actions: [
            if (feed.unreadCount > 0)
              TextButton(
                onPressed: () => feed.markRead(feed.notifications),
                child: const Text('Tümünü okundu say'),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: _buildBody(feed),
      ),
    );
  }

  Widget _buildBody(CitizenFeedStore feed) {
    if (feed.loading) {
      return const Center(
        child: LoadingView(message: 'Bildirimler yükleniyor…'),
      );
    }
    final list = feed.notifications;
    if (feed.error case final message? when list.isEmpty) {
      return Center(
        child: ErrorRetryView(message: message, onRetry: feed.retry),
      );
    }
    if (list.isEmpty) return const _EmptyNotifications();
    final now = DateTime.now();
    final groups = <String, List<AppNotification>>{};
    for (final item in list) {
      groups.putIfAbsent(dayGroupOf(item.createdAt, now), () => []).add(item);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        for (final MapEntry(key: group, value: entries) in groups.entries) ...[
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
          for (final item in entries) _NotificationTile(item: item, now: now),
        ],
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.now});
  final AppNotification item;
  final DateTime now;

  void _open(BuildContext context) {
    CitizenFeedStore.instance.markRead([item]);
    if (!item.kind.relatesToRequest) return;
    final reportId = item.reportId;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => reportId == null
            ? const MyRequestsScreen()
            : MapReportDetailScreen(reportId: reportId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kind = item.kind;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppBrand.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: item.read
                ? AppBrand.cardBorder
                : kind.color.withValues(alpha: .55),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _open(context),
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
                          if (!item.read) ...[
                            const SizedBox(width: 6),
                            Semantics(
                              label: 'Okunmadı',
                              child: CircleAvatar(
                                radius: 4,
                                backgroundColor: kind.color,
                              ),
                            ),
                          ],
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
                          'Bildirimi aç ›',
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
