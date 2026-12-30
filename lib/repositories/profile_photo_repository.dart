// P-17.1 – Profil deposu

import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/repositories/firestore_failures.dart';

/// Profil fotoğrafları. `users` belgesinden ayrı, `profile_photos`
/// koleksiyonunda durur; böylece Sistem Yöneticisinin kullanıcı listesi
/// fotoğrafları indirmez. Belge kimliği kullanıcınınkiyle (uid) aynıdır ve
/// fotoğrafı yalnızca sahibi görür.
abstract class ProfilePhotoRepository {
  static ProfilePhotoRepository instance = FirestoreProfilePhotoRepository();

  /// Fotoğrafın JPEG verisi; yoksa `null`.
  Future<Uint8List?> fetch(String userId);

  /// Fotoğrafı ekler ya da var olanın yerine koyar.
  Future<void> save(String userId, Uint8List bytes);

  Future<void> remove(String userId);
}

class FirestoreProfilePhotoRepository implements ProfilePhotoRepository {
  DocumentReference<Map<String, dynamic>> _ref(String userId) =>
      FirebaseFirestore.instance.collection('profile_photos').doc(userId);

  @override
  Future<Uint8List?> fetch(String userId) => guardFirestore(() async {
    final data = (await _ref(userId).get()).data()?['data'];
    return data is Blob ? data.bytes : null;
  }, fallback: 'Fotoğraf yüklenemedi.');

  @override
  Future<void> save(String userId, Uint8List bytes) =>
      runWrite((transaction) async {
        transaction.set(_ref(userId), {
          'contentType': 'image/jpeg',
          'data': Blob(bytes),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return null;
      });

  @override
  Future<void> remove(String userId) => runWrite((transaction) async {
    transaction.delete(_ref(userId));
    return null;
  });
}
