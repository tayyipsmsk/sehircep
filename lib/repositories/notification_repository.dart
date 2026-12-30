// P-13.1 – Bildirim deposu

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

/// `notifications` koleksiyonu: talebin durumu değiştikçe sahibine yazılan
/// bildirimler. Yeni bildirimi, işlemi yapan personelin kaydı oluşturur.
abstract class NotificationRepository {
  static NotificationRepository instance = FirestoreNotificationRepository();

  /// Kullanıcının bildirimleri, yeniden eskiye.
  Stream<List<AppNotification>> watch(String userId);

  Future<void> markRead(Iterable<String> ids);
}

class FirestoreNotificationRepository implements NotificationRepository {
  CollectionReference<Map<String, dynamic>> get _notifications =>
      FirebaseFirestore.instance.collection('notifications');

  @override
  Stream<List<AppNotification>> watch(String userId) => guardStream(
    _notifications
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs) _fromDocument(doc.id, doc.data()),
          ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        ),
  );

  @override
  Future<void> markRead(Iterable<String> ids) => guardFirestore(() {
    final batch = FirebaseFirestore.instance.batch();
    for (final id in ids) {
      batch.update(_notifications.doc(id), {'read': true});
    }
    return batch.commit();
  }, fallback: 'Bildirim güncellenemedi. Lütfen tekrar deneyin.');

  static AppNotification _fromDocument(String id, Map<String, dynamic> data) =>
      AppNotification(
        id: id,
        kind: NotificationKind.values.firstWhere(
          (kind) => kind.name == data['kind'],
          orElse: () => NotificationKind.requestStatus,
        ),
        title: (data['title'] as String?) ?? '',
        body: (data['body'] as String?) ?? '',
        createdAt: dateOf(data['createdAt']) ?? DateTime.now(),
        reportId: data['reportId'] as String?,
        read: data['read'] == true,
      );
}
