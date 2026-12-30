// P-10.1 – Tepkiler
// P-13.2 – Okunmamış sayısı ve tercihler

import 'package:flutter/foundation.dart';

import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/repositories/notification_repository.dart';
import 'package:sehircep/repositories/report_repository.dart';

export 'package:sehircep/models/app_notification.dart';

/// Oturumdaki vatandaşa ait canlı veriler: bildirimleri ve bildirimlere
/// verdiği destek/beğeniler. Girişte bağlanır, çıkışta kapanır.
class CitizenFeedStore extends ChangeNotifier {
  CitizenFeedStore._() {
    ProfileStore.instance.addListener(notifyListeners);
  }

  static final CitizenFeedStore instance = CitizenFeedStore._();

  String? _userId;
  LiveData<List<AppNotification>>? _notifications;
  LiveData<Set<Reaction>>? _reactions;

  /// Sunucuya yazılmakta olan tepkiler; düğme ikinci kez çalışmaz.
  final _pending = <Reaction>{};

  void connect(AppUser user) {
    _close();
    if (user.role == UserRole.citizen) {
      _userId = user.id;
      _notifications = LiveData(
        () => NotificationRepository.instance.watch(user.id),
      )..addListener(notifyListeners);
      _reactions = LiveData(
        () => ReportRepository.instance.watchReactions(user.id),
      )..addListener(notifyListeners);
    }
    notifyListeners();
  }

  void disconnect() {
    _close();
    notifyListeners();
  }

  void _close() {
    _notifications?.dispose();
    _reactions?.dispose();
    _notifications = null;
    _reactions = null;
    _userId = null;
    _pending.clear();
  }

  bool get loading => _notifications?.loading ?? false;
  String? get error => _notifications?.error;
  void retry() => _notifications?.retry();

  /// Bildirimler, yeniden eskiye. Profilde kapatılan konular gösterilmez.
  List<AppNotification> get notifications {
    final userId = _userId;
    if (userId == null) return const [];
    final details = ProfileStore.instance.detailsOf(userId);
    return [
      for (final item in _notifications?.value ?? const <AppNotification>[])
        if (details.isOn(
          item.kind.relatesToRequest
              ? NotificationTopic.requestStatus
              : NotificationTopic.announcements,
        ))
          item,
    ];
  }

  int get unreadCount => notifications.where((item) => !item.read).length;

  /// Bildirimleri okundu işaretler; yazılamazsa okunmamış kalırlar.
  Future<void> markRead(Iterable<AppNotification> items) async {
    final ids = [
      for (final item in items)
        if (!item.read) item.id,
    ];
    if (ids.isEmpty) return;
    try {
      await NotificationRepository.instance.markRead(ids);
    } on AppFailure {
      // Okundu bilgisi ikincildir; kullanıcı ayrıntıyı yine de görür.
    }
  }

  bool hasReacted(Report report) =>
      _reactions?.value?.contains((
        reportId: report.id,
        kind: report.reaction,
      )) ??
      false;

  bool isPending(Report report) =>
      _pending.contains((reportId: report.id, kind: report.reaction));

  /// Desteği ya da beğeniyi verir veya geri alır. Başarılıysa `null`, değilse
  /// kullanıcıya gösterilecek açıklama döner.
  Future<String?> toggleReaction(Report report) async {
    final userId = _userId;
    if (userId == null) return 'Bu işlem vatandaş hesabıyla yapılabilir.';
    final reaction = (reportId: report.id, kind: report.reaction);
    if (!_pending.add(reaction)) return null;
    final on = !hasReacted(report);
    notifyListeners();
    try {
      await ReportRepository.instance.setReaction(
        reaction,
        userId: userId,
        on: on,
      );
      return null;
    } on AppFailure catch (failure) {
      return failure.message;
    } finally {
      _pending.remove(reaction);
      notifyListeners();
    }
  }
}
