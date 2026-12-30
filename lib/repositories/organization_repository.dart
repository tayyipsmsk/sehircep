// P-6.3 – Yetki tablosu, birimler ve roller

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/models/department.dart';
import 'package:sehircep/repositories/user_repository.dart';

export 'package:sehircep/models/department.dart';

/// Kimlik ve yetki verisi: `departments`, `roles` ve Sistem Yöneticisinin
/// yönettiği `users` belgeleri. Güvenlik kuralları yazmayı yalnızca aktif
/// Sistem Yöneticisine izin verir.
abstract class OrganizationRepository {
  static OrganizationRepository instance = FirestoreOrganizationRepository();

  /// Birimler, [Department.order] sırasıyla.
  Future<List<Department>> fetchDepartments();

  Future<void> addDepartment(Department department);

  Future<void> removeDepartment(String id);

  /// `roles` koleksiyonundaki yetki tablosu. Belgesi olmayan rol tabloda yer
  /// almaz; uygulama o rol için varsayılan yetkileri kullanır.
  Future<Map<UserRole, Set<Permission>>> fetchRolePermissions();

  Future<void> saveRolePermissions(UserRole role, Set<Permission> permissions);

  /// Tüm kullanıcılar (yalnızca Sistem Yöneticisi okuyabilir).
  /// [departmentNames] birim kimliğini görünen ada çevirir.
  Future<List<AppUser>> fetchUsers({
    required Map<String, String> departmentNames,
  });

  /// Yeni personelin belgesini yazar; hesap Authentication'da açılmıştır.
  Future<void> createUser(AppUser user, {required String? departmentId});

  /// Ad, rol, birim ve aktiflik değişikliklerini kaydeder.
  Future<void> updateUser(AppUser user, {required String? departmentId});
}

class FirestoreOrganizationRepository implements OrganizationRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<List<Department>> fetchDepartments() => _guard(() async {
    final snapshot = await _db.collection('departments').get();
    final departments = [
      for (final doc in snapshot.docs)
        Department(
          id: doc.id,
          name: (doc.data()['name'] as String?) ?? doc.id,
          order: (doc.data()['order'] as num?)?.toInt() ?? 0,
        ),
    ];
    departments.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
    });
    return departments;
  });

  @override
  Future<void> addDepartment(Department department) => _guard(
    () => _db.collection('departments').doc(department.id).set({
      'name': department.name,
      'order': department.order,
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> removeDepartment(String id) =>
      _guard(() => _db.collection('departments').doc(id).delete());

  @override
  Future<Map<UserRole, Set<Permission>>> fetchRolePermissions() =>
      _guard(() async {
        final snapshot = await _db.collection('roles').get();
        final table = <UserRole, Set<Permission>>{};
        for (final doc in snapshot.docs) {
          final role = UserRole.values.where((r) => r.name == doc.id);
          final names = doc.data()['permissions'];
          if (role.isEmpty || names is! List) continue;
          table[role.first] = {
            for (final p in Permission.values)
              if (names.contains(p.name)) p,
          };
        }
        return table;
      });

  @override
  Future<void> saveRolePermissions(
    UserRole role,
    Set<Permission> permissions,
  ) => _guard(
    () => _db.collection('roles').doc(role.name).set({
      'permissions': [
        for (final p in Permission.values)
          if (permissions.contains(p)) p.name,
      ],
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<List<AppUser>> fetchUsers({
    required Map<String, String> departmentNames,
  }) => _guard(() async {
    final snapshot = await _db.collection('users').get();
    final users = [
      for (final doc in snapshot.docs)
        FirestoreUserRepository.fromDocument(
          doc.id,
          doc.data(),
          departmentNames: departmentNames,
        ).user,
    ];
    users.sort((a, b) => a.name.compareTo(b.name));
    return users;
  });

  @override
  Future<void> createUser(AppUser user, {required String? departmentId}) =>
      _guard(
        () => _db.collection('users').doc(user.id).set({
          'name': user.name,
          'email': user.email,
          'role': user.role.name,
          'departmentId': departmentId,
          'active': user.active,
          'phone': '',
          'district': '',
          'notificationPrefs': FirestoreUserRepository.defaultPrefsMap,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> updateUser(AppUser user, {required String? departmentId}) =>
      _guard(
        () => _db.collection('users').doc(user.id).update({
          'name': user.name,
          'role': user.role.name,
          'departmentId': departmentId,
          'active': user.active,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw AppFailure(switch (error.code) {
        'permission-denied' => 'Bu işlem için yetkiniz yok.',
        'unavailable' => 'Sunucuya ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
        _ => 'İşlem kaydedilemedi. Lütfen tekrar deneyin.',
      });
    }
  }
}
