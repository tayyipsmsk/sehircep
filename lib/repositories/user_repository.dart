// P-6.2 – Kullanıcı deposu

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/profile_details.dart';
import 'package:sehircep/repositories/firestore_values.dart';

/// Kullanıcının hesap bilgileri ([user]) ile profilde girdiği ek bilgiler
/// ([details]) ve gördüğü durumlar ([seenStories]: durum kimliği ve görülen
/// içeriğin yayım zamanı); hepsi Firestore'da aynı `users` belgesinde durur.
typedef UserProfile = ({
  AppUser user,
  ProfileDetails details,
  Map<String, DateTime> seenStories,
});

/// `users` koleksiyonu. Belge kimliği, Firebase Authentication'daki kullanıcı
/// kimliğiyle (uid) aynıdır.
abstract class UserRepository {
  static UserRepository instance = FirestoreUserRepository();

  /// Kullanıcı belgesi yoksa `null` döner. [departmentNames] belgedeki birim
  /// kimliğini görünen ada çevirir (`departments` koleksiyonundan okunur).
  Future<UserProfile?> fetch(
    String uid, {
    Map<String, String> departmentNames = const {},
  });

  /// Kayıt ekranından açılan hesap için belge oluşturur; rol her zaman
  /// Vatandaş'tır (güvenlik kuralları da başka rolü kabul etmez).
  Future<void> createCitizen({
    required String uid,
    required String name,
    required String email,
    String phone = '',
  });

  /// Kullanıcının kendi değiştirebildiği alanları kaydeder.
  Future<void> saveProfile(
    String uid, {
    required String name,
    required ProfileDetails details,
  });

  Future<void> saveNotificationPrefs(
    String uid,
    Map<NotificationTopic, bool> prefs,
  );

  /// Görülen durumları hesaba kaydeder; başka telefonda da görülmüş sayılır.
  Future<void> saveSeenStories(String uid, Map<String, DateTime> seen);
}

class FirestoreUserRepository implements UserRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  @override
  Future<UserProfile?> fetch(
    String uid, {
    Map<String, String> departmentNames = const {},
  }) => _guard(() async {
    final snapshot = await _users.doc(uid).get();
    final data = snapshot.data();
    if (data == null) return null;
    return fromDocument(uid, data, departmentNames: departmentNames);
  });

  @override
  Future<void> createCitizen({
    required String uid,
    required String name,
    required String email,
    String phone = '',
  }) => _guard(
    () => _users.doc(uid).set({
      'name': name,
      'email': email,
      'role': UserRole.citizen.name,
      'departmentId': null,
      'active': true,
      'phone': phone,
      'district': '',
      'notificationPrefs': defaultPrefsMap,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> saveProfile(
    String uid, {
    required String name,
    required ProfileDetails details,
  }) => _guard(
    () => _users.doc(uid).update({
      'name': name,
      'phone': details.phone,
      'district': details.district,
      'notificationPrefs': _prefsToMap(details.notifications),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> saveNotificationPrefs(
    String uid,
    Map<NotificationTopic, bool> prefs,
  ) => _guard(
    () => _users.doc(uid).update({
      'notificationPrefs': _prefsToMap(prefs),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> saveSeenStories(String uid, Map<String, DateTime> seen) => _guard(
    () => _users.doc(uid).update({
      'seenStories': {
        for (final entry in seen.entries)
          entry.key: Timestamp.fromDate(entry.value),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  /// Yeni hesapların bildirim tercihleri.
  static Map<String, bool> get defaultPrefsMap =>
      _prefsToMap(ProfileDetails.defaultNotifications);

  /// Firestore belgesini uygulama modeline çevirir. Bilinmeyen rol yerine en
  /// kısıtlı rol (Vatandaş) kullanılır; [departmentNames] içinde olmayan birim
  /// kimliği birimsiz sayılır.
  static UserProfile fromDocument(
    String uid,
    Map<String, dynamic> data, {
    required Map<String, String> departmentNames,
  }) {
    final role = UserRole.values.firstWhere(
      (r) => r.name == data['role'],
      orElse: () => UserRole.citizen,
    );
    final prefs = data['notificationPrefs'];
    final seen = data['seenStories'];
    return (
      user: AppUser(
        id: uid,
        name: (data['name'] as String?) ?? '',
        email: (data['email'] as String?) ?? '',
        role: role,
        department: departmentNames[data['departmentId']],
        active: (data['active'] as bool?) ?? true,
      ),
      details: ProfileDetails(
        phone: (data['phone'] as String?) ?? '',
        district: (data['district'] as String?) ?? '',
        notifications: {
          for (final topic in NotificationTopic.values)
            topic: prefs is Map && prefs[topic.name] is bool
                ? prefs[topic.name] as bool
                : ProfileDetails.defaultNotifications[topic] ?? false,
        },
      ),
      seenStories: {
        if (seen is Map)
          for (final entry in seen.entries)
            '${entry.key}': ?dateOf(entry.value),
      },
    );
  }

  static Map<String, bool> _prefsToMap(Map<NotificationTopic, bool> prefs) => {
    for (final entry in prefs.entries) entry.key.name: entry.value,
  };

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw AppFailure(switch (error.code) {
        'permission-denied' => 'Bu işlem için yetkiniz yok.',
        'unavailable' => 'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
        _ => 'Bilgiler kaydedilemedi. Lütfen tekrar deneyin.',
      });
    }
  }
}
