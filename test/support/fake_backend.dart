// P-20.1 – Test altyapısı

import 'dart:typed_data';

import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/profile_details.dart';
import 'package:sehircep/providers/access_control.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/repositories/cemetery_repository.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/repositories/notification_repository.dart';
import 'package:sehircep/repositories/organization_repository.dart';
import 'package:sehircep/repositories/profile_photo_repository.dart';
import 'package:sehircep/repositories/report_photo_repository.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/repositories/transit_repository.dart';
import 'package:sehircep/repositories/user_repository.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/services/directions_service.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/services/market_service.dart';
import 'package:sehircep/services/phone_service.dart';
import 'package:sehircep/services/photo_service.dart';
import 'package:sehircep/services/share_service.dart';
import 'package:sehircep/services/weather_service.dart';
import 'package:sehircep/widgets/city_map.dart';

import 'fake_city_content.dart';
import 'fake_city_today.dart';
import 'fake_death_notices.dart';
import 'fake_reports.dart';
import 'fake_transit.dart';

export 'fake_city_content.dart';
export 'fake_city_today.dart';
export 'fake_death_notices.dart';
export 'fake_reports.dart';
export 'fake_transit.dart';

/// Testlerde Firebase ve telefonun kamera, konum gibi özellikleri yerine
/// kullanılan, bellekte çalışan servis ve depolar. Demo hesaplar canlı
/// projedekiyle aynı kimlik ve ortak demo şifresiyle hazırdır.
class FakeBackend {
  FakeBackend._();

  static final auth = FakeAuthService();
  static final users = FakeUserRepository();
  static final profilePhotos = FakeProfilePhotoRepository();
  static final organization = FakeOrganizationRepository();
  static final reports = FakeReportRepository();
  static final cemeteries = FakeCemeteryRepository();
  static final notices = FakeDeathNoticeRepository(cemeteries);
  static final content = FakeCityContentRepository();
  static final transit = FakeTransitRepository();
  static final transitCards = FakeTransitCardRepository();
  static final location = FakeLocationService();
  static final photoPicker = FakePhotoService();
  static final directions = FakeDirectionsService();
  static final share = FakeShareService();
  static final phone = FakePhoneService();
  static final weather = FakeWeatherService();
  static final market = FakeMarketService();

  /// Her testten önce çağrılır: kullanıcılar, birimler, yetkiler, hesaplar ve
  /// talepler başlangıç hâline döner. Personel ekranları giriş yapılmadan
  /// da denenebilsin diye talepler Sistem Yöneticisi yetkisiyle izlenir.
  static void install() {
    AccessControl.instance.reset();
    OrganizationStore.instance.reset();
    auth.reset();
    users.reset();
    profilePhotos.reset();
    organization.reset();
    AuthService.instance = auth;
    UserRepository.instance = users;
    ProfilePhotoRepository.instance = profilePhotos;
    OrganizationRepository.instance = organization;

    reports.reset();
    notices.reset();
    cemeteries.reset();
    content.reset();
    transit.reset();
    transitCards.reset();
    share.reset();
    phone.reset();
    weather.reset();
    market.reset();
    location.reset();
    photoPicker.reset();
    directions.reset();
    ReportRepository.instance = reports;
    ReportPhotoRepository.instance = reports.photos;
    NotificationRepository.instance = reports.notifications;
    DeathNoticeRepository.instance = notices;
    CemeteryRepository.instance = cemeteries;
    CityContentRepository.instance = content;
    TransitRepository.instance = transit;
    TransitCardRepository.instance = transitCards;
    ShareService.instance = share;
    PhoneService.instance = phone;
    WeatherService.instance = weather;
    MarketService.instance = market;
    LocationService.instance = location;
    PhotoService.instance = photoPicker;
    DirectionsService.instance = directions;
    CityMap.tilesEnabled = false;
    OperationsStore.instance.connect(
      demoAccounts.firstWhere((u) => u.role == UserRole.systemAdmin),
    );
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
    for (final user in demoAccounts) {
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
  Future<String> createStaffAccount({
    required String email,
    required Future<void> Function(String uid) onCreated,
  }) async {
    _maybeFail();
    if (_passwords.containsKey(email)) {
      throw const AppFailure(
        'Bu e-posta adresiyle açılmış bir hesap var. Kişiyi listeden '
        'bulup rolünü değiştirebilirsiniz.',
      );
    }
    final uid = 'staff-$email';
    // Kimsenin bilmediği geçici şifre; kişi e-postadaki bağlantıyı kullanır.
    _passwords[email] = 'gecici-$uid';
    _uids[email] = uid;
    try {
      await onCreated(uid);
    } on Object {
      _passwords.remove(email);
      _uids.remove(email);
      rethrow;
    }
    resetRequests.add(email);
    return uid;
  }

  bool hasAccount(String email) => _uids.containsKey(email);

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
    for (final user in demoAccounts) {
      profiles[user.id] = (
        user: user,
        details: const ProfileDetails(),
        seenStories: const {},
      );
    }
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  @override
  Future<UserProfile?> fetch(
    String uid, {
    Map<String, String> departmentNames = const {},
  }) async {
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
      seenStories: const {},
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
    profiles[uid] = (
      user: current.user.copyWith(name: name),
      details: details,
      seenStories: current.seenStories,
    );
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
      seenStories: current.seenStories,
    );
  }

  @override
  Future<void> saveSeenStories(String uid, Map<String, DateTime> seen) async {
    _maybeFail();
    final current = profiles[uid];
    if (current == null) return;
    profiles[uid] = (
      user: current.user,
      details: current.details,
      seenStories: seen,
    );
  }
}

class FakeProfilePhotoRepository implements ProfilePhotoRepository {
  final saved = <String, Uint8List>{};

