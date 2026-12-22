import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/profile_details.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/repositories/user_repository.dart';
import 'package:sehircep/services/auth_service.dart';

/// Testlerde Firebase yerine kullanılan, bellekte çalışan giriş servisi ve
/// kullanıcı deposu. Demo hesaplar canlı projedekiyle aynı kimlik ve ortak
/// demo şifresiyle hazırdır.
class FakeBackend {
  FakeBackend._();

  static final auth = FakeAuthService();
  static final users = FakeUserRepository();

  /// Her testten önce çağrılır: kullanıcı listesi ve hesaplar demo hâline
  /// döner.
  static void install() {
    OrganizationStore.instance.reset();
    auth.reset();
    users.reset();
    AuthService.instance = auth;
    UserRepository.instance = users;
  }
}

class FakeAuthService implements AuthService {
  final _passwords = <String, String>{};
  final _uids = <String, String>{};
  final resetRequests = <String>[];
  String? _currentUserId;

  /// Bir sonraki işlemde bu hatayı fırlatır (bağlantı sorunu denemeleri).
  AppFailure? failNext;

  void reset() {
    _passwords.clear();
    _uids.clear();
    resetRequests.clear();
    _currentUserId = null;
    failNext = null;
    for (final user in OrganizationStore.instance.users) {
      _passwords[user.email] = demoAccountPassword;
      _uids[user.email] = user.id;
    }
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  @override
  String? get currentUserId => _currentUserId;

  /// Uygulama yeniden açılmış gibi önceki oturumu ayarlar.
  set restoredUserId(String? uid) => _currentUserId = uid;

  @override
  Future<String?> restoreSession() async => _currentUserId;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    _maybeFail();
    if (_passwords[email] != password) {
      throw const AppFailure('E-posta adresi veya şifre hatalı.');
    }
    return _currentUserId = _uids[email]!;
  }

  @override
  Future<String> register({
    required String email,
    required String password,
  }) async {
    _maybeFail();
    if (_passwords.containsKey(email)) {
      throw const AppFailure(
        'Bu e-posta adresiyle kayıtlı bir hesap var. Giriş yapmayı deneyin.',
      );
    }
    _passwords[email] = password;
    _uids[email] = 'citizen-$email';
    return _currentUserId = _uids[email]!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _maybeFail();
    resetRequests.add(email);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _maybeFail();
    final email = _uids.entries
        .firstWhere((entry) => entry.value == _currentUserId)
        .key;
    if (_passwords[email] != currentPassword) {
      throw const AppFailure('Mevcut şifreniz hatalı.');
    }
    _passwords[email] = newPassword;
  }

  bool passwordIs(String email, String password) =>
      _passwords[email] == password;

  @override
  Future<void> deleteCurrentAccount() async {
    _uids.removeWhere((_, uid) => uid == _currentUserId);
    _currentUserId = null;
  }

  @override
  Future<void> signOut() async => _currentUserId = null;
}

class FakeUserRepository implements UserRepository {
  final profiles = <String, UserProfile>{};

  /// Bir sonraki işlemde bu hatayı fırlatır.
  AppFailure? failNext;

  void reset() {
    profiles.clear();
    failNext = null;
    for (final user in OrganizationStore.instance.users) {
      profiles[user.id] = (user: user, details: const ProfileDetails());
    }
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  @override
  Future<UserProfile?> fetch(String uid) async {
    _maybeFail();
    return profiles[uid];
  }

  @override
  Future<void> createCitizen({
    required String uid,
    required String name,
    required String email,
    String phone = '',
  }) async {
    _maybeFail();
    profiles[uid] = (
      user: AppUser(id: uid, name: name, email: email, role: UserRole.citizen),
      details: ProfileDetails(phone: phone),
    );
  }

  @override
  Future<void> saveProfile(
    String uid, {
    required String name,
    required ProfileDetails details,
  }) async {
    _maybeFail();
    final current = profiles[uid];
    if (current == null) return;
    profiles[uid] = (user: current.user.copyWith(name: name), details: details);
  }

  @override
  Future<void> saveNotificationPrefs(
    String uid,
    Map<NotificationTopic, bool> prefs,
  ) async {
    _maybeFail();
    final current = profiles[uid];
    if (current == null) return;
    profiles[uid] = (
      user: current.user,
      details: current.details.copyWith(notifications: prefs),
    );
  }
}
