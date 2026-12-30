// P-7.2 – Şehir durumu ve görülen durumlar

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/repositories/user_repository.dart';

/// Görülen durumlar. Giriş yapmış kişide `users` belgesinde saklanır;
/// misafirde uygulama açık kaldığı sürece hatırlanır.
class CityStoryStore extends ChangeNotifier {
  CityStoryStore._();
  static final CityStoryStore instance = CityStoryStore._();

  /// Saklanan en fazla kayıt; süresi çoktan dolmuş eski durumlar silinir.
  static const _limit = 100;

  final _seen = <String, DateTime>{};
  String? _userId;

  /// Aynı kimlikle yenilenen durum (ör. her akşamın nöbetçi eczaneleri)
  /// yeniden görülmemiş olur.
  bool isSeen(CityStory story) {
    final seenAt = _seen[story.id];
    return seenAt != null && !seenAt.isBefore(story.publishedAt);
  }

  void markSeen(CityStory story) {
    if (isSeen(story)) return;
    _seen[story.id] = story.publishedAt;
    if (_seen.length > _limit) {
      final oldest = _seen.entries.reduce(
        (a, b) => a.value.isBefore(b.value) ? a : b,
      );
      _seen.remove(oldest.key);
    }
    notifyListeners();
    if (_userId case final userId?) _save(userId, {..._seen});
  }

  /// Kaydedilemezse kullanıcı rahatsız edilmez; durum bu oturumda yine
  /// görülmüş sayılır.
  Future<void> _save(String userId, Map<String, DateTime> seen) async {
    try {
      await UserRepository.instance.saveSeenStories(userId, seen);
    } on AppFailure catch (_) {}
  }

  /// Girişte kişinin daha önce gördüğü durumları yükler.
  void connect(String userId, Map<String, DateTime> seen) {
    _userId = userId;
    _seen
      ..clear()
      ..addAll(seen);
    notifyListeners();
  }

  /// Çıkışta ve misafir girişinde baştan başlar.
  void reset() {
    _userId = null;
    if (_seen.isEmpty) return;
    _seen.clear();
    notifyListeners();
  }
}
