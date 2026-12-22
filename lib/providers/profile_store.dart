import 'package:flutter/foundation.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/profile_details.dart';
import 'package:sehircep/repositories/user_repository.dart';

export 'package:sehircep/models/profile_details.dart';

/// Kullanıcı başına profil bilgileri. Girişte Firestore'daki `users`
/// belgesinden yüklenir; değişiklikler aynı belgeye yazılır.
class ProfileStore extends ChangeNotifier {
  ProfileStore._();
  static final instance = ProfileStore._();

  final _details = <String, ProfileDetails>{};

  ProfileDetails detailsOf(String userId) =>
      _details[userId] ?? const ProfileDetails();

  /// Firestore'dan okunan ya da kaydedilmiş bilgileri ekrana yansıtır.
  void load(String userId, ProfileDetails details) {
    _details[userId] = details;
    notifyListeners();
  }

  /// Bildirim tercihini hemen gösterir ve Firestore'a yazar. Yazılamazsa
  /// eski değere döner ve [AppFailure] fırlatır.
  Future<void> setNotification(
    String userId,
    NotificationTopic topic,
    bool enabled,
  ) async {
    final previous = detailsOf(userId);
    final next = previous.copyWith(
      notifications: {...previous.notifications, topic: enabled},
    );
    load(userId, next);
    try {
      await UserRepository.instance.saveNotificationPrefs(
        userId,
        next.notifications,
      );
    } on AppFailure {
      load(userId, previous);
      rethrow;
    }
  }

  @visibleForTesting
  void clear() {
    _details.clear();
    notifyListeners();
  }
}
