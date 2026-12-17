import 'package:flutter/foundation.dart';

/// Görülme bilgisi bu uygulama oturumu boyunca saklanır.
class CityStoryStore extends ChangeNotifier {
  CityStoryStore._();
  static final CityStoryStore instance = CityStoryStore._();

  final Set<int> _viewed = <int>{};

  bool isViewed(int index) => _viewed.contains(index);

  void markViewed(int index) {
    if (_viewed.add(index)) notifyListeners();
  }

  void reset() {
    if (_viewed.isEmpty) return;
    _viewed.clear();
    notifyListeners();
  }
}
