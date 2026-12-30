// P-6.4 – Oturum

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/city_story_store.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/providers/profile_store.dart';
import 'package:sehircep/repositories/user_repository.dart';
import 'package:sehircep/services/auth_service.dart';

/// Uygulamadaki oturum: giriş yapmış kullanıcı ya da misafir.
///
/// Misafir; duyuru, ulaşım, harita gibi herkese açık bilgileri görebilir,
/// ancak bildirim, talep, destek ve kişisel ekranlar için giriş yapmalıdır.
/// Giriş ve kayıt Firebase Authentication ile yapılır; kullanıcının adı, rolü
/// ve birimi Firestore'daki `users` belgesinden, birimler ve rol yetkileri
/// `departments` ve `roles` koleksiyonlarından okunur.
class SessionStore extends ChangeNotifier {
  SessionStore._();
  static final instance = SessionStore._();

  AppUser? _user;

  AppUser? get user => _user;
  bool get isGuest => _user == null;

  /// Oturumdaki kullanıcıyı ayarlar (giriş sonrası ve testlerde).
  void signIn(AppUser user) {
    _user = user;
    notifyListeners();
  }

  /// E-posta ve şifreyle giriş. Hata olursa ekranda gösterilecek
  /// [AppFailure] fırlatılır ve oturum açık kalmaz.
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final uid = await AuthService.instance.signIn(
      email: email.trim().toLowerCase(),
      password: password,
    );
    return _openSession(uid);
  }

  /// Vatandaş kaydı: hesap açılır, `users` belgesi yazılır ve oturum açılır.
  Future<AppUser> registerCitizen({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final uid = await AuthService.instance.register(
      email: normalizedEmail,
      password: password,
    );
    try {
      await UserRepository.instance.createCitizen(
        uid: uid,
        name: name.trim(),
        email: normalizedEmail,
        phone: phone.trim(),
      );
    } on AppFailure {
      // Profil belgesi olmayan yarım hesap kalmasın.
      await AuthService.instance.deleteCurrentAccount();
      rethrow;
    }
    return _openSession(uid);
  }

  /// Uygulama açılırken önceki oturumu geri yükler; oturum yoksa `null`.
  Future<AppUser?> restoreSession() async {
    final uid = await AuthService.instance.restoreSession();
    if (uid == null) return null;
    return _openSession(uid);
  }

  /// Birimleri, rol yetkilerini ve kullanıcı belgesini okuyup oturumu açar.
  /// Belgesi olmayan ya da pasif hesap içeri alınmaz. Sistem Yöneticisi için
  /// yönetim ekranlarındaki kullanıcı listesi de okunur; personelin görebildiği
  /// talepler ile vatandaşın bildirimleri canlı izlenmeye başlar.
  Future<AppUser> _openSession(String uid) async {
    final organization = OrganizationStore.instance;
    final UserProfile? profile;
    try {
      await organization.load();
      profile = await UserRepository.instance.fetch(
        uid,
        departmentNames: organization.departmentNames,
      );
    } on AppFailure {
      await AuthService.instance.signOut();
      rethrow;
    }
    if (profile == null) {
      await AuthService.instance.signOut();
      throw const AppFailure(
        'Hesap bilgileriniz bulunamadı. Sistem yöneticinizle görüşün.',
      );
    }
    if (!profile.user.active) {
      await AuthService.instance.signOut();
      throw const AppFailure(
        'Bu hesap pasif durumda. Sistem yöneticinizle görüşün.',
      );
    }
    if (profile.user.can(Permission.manageUsers)) {
      try {
        await organization.loadUsers();
      } on AppFailure {
        await AuthService.instance.signOut();
        rethrow;
      }
    }
    ProfileStore.instance.load(uid, profile.details);
    CityStoryStore.instance.connect(uid, profile.seenStories);
    // Giriş beklemesin; fotoğraf gelene kadar baş harf görünür.
    unawaited(ProfileStore.instance.loadPhoto(uid));
    signIn(profile.user);
    OperationsStore.instance.connect(profile.user);
    CitizenFeedStore.instance.connect(profile.user);
    return profile.user;
  }

  /// Kişisel Bilgiler ekranında değiştirilen ad ve ek bilgileri kaydeder.
  /// Kayıt başarısız olursa [AppFailure] fırlatılır, bilgiler değişmez.
  Future<void> saveProfile({
    required String name,
    required ProfileDetails details,
  }) async {
    final current = _user;
    if (current == null) return;
    final trimmed = name.trim();
    await UserRepository.instance.saveProfile(
      current.id,
      name: trimmed,
      details: details,
    );
    ProfileStore.instance.load(current.id, details);
    signIn(current.copyWith(name: trimmed));
  }

  /// Testlerde Firebase'e gitmeden vatandaş oturumu açar.
  @visibleForTesting
  void signInCitizen({required String email, String? name}) {
    final user = AppUser(
      id: 'citizen-$email',
      name: (name == null || name.trim().isEmpty)
          ? _nameFromEmail(email)
          : name.trim(),
      email: email,
      role: UserRole.citizen,
    );
    signIn(user);
    CitizenFeedStore.instance.connect(user);
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first;
    if (local.isEmpty) return 'Vatandaş';
    return local[0].toUpperCase() + local.substring(1);
  }

  void continueAsGuest() => signOut();

  void signOut() {
    final wasSignedIn =
        _user != null || AuthService.instance.currentUserId != null;
    _user = null;
    CityStoryStore.instance.reset();
    ProfileStore.instance.forgetPhoto();
    notifyListeners();
    if (wasSignedIn) {
      // Canlı izlemeler oturumdan önce kapanır; yetki hatası oluşmaz.
      OperationsStore.instance.disconnect();
      CitizenFeedStore.instance.disconnect();
      OrganizationStore.instance.clearUsers();
      unawaited(AuthService.instance.signOut());
    }
  }
}

/// Ad soyadın baş harfi; avatar ve menü başlığında kullanılır.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  return parts.first[0].toUpperCase();
}