  /// Bir sonraki işlemde bu hatayı fırlatır.
  AppFailure? failNext;

  /// Verilirse okuma bu tamamlanana kadar bekler (yavaş bağlantı).
  Future<void>? delay;

  void reset() {
    saved.clear();
    failNext = null;
    delay = null;
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  @override
  Future<Uint8List?> fetch(String userId) async {
    _maybeFail();
    final photo = saved[userId];
    await delay;
    return photo;
  }

  @override
  Future<void> save(String userId, Uint8List bytes) async {
    _maybeFail();
    saved[userId] = bytes;
  }

  @override
  Future<void> remove(String userId) async {
    _maybeFail();
    saved.remove(userId);
  }
}

/// `departments` ve `roles` koleksiyonları ile yöneticinin `users` işlemleri.
/// Kullanıcı belgeleri [FakeBackend.users] ile aynı yerde durur; böylece
/// pasif yapılan personel gerçekten giriş yapamaz.
class FakeOrganizationRepository implements OrganizationRepository {
  final departments = <Department>[];
  final roles = <UserRole, Set<Permission>>{};

  /// Bir sonraki işlemde bu hatayı fırlatır.
  AppFailure? failNext;

  void reset() {
    departments
      ..clear()
      ..addAll([
        for (final (i, name) in OrganizationStore.instance.departments.indexed)
          Department(
            id: OrganizationStore.instance.departmentIdOf(name)!,
            name: name,
            order: i + 1,
          ),
      ]);
    roles
      ..clear()
      ..addAll({
        for (final role in UserRole.values)
          role: {...AccessControl.defaultsOf(role)},
      });
    failNext = null;
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  Map<String, UserProfile> get _profiles => FakeBackend.users.profiles;

  @override
  Future<List<Department>> fetchDepartments() async {
    _maybeFail();
    return [...departments];
  }

  @override
  Future<void> addDepartment(Department department) async {
    _maybeFail();
    departments.add(department);
  }

  @override
  Future<void> removeDepartment(String id) async {
    _maybeFail();
    departments.removeWhere((d) => d.id == id);
  }

  @override
  Future<Map<UserRole, Set<Permission>>> fetchRolePermissions() async {
    _maybeFail();
    return {
      for (final entry in roles.entries) entry.key: {...entry.value},
    };
  }

  @override
  Future<void> saveRolePermissions(
    UserRole role,
    Set<Permission> permissions,
  ) async {
    _maybeFail();
    roles[role] = {...permissions};
  }

  @override
  Future<List<AppUser>> fetchUsers({
    required Map<String, String> departmentNames,
  }) async {
    _maybeFail();
    return [for (final profile in _profiles.values) profile.user];
  }

  @override
  Future<void> createUser(AppUser user, {required String? departmentId}) async {
    _maybeFail();
    _profiles[user.id] = (
      user: user,
      details: const ProfileDetails(),
      seenStories: const {},
    );
  }

  @override
  Future<void> updateUser(AppUser user, {required String? departmentId}) async {
    _maybeFail();
    final current = _profiles[user.id];
    _profiles[user.id] = (
      user: user,
      details: current?.details ?? const ProfileDetails(),
      seenStories: current?.seenStories ?? const {},
    );
  }
}
