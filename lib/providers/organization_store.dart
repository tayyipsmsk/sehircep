// P-6.3 – Yetki tablosu, birimler ve roller

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/demo_accounts.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/providers/access_control.dart';
import 'package:sehircep/repositories/organization_repository.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/services/auth_service.dart';

/// Başlangıç verisindeki birimler (`tool/firebase` ile aynı sırada).
const _defaultDepartments = <String>[
  'Fen İşleri',
  'Elektrik ve Aydınlatma',
  'Temizlik İşleri',
  'Su ve Kanalizasyon',
  'Park ve Bahçeler',
  'Veteriner İşleri',
];

/// Birimler, rol yetkileri ve (Sistem Yöneticisi için) kullanıcılar.
/// Veriler Firestore'dan okunur; değişiklikler önce Firestore'a yazılır,
/// başarılı olursa ekranlara yansır. Hata olursa ekranda gösterilecek Türkçe
/// açıklama döner ve hiçbir şey değişmez.
class OrganizationStore extends ChangeNotifier {
  OrganizationStore._();

  static final OrganizationStore instance = OrganizationStore._();

  final List<AppUser> _users = [];
  final List<Department> _departments = [];

  OrganizationRepository get _repository => OrganizationRepository.instance;

  List<AppUser> get users => List.unmodifiable(_users);

  /// Birim adları, listelenme sırasıyla.
  List<String> get departments => [for (final d in _departments) d.name];

  /// Birim kimliği → görünen ad.
  Map<String, String> get departmentNames => {
    for (final d in _departments) d.id: d.name,
  };

  String? departmentIdOf(String? name) {
    for (final d in _departments) {
      if (d.name == name) return d.id;
    }
    return null;
  }

