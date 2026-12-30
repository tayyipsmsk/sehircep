// P-17.1 – Profil deposu

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/profile_details.dart';
import 'package:sehircep/repositories/profile_photo_repository.dart';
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

  /// Oturumdaki kullanıcı ve profil fotoğrafı; başkasınınki tutulmaz.
  String? _photoOwner;
  Uint8List? _photo;

  Uint8List? photoOf(String userId) => userId == _photoOwner ? _photo : null;

  /// Girişten sonra fotoğrafı okur. Okunamazsa baş harf görünmeye devam eder.
  Future<void> loadPhoto(String userId) async {
    _photoOwner = userId;
    _photo = null;
    final Uint8List? photo;
    try {
      photo = await ProfilePhotoRepository.instance.fetch(userId);
    } on AppFailure {
      return;
    }
    // Bu sırada çıkış yapıldıysa ya da yeni fotoğraf eklendiyse eski yanıt
    // kullanılmaz.
    if (photo == null || _photoOwner != userId || _photo != null) return;
    _photo = photo;
    notifyListeners();
  }

  /// Fotoğrafı kaydeder; kaydedilemezse eskisi kalır ve [AppFailure] fırlatır.
  Future<void> savePhoto(String userId, Uint8List bytes) async {
    _photoOwner = userId;
    await ProfilePhotoRepository.instance.save(userId, bytes);
    _showPhoto(userId, bytes);
  }

  Future<void> removePhoto(String userId) async {
    await ProfilePhotoRepository.instance.remove(userId);
    _showPhoto(userId, null);
  }

  void _showPhoto(String userId, Uint8List? bytes) {
    // Kayıt sürerken çıkış yapıldıysa fotoğraf telefonda tutulmaz.
    if (_photoOwner != userId) return;
    _photo = bytes;
    notifyListeners();
  }

  /// Çıkışta fotoğrafı bellekten siler.
  void forgetPhoto() {
    _photoOwner = null;
    if (_photo == null) return;
    _photo = null;
    notifyListeners();
  }

  @visibleForTesting
  void clear() {
    _details.clear();
    _photoOwner = null;
    _photo = null;
    notifyListeners();
  }
}
