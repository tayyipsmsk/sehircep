import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/app_failure.dart';

const _offline =
    'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.';

/// Firestore hatasını kullanıcıya gösterilecek Türkçe açıklamaya çevirir.
AppFailure firestoreFailure(Object error, {required String fallback}) {
  if (error is AppFailure) return error;
  if (error is TimeoutException) return const AppFailure(_offline);
  if (error is FirebaseException) {
    return AppFailure(switch (error.code) {
      'permission-denied' => 'Bu işlem için yetkiniz yok.',
      'unavailable' || 'deadline-exceeded' => _offline,
      'resource-exhausted' =>
        'Günlük kullanım sınırına ulaşıldı. Lütfen daha sonra tekrar deneyin.',
      _ => fallback,
    });
  }
  return AppFailure(fallback);
}

/// Firestore işlemini çalıştırır; hata olursa [AppFailure] fırlatır.
Future<T> guardFirestore<T>(
  Future<T> Function() action, {
  required String fallback,
}) async {
  try {
    return await action();
  } on Exception catch (error) {
    throw firestoreFailure(error, fallback: fallback);
  }
}

/// Canlı sorgunun hatalarını [AppFailure] olarak iletir.
Stream<T> guardStream<T>(Stream<T> stream) => stream.handleError(
  (Object error) => throw firestoreFailure(
    error,
    fallback: 'Bilgiler yüklenemedi. Lütfen tekrar deneyin.',
  ),
);
