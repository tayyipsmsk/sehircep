import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/report.dart';
import 'package:sehircep/models/report_transition.dart';
import 'package:sehircep/models/ticket_activity.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/report_photo_repository.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/report.dart';
export 'package:sehircep/models/report_transition.dart';
export 'package:sehircep/models/ticket_activity.dart';

/// Vatandaşın verdiği tepkiyi gösteren anahtar; `report_supports` belgesinin
/// kimliği de bununla başlar.
typedef Reaction = ({String reportId, ReactionKind kind});

/// Arıza bildirimleri: `reports`, `report_categories`, `report_supports` ve
/// `ticket_activities` koleksiyonları.
abstract class ReportRepository {
  static ReportRepository instance = FirestoreReportRepository();

  /// Kategoriler, [ReportCategory.order] sırasıyla.
  Future<List<ReportCategory>> fetchCategories();

  /// Tüm bildirimler, yeniden eskiye. Harita herkese açıktır.
  Stream<List<Report>> watchAll();

  /// Bir birimin sorumlu olduğu bildirimler, yeniden eskiye.
  Stream<List<Report>> watchDepartment(String departmentId);

  /// Vatandaşın kendi bildirimleri, yeniden eskiye.
  Stream<List<Report>> watchOwned(String ownerId);

  /// Tek bildirim; silinmişse `null`.
  Stream<Report?> watchOne(String id);

  /// Kategorideki çözülmemiş bildirimler (benzer kayıt uyarısı için).
  Future<List<Report>> fetchUnresolved(String categoryId);

  /// Bildirimi fotoğrafıyla birlikte kaydeder ve kimliğini döner.
  Future<String> create(ReportDraft draft, {required String ownerId});

  /// Vatandaşın verdiği destek ve beğeniler.
  Stream<Set<Reaction>> watchReactions(String userId);

  /// Desteği ya da beğeniyi verir veya geri alır; sayaç birlikte değişir.
  Future<void> setReaction(
    Reaction reaction, {
    required String userId,
    required bool on,
  });

  /// Personelin işlem geçmişi, yeniden eskiye. [departmentId] verilirse
  /// yalnızca o birimin işlemleri.
  Stream<List<TicketActivity>> watchActivities({String? departmentId});

  /// Durum değişikliğini uygular.
  Future<void> apply(ReportTransition transition);
}

