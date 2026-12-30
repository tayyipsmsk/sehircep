// P-2.5 – Canlı veri ve zaman

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/app_failure.dart';

/// Canlı akan bir verinin ekrandaki durumu: yükleniyor, hata ya da veri.
/// Oluşturulunca dinlemeye başlar; [dispose] dinlemeyi bitirir.
class LiveData<T> extends ChangeNotifier {
  LiveData(this._open) {
    _listen();
  }

  final Stream<T> Function() _open;
  StreamSubscription<T>? _subscription;
  T? _value;
  bool _hasValue = false;
  String? _error;

  /// Son gelen veri; ilk veri gelene kadar `null`.
  T? get value => _value;

  /// Kullanıcıya gösterilecek hata açıklaması.
  String? get error => _error;

  bool get loading => !_hasValue && _error == null;

  void _listen() {
    unawaited(_subscription?.cancel());
    _subscription = _open().listen(
      (value) {
        _value = value;
        _hasValue = true;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _error = error is AppFailure
            ? error.message
            : 'Bilgiler yüklenemedi. Lütfen tekrar deneyin.';
        notifyListeners();
      },
    );
  }

  /// Hatadan sonra yeniden bağlanır.
  void retry() {
    _error = null;
    notifyListeners();
    _listen();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