  AppUser? userById(String id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  AppUser? userByEmail(String email) {
    final key = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == key) return user;
    }
    return null;
  }

  /// Oturum açılırken birimleri ve rol yetkilerini okur. Hata olursa
  /// [AppFailure] fırlatılır.
  Future<void> load() async {
    final departments = await _repository.fetchDepartments();
    final permissions = await _repository.fetchRolePermissions();
    _departments
      ..clear()
      ..addAll(departments);
    AccessControl.instance.load(permissions);
    notifyListeners();
  }

  /// Sistem Yöneticisinin yönetim ekranları için tüm kullanıcıları okur.
  Future<void> loadUsers() async {
    final users = await _repository.fetchUsers(
      departmentNames: departmentNames,
    );
    _users
      ..clear()
      ..addAll(users);
    notifyListeners();
  }

  /// Oturum kapanınca kullanıcı listesi bellekte kalmaz.
  void clearUsers() {
    if (_users.isEmpty) return;
    _users.clear();
    notifyListeners();
  }

  int _activeAdminCount() =>
      _users.where((u) => u.role == UserRole.systemAdmin && u.active).length;

  /// Doğrulama hatası varsa açıklamasını döner; başarılıysa `null`.
  String? validateUser(AppUser user, {String? excludingId}) {
    if (user.name.trim().length < 2) return 'Ad soyad girin.';
    final email = user.email.trim();
    if (email.isEmpty || !email.contains('@')) {
      return 'Geçerli bir e-posta adresi girin.';
    }
    final existing = userByEmail(email);
    if (existing != null && existing.id != excludingId) {
      return 'Bu e-posta adresiyle kayıtlı bir kullanıcı var.';
    }
    if (user.role.needsDepartment && departmentIdOf(user.department) == null) {
      return '${user.role.label} için birim seçin.';
    }
    return null;
  }

  /// Yeni personel: Authentication'da hesap açılır, `users` belgesi yazılır ve
  /// kişiye şifresini belirlemesi için e-posta gönderilir.
  Future<String?> addUser(AppUser draft) async {
    final error = validateUser(draft);
    if (error != null) return error;
    final email = draft.email.trim().toLowerCase();
    final department = draft.role.needsDepartment ? draft.department : null;
    try {
      final uid = await AuthService.instance.createStaffAccount(
        email: email,
        onCreated: (uid) => _repository.createUser(
          _clean(draft, id: uid, email: email, department: department),
          departmentId: departmentIdOf(department),
        ),
      );
      _users.add(_clean(draft, id: uid, email: email, department: department));
    } on AppFailure catch (failure) {
      return failure.message;
    }
    notifyListeners();
    return null;
  }

  /// Ad, rol, birim ve aktiflik değişikliği. E-posta giriş adresi olduğundan
  /// burada değiştirilmez.
  Future<String?> updateUser(AppUser updated) async {
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index < 0) return 'Kullanıcı bulunamadı.';
    final previous = _users[index];
    final error = validateUser(
      updated.copyWith(email: previous.email),
      excludingId: updated.id,
    );
    if (error != null) return error;
    final losesAdmin =
        previous.role == UserRole.systemAdmin &&
        previous.active &&
        (updated.role != UserRole.systemAdmin || !updated.active);
    if (losesAdmin && _activeAdminCount() <= 1) {
      return 'Sistemde en az bir aktif Sistem Yöneticisi kalmalıdır.';
    }
    final department = updated.role.needsDepartment ? updated.department : null;
    final next = _clean(
      updated,
      id: previous.id,
      email: previous.email,
      department: department,
    );
    try {
      await _repository.updateUser(
        next,
        departmentId: departmentIdOf(department),
      );
    } on AppFailure catch (failure) {
      return failure.message;
    }
    _users[index] = next;
    notifyListeners();
    return null;
  }

  AppUser _clean(
    AppUser user, {
    required String id,
    required String email,
    required String? department,
  }) => AppUser(
    id: id,
    name: user.name.trim(),
    email: email,
    role: user.role,
    department: department,
    active: user.active,
  );

  Future<String?> addDepartment(String name) async {
    final value = name.trim();
    if (value.isEmpty) return 'Birim adı girin.';
    final id = departmentSlug(value);
    if (_departments.any(
      (d) => d.id == id || d.name.toLowerCase() == value.toLowerCase(),
    )) {
      return 'Bu adla bir birim zaten var.';
    }
    final order = _departments.fold(
      0,
      (max, d) => d.order > max ? d.order : max,
    );
    final department = Department(id: id, name: value, order: order + 1);
    try {
      await _repository.addDepartment(department);
    } on AppFailure catch (failure) {
      return failure.message;
    }
    _departments.add(department);
    notifyListeners();
    return null;
  }

  /// Bağlı kullanıcısı, talebi veya bildirim kategorisi olan birim silinemez
  /// (veri bütünlüğü).
  Future<String?> removeDepartment(
    String name, {
    required bool hasTickets,
  }) async {
    final id = departmentIdOf(name);
    if (id == null) return 'Birim bulunamadı.';
    if (_users.any((u) => u.department == name)) {
      return 'Bu birime bağlı kullanıcılar var; önce onları başka birime taşıyın.';
    }
    if (hasTickets) return 'Bu birime ait talepler var; birim silinemez.';
    try {
      final categories = await ReportRepository.instance.fetchCategories();
      if (categories.any((category) => category.departmentId == id)) {
        return 'Arıza bildirimi kategorileri bu birime bağlı; birim silinemez.';
      }
      await _repository.removeDepartment(id);
    } on AppFailure catch (failure) {
      return failure.message;
    }
    _departments.removeWhere((d) => d.id == id);
    notifyListeners();
    return null;
  }

  /// Rol yetkisini açar ya da kapatır. Değişiklik ekranlara hemen yansır;
  /// kaydedilemezse geri alınır ve hata açıklaması döner.
  Future<String?> setPermission(
    UserRole role,
    Permission permission,
    bool enabled,
  ) async {
    final access = AccessControl.instance;
    if (!access.setPermission(role, permission, enabled)) return null;
    try {
      await _repository.saveRolePermissions(role, access.permissionsOf(role));
    } on AppFailure catch (failure) {
      access.setPermission(role, permission, !enabled);
      return failure.message;
    }
    return null;
  }

  /// Testlerde başlangıç verisine döner: demo hesaplar ve varsayılan birimler.
  @visibleForTesting
  void reset() {
    _users
      ..clear()
      ..addAll(demoAccounts);
    _departments
      ..clear()
      ..addAll([
        for (final (i, name) in _defaultDepartments.indexed)
          Department(id: departmentSlug(name), name: name, order: i + 1),
      ]);
    notifyListeners();
  }
}
