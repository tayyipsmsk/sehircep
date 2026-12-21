import 'package:flutter/foundation.dart';

import 'package:sehircep/providers/session_store.dart';

/// Kullanıcı başına ulaşım kartı. Firebase bağlanana kadar yalnızca uygulama
/// açıkken bellekte tutulur; kart, onu ekleyen hesaba aittir. Çıkış yapılınca
/// başka bir hesapta görünmez, aynı hesapla dönülünce yeniden görünür.
class TransitCardStore extends ChangeNotifier {
  TransitCardStore._() {
    // Oturum değişince kart bilgisi yeni kullanıcıya göre yenilenir.
    SessionStore.instance.addListener(notifyListeners);
  }

  static final TransitCardStore instance = TransitCardStore._();

  final Set<String> _owners = {};

  String? get _userId => SessionStore.instance.user?.id;

  /// Oturumdaki kullanıcının eklenmiş bir kartı var mı.
  bool get hasCard => _owners.contains(_userId);

  /// Bu bakiye gerçek bir karttan alınmaz; yalnızca demo içindir.
  String get balanceLabel => '125,00 ₺';

  void addDemoCard() {
    final userId = _userId;
    if (userId == null || !_owners.add(userId)) return;
    notifyListeners();
  }

  void removeCard() {
    if (!_owners.remove(_userId)) return;
    notifyListeners();
  }
}