class FirestoreReportRepository implements ReportRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection('reports');
  CollectionReference<Map<String, dynamic>> get _activities =>
      _db.collection('ticket_activities');

  /// Tek seferde izlenen en fazla kayıt; günlük okuma sınırını korur.
  static const _reportLimit = 500;
  static const _activityLimit = 300;

  static const _saveFailed = 'İşlem kaydedilemedi. Lütfen tekrar deneyin.';
  static const _loadFailed = 'Bilgiler yüklenemedi. Lütfen tekrar deneyin.';

  @override
  Future<List<ReportCategory>> fetchCategories() => guardFirestore(() async {
    final snapshot = await _db.collection('report_categories').get();
    return [for (final doc in snapshot.docs) _category(doc.id, doc.data())]
      ..sort((a, b) => a.order.compareTo(b.order));
  }, fallback: _loadFailed);

  @override
  Stream<List<Report>> watchAll() => _watch(
    _reports.orderBy('createdAt', descending: true).limit(_reportLimit),
  );

  @override
  Stream<List<Report>> watchDepartment(String departmentId) =>
      _watch(_reports.where('departmentId', isEqualTo: departmentId));

  @override
  Stream<List<Report>> watchOwned(String ownerId) =>
      _watch(_reports.where('ownerId', isEqualTo: ownerId));

  Stream<List<Report>> _watch(Query<Map<String, dynamic>> query) => guardStream(
    query.snapshots().map(
      (snapshot) => [
        for (final doc in snapshot.docs) reportFromDocument(doc.id, doc.data()),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    ),
  );

  @override
  Stream<Report?> watchOne(String id) => guardStream(
    _reports.doc(id).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : reportFromDocument(id, data);
    }),
  );

  @override
  Future<List<Report>> fetchUnresolved(String categoryId) => guardFirestore(
    () async {
      final snapshot = await _reports
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return [
        for (final doc in snapshot.docs) reportFromDocument(doc.id, doc.data()),
      ].where((report) => !report.isResolved).toList();
    },
    fallback: _loadFailed,
  );

  @override
  Future<String> create(ReportDraft draft, {required String ownerId}) async {
    final report = _reports.doc();
    final activity = _activities.doc();
    await _transaction((transaction) async {
      final snapshot = await transaction.get(
        _db.collection('report_categories').doc(draft.categoryId),
      );
      final data = snapshot.data();
      if (data == null) return 'Seçtiğiniz kategori artık kullanılmıyor.';
      final category = _category(snapshot.id, data);
      transaction
        ..set(report, {
          'ownerId': ownerId,
          'categoryId': category.id,
          'category': category.name,
          'title': '${category.name} bildirimi',
          'address': draft.address,
          'location': GeoPoint(
            draft.location.latitude,
            draft.location.longitude,
          ),
          'note': draft.note,
          'status': OperationStatus.received.name,
          'departmentId': category.departmentId,
          'supportCount': 0,
          'likeCount': 0,
          'hasPhoto': true,
          'hasAfterPhoto': false,
          'resolutionNote': '',
          'previousReportTitle': draft.previousReportTitle,
          'lastActivityId': activity.id,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'completedAt': null,
        })
        ..set(
          activity,
          _activityData(
            ticketId: report.id,
            type: TicketActivityType.received,
            departmentId: category.departmentId,
            actorId: ownerId,
          ),
        );
      FirestoreReportPhotoRepository.write(
        transaction,
        reportId: report.id,
        kind: ReportPhotoKind.before,
        bytes: draft.photo,
        uploadedBy: ownerId,
      );
      return null;
    });
    return report.id;
  }

  @override
  Stream<Set<Reaction>> watchReactions(String userId) => guardStream(
    _db
        .collection('report_supports')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => {
            for (final doc in snapshot.docs)
              (
                reportId: doc.data()['reportId'] as String,
                kind: ReactionKind.values.byName(doc.data()['kind'] as String),
              ),
          },
        ),
  );

  @override
  Future<void> setReaction(
    Reaction reaction, {
    required String userId,
    required bool on,
  }) => _transaction((transaction) async {
    final (:reportId, :kind) = reaction;
    final ref = _db
        .collection('report_supports')
        .doc('${reportId}_${userId}_${kind.name}');
    // Aynı tepki başka bir telefondan verilmişse sayaç ikinci kez artmaz.
    if ((await transaction.get(ref)).exists == on) return null;
    if (on) {
      transaction.set(ref, {
        'reportId': reportId,
        'userId': userId,
        'kind': kind.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      transaction.delete(ref);
    }
    transaction.update(_reports.doc(reportId), {
      kind == ReactionKind.like ? 'likeCount' : 'supportCount':
          FieldValue.increment(on ? 1 : -1),
    });
    return null;
  });

  @override
  Stream<List<TicketActivity>> watchActivities({String? departmentId}) {
    Query<Map<String, dynamic>> query = _activities;
    if (departmentId != null) {
      query = query.where('departmentId', isEqualTo: departmentId);
    }
    return guardStream(
      query
          .orderBy('createdAt', descending: true)
          .limit(_activityLimit)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs) _activity(doc.id, doc.data()),
            ],
          ),
    );
  }

  @override
  Future<void> apply(ReportTransition change) => _transaction((
    transaction,
  ) async {
    final ref = _reports.doc(change.reportId);
    final data = (await transaction.get(ref)).data();
    if (data == null) return 'Bildirim bulunamadı.';
    final report = reportFromDocument(ref.id, data);
    if (!change.from.contains(report.status)) {
      return 'Talebin durumu bu sırada değişti; güncel durumu kontrol edin.';
    }
    final activity = _activities.doc();
    final departmentId = change.departmentId ?? report.departmentId;
    transaction
      ..update(ref, {
        'status': change.to.name,
        'lastActivityId': activity.id,
        'updatedAt': FieldValue.serverTimestamp(),
        if (change.departmentId != null) 'departmentId': departmentId,
        if (change.afterPhoto != null) 'hasAfterPhoto': true,
        if (change.to == OperationStatus.completed) ...{
          'completedAt': FieldValue.serverTimestamp(),
          'resolutionNote': change.resolutionNote ?? '',
        },
      })
      ..set(
        activity,
        _activityData(
          ticketId: ref.id,
          type: change.type,
          departmentId: departmentId,
          actorId: change.actorId,
          note: change.note,
        ),
      );
    if (change.afterPhoto case final bytes?) {
      FirestoreReportPhotoRepository.write(
        transaction,
        reportId: ref.id,
        kind: ReportPhotoKind.after,
        bytes: bytes,
        uploadedBy: change.actorId,
      );
    }
    if (change.notice case (:final kind, :final title, :final body)) {
      // İşlem kaydıyla aynı kimlik: her işlem en fazla bir bildirim üretir.
      transaction.set(_db.collection('notifications').doc(activity.id), {
        'userId': report.ownerId,
        'kind': kind.name,
        'title': title,
        'body': body,
        'reportId': ref.id,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return null;
  });

  /// [action] kullanıcıya gösterilecek bir engel dönerse hiçbir şey yazılmaz
  /// ve açıklama [AppFailure] olarak fırlatılır. İşlem internet olmadan
  /// kaydedilmiş gibi görünmez; bağlantı yoksa hata verir.
  Future<void> _transaction(
    Future<String?> Function(Transaction transaction) action,
  ) async {
    final problem = await guardFirestore(
      () => _db
          .runTransaction(action, timeout: const Duration(seconds: 20))
          .timeout(const Duration(seconds: 30)),
      fallback: _saveFailed,
    );
    if (problem != null) throw AppFailure(problem);
  }

  static ReportCategory _category(String id, Map<String, dynamic> data) =>
      ReportCategory(
        id: id,
        name: (data['name'] as String?) ?? id,
        description: (data['description'] as String?) ?? '',
        departmentId: (data['departmentId'] as String?) ?? '',
        order: (data['order'] as num?)?.toInt() ?? 0,
      );

  static Map<String, dynamic> _activityData({
    required String ticketId,
    required TicketActivityType type,
    required String departmentId,
    required String actorId,
    String note = '',
  }) => {
    'ticketId': ticketId,
    'type': type.name,
    'departmentId': departmentId,
    'actorId': actorId,
    'note': note,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static TicketActivity _activity(String id, Map<String, dynamic> data) =>
      TicketActivity(
        id: id,
        ticketId: (data['ticketId'] as String?) ?? '',
        type: TicketActivityType.values.firstWhere(
          (type) => type.name == data['type'],
          orElse: () => TicketActivityType.received,
        ),
        departmentId: (data['departmentId'] as String?) ?? '',
        actorId: (data['actorId'] as String?) ?? '',
        note: (data['note'] as String?) ?? '',
        createdAt: dateOf(data['createdAt']) ?? DateTime.now(),
      );
}

/// Sunucu saati henüz yazılmamış belgede `null` olabilir.
DateTime? dateOf(Object? value) => value is Timestamp ? value.toDate() : null;

/// `reports` belgesini uygulama modeline çevirir. Bilinmeyen durum, işlem
/// yapılmamış sayılır.
Report reportFromDocument(String id, Map<String, dynamic> data) {
  final location = data['location'];
  return Report(
    id: id,
    ownerId: (data['ownerId'] as String?) ?? '',
    categoryId: (data['categoryId'] as String?) ?? '',
    category: (data['category'] as String?) ?? '',
    title: (data['title'] as String?) ?? '',
    address: (data['address'] as String?) ?? '',
    location: location is GeoPoint
        ? LatLng(location.latitude, location.longitude)
        : const LatLng(0, 0),
    departmentId: (data['departmentId'] as String?) ?? '',
    note: (data['note'] as String?) ?? '',
    status: OperationStatus.values.firstWhere(
      (status) => status.name == data['status'],
      orElse: () => OperationStatus.received,
    ),
    supportCount: (data['supportCount'] as num?)?.toInt() ?? 0,
    likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
    hasPhoto: data['hasPhoto'] == true,
    hasAfterPhoto: data['hasAfterPhoto'] == true,
    resolutionNote: (data['resolutionNote'] as String?) ?? '',
    previousReportTitle: data['previousReportTitle'] as String?,
    createdAt: dateOf(data['createdAt']) ?? DateTime.now(),
    completedAt: dateOf(data['completedAt']),
  );
}
