// P-20.1 – Test altyapısı

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'support/fake_backend.dart';

/// Tüm testlerden önce çalışır: Firebase yerine bellekteki sahte giriş
/// servisi ve kullanıcı deposu kullanılır; testler internete bağlanmaz.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(FakeBackend.install);
  await testMain();
}
