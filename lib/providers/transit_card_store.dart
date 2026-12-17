import 'package:flutter/foundation.dart';

/// Sadece uygulama açıkken tutulan örnek ulaşım kartı verileri.
class TransitCardStore extends ChangeNotifier {
  TransitCardStore._();

  static final TransitCardStore instance = TransitCardStore._();

  bool _hasCard = false;
  bool get hasCard => _hasCard;

  /// Bu bakiye gerçek bir karttan alınmaz; yalnızca demo içindir.
  String get balanceLabel => '125,00 ₺';

  void addDemoCard() {
    if (_hasCard) return;
    _hasCard = true;
    notifyListeners();
  }

  void removeCard() {
    if (!_hasCard) return;
    _hasCard = false;
    notifyListeners();
  }
}
