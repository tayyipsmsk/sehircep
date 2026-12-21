import 'package:flutter/foundation.dart';

import 'package:sehircep/models/app_user.dart';

const _defaultDepartments = <String>[
  'Fen İşleri',
  'Elektrik ve Aydınlatma',
  'Temizlik İşleri',
  'Su ve Kanalizasyon',
  'Park ve Bahçeler',
  'Veteriner İşleri',
  'Cenaze Hizmetleri',
];

const _demoUsers = <AppUser>[
  AppUser(
    id: 'u-admin',
    name: 'Murat A.',
    email: 'admin@demo.com',
    role: UserRole.systemAdmin,
  ),
  AppUser(
    id: 'u-unit-fen',
    name: 'Zeynep D.',
    email: 'yonetici@demo.com',
    role: UserRole.unitManager,
    department: 'Fen İşleri',
  ),
  AppUser(
    id: 'u-unit-elektrik',
    name: 'Hakan Y.',
    email: 'elektrik.yonetici@demo.com',
    role: UserRole.unitManager,
    department: 'Elektrik ve Aydınlatma',
  ),
  AppUser(
    id: 'u-field-fen',
    name: 'Emre K.',
    email: 'usta@demo.com',
    role: UserRole.fieldTeam,
    department: 'Fen İşleri',
  ),
  AppUser(
    id: 'u-field-elektrik',
    name: 'Ali V.',
    email: 'elektrik.usta@demo.com',
    role: UserRole.fieldTeam,
    department: 'Elektrik ve Aydınlatma',
  ),
  AppUser(
    id: 'u-observer',
    name: 'Selin T.',
    email: 'gozlemci@demo.com',
    role: UserRole.observer,
  ),
  AppUser(
    id: 'u-citizen',
    name: 'Ayşe Y.',
    email: 'vatandas@demo.com',
    role: UserRole.citizen,
  ),
];

/// Kullanıcılar ve birimler. Firestore'a geçişte `users` ve `departments`
/// koleksiyonlarına taşınacaktır; şimdilik oturum boyunca bellekte durur.
class OrganizationStore extends ChangeNotifier {
  OrganizationStore._() {
    reset();
  }

  static final OrganizationStore instance = OrganizationStore._();

  final List<AppUser> _users = [];
  final List<String> _departments = [];
  int _nextId = 1;

  List<AppUser> get users => List.unmodifiable(_users);
  List<String> get departments => List.unmodifiable(_departments);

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

  int _activeAdminCount() =>
      _users.where((u) => u.role == UserRole.systemAdmin && u.active).length;

  /// Doğrulama hatası varsa açıklamasını döner; başarılıysa `null`.
  String? validateUser(AppUser user, {String? excludingId}) {
    if (user.name.trim().isEmpty) return 'Ad soyad girin.';
    final email = user.email.trim();
    if (email.isEmpty || !email.contains('@')) {
      return 'Geçerli bir e-posta adresi girin.';
    }
    final existing = userByEmail(email);
    if (existing != null && existing.id != excludingId) {
      return 'Bu e-posta adresiyle kayıtlı bir kullanıcı var.';
    }
    if (user.role.needsDepartment &&
        (user.department == null || !_departments.contains(user.department))) {
      return '${user.role.label} için birim seçin.';
    }
    return null;
  }

  String? addUser(AppUser draft) {
    final error = validateUser(draft);
    if (error != null) return error;
    _users.add(
      AppUser(
        id: 'u-new-${_nextId++}',
        name: draft.name.trim(),
        email: draft.email.trim().toLowerCase(),
        role: draft.role,
        department: draft.role.needsDepartment ? draft.department : null,
        active: draft.active,
      ),
    );
    notifyListeners();
    return null;
  }

  String? updateUser(AppUser updated) {
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index < 0) return 'Kullanıcı bulunamadı.';
    final error = validateUser(updated, excludingId: updated.id);
    if (error != null) return error;
    final previous = _users[index];
    final losesAdmin =
        previous.role == UserRole.systemAdmin &&
        previous.active &&
        (updated.role != UserRole.systemAdmin || !updated.active);
    if (losesAdmin && _activeAdminCount() <= 1) {
      return 'Sistemde en az bir aktif Sistem Yöneticisi kalmalıdır.';
    }
    _users[index] = updated.copyWith(
      name: updated.name.trim(),
      email: updated.email.trim().toLowerCase(),
      clearDepartment: !updated.role.needsDepartment,
    );
    notifyListeners();
    return null;
  }

  String? addDepartment(String name) {
    final value = name.trim();
    if (value.isEmpty) return 'Birim adı girin.';
    if (_departments.any((d) => d.toLowerCase() == value.toLowerCase())) {
      return 'Bu adla bir birim zaten var.';
    }
    _departments.add(value);
    notifyListeners();
    return null;
  }

  /// Bağlı kullanıcısı veya talebi olan birim silinemez (veri bütünlüğü).
  String? removeDepartment(String name, {required bool hasTickets}) {
    if (!_departments.contains(name)) return 'Birim bulunamadı.';
    if (_users.any((u) => u.department == name)) {
      return 'Bu birime bağlı kullanıcılar var; önce onları başka birime taşıyın.';
    }
    if (hasTickets) return 'Bu birime ait talepler var; birim silinemez.';
    _departments.remove(name);
    notifyListeners();
    return null;
  }

  void reset() {
    _users
      ..clear()
      ..addAll(_demoUsers);
    _departments
      ..clear()
      ..addAll(_defaultDepartments);
    _nextId = 1;
    notifyListeners();
  }
}
