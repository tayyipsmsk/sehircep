// P-4.2 – Firestore yardımcıları

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/app_failure.dart';

/// İnternet yokken gösterilen açıklama.
const offlineMessage =
    'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.';

/// Firestore hatasını kullanıcıya gösterilecek Türkçe açıklamaya çevirir.
AppFailure firestoreFailure(Object error, {required String fallback}) {
  if (error is AppFailure) return error;
  if (error is TimeoutException) return const AppFailure(offlineMessage);
  if (error is FirebaseException) {
    return AppFailure(switch (error.code) {
      'permission-denied' => 'Bu işlem için yetkiniz yok.',
      'unavailable' || 'deadline-exceeded' => offlineMessage,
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
  (Object error) => throw firestoreFailure(error, fallback: loadFailed),
);

/// Okuma hatalarının ortak açıklaması.
const loadFailed = 'Bilgiler yüklenemedi. Lütfen tekrar deneyin.';

/// Birbirine bağlı kayıtları tek işlemde yazar. [action] kullanıcıya
/// gösterilecek bir engel dönerse hiçbir şey yazılmaz ve açıklama
/// [AppFailure] olarak fırlatılır. İşlem internet olmadan kaydedilmiş gibi
/// görünmez; bağlantı yoksa hata verir.
Future<void> runWrite(
  Future<String?> Function(Transaction transaction) action,
) async {
  final problem = await guardFirestore(
    () => FirebaseFirestore.instance
        .runTransaction(action, timeout: const Duration(seconds: 20))
        .timeout(const Duration(seconds: 30)),
    fallback: 'İşlem kaydedilemedi. Lütfen tekrar deneyin.',
  );
  if (problem != null) throw AppFailure(problem);
}
