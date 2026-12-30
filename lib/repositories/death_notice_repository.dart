// P-14.1 – Depolar

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/models/death_notice.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/death_notice.dart';

/// Vefat bildirimleri (`death_notices`) ve onlardan kaydedilen mezar yerleri
/// (`graves`). Bildirim, gönderildiği anda herkese açık cenaze duyurusudur;
/// programını ve mezar yerini yalnızca bildiren vatandaş ekler. Yanlış ya da
/// uygunsuz duyuruyu Sistem Yöneticisi de kaldırabilir.
abstract class DeathNoticeRepository {
  static DeathNoticeRepository instance = FirestoreDeathNoticeRepository();

  /// [since] sonrasındaki duyurular: töreni, programı belli değilse
  /// bildirildiği gün sayılır.
  Stream<List<DeathNotice>> watchRecent({required DateTime since});

  /// Vatandaşın kendi bildirimleri, yeniden eskiye.
  Stream<List<DeathNotice>> watchOwned(String ownerId);

  /// Tek bildirim; kaldırılmışsa `null`.
  Stream<DeathNotice?> watchOne(String id);

  /// Bildirimi duyuru olarak yayımlar ve kimliğini döner.
  Future<String> create(DeathNoticeDraft draft, {required String ownerId});

  /// Cenaze programını ekler ya da değiştirir; duyuru da yenilenir. Mezar yeri
  /// kaydedildikten sonra yapılamaz.
  Future<void> savePlan(
    String id,
    FuneralPlan plan, {
    required String condolence,
  });

  /// Mezarın haritadaki yerini kaydeder ya da düzeltir; kayıt "Mezar Yeri
  /// Bul" ekranında adla aranabilir.
  Future<void> saveGrave(String id, LatLng location);

  /// Duyuruyu ve varsa mezar kaydını kaldırır.
  Future<void> remove(String id);
}

class FirestoreDeathNoticeRepository implements DeathNoticeRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notices =>
      _db.collection('death_notices');
  CollectionReference<Map<String, dynamic>> get _graves =>
      _db.collection('graves');

  /// Tek seferde izlenen en fazla kayıt; günlük okuma sınırını korur.
  static const _limit = 100;
  static const _missing = 'Bildirim bulunamadı.';

  @override
  Stream<List<DeathNotice>> watchRecent({required DateTime since}) => _watch(
    _notices
        .where('listedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .orderBy('listedAt', descending: true),
  );

  @override
  Stream<List<DeathNotice>> watchOwned(String ownerId) =>
      _watch(_notices.where('ownerId', isEqualTo: ownerId));

  Stream<List<DeathNotice>> _watch(Query<Map<String, dynamic>> query) =>
      guardStream(
        query
            .limit(_limit)
            .snapshots()
            .map(
              (snapshot) =>
                  [for (final doc in snapshot.docs) _notice(doc.id, doc.data())]
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
            ),
      );

  @override
  Stream<DeathNotice?> watchOne(String id) => guardStream(
    _notices.doc(id).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : _notice(id, data);
    }),
  );

  @override
  Future<String> create(
    DeathNoticeDraft draft, {
    required String ownerId,
  }) async {
    final ref = _notices.doc();
    await runWrite((transaction) async {
      transaction.set(ref, {
        'ownerId': ownerId,
        'name': draft.name,
        ..._planFields(draft.plan, createdAt: FieldValue.serverTimestamp()),
        'condolence': draft.condolence,
        'graveLocation': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return null;
    });
    return ref.id;
  }

  @override
  Future<void> savePlan(
    String id,
    FuneralPlan plan, {
    required String condolence,
  }) => runWrite((transaction) async {
    final ref = _notices.doc(id);
    final data = (await transaction.get(ref)).data();
    if (data == null) return _missing;
    if (data['graveLocation'] != null) {
      return 'Mezar yeri kaydedilen cenazenin programı değiştirilemez.';
    }
    transaction.update(ref, {
      ..._planFields(plan, createdAt: data['createdAt']),
      'condolence': condolence,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return null;
  });

  @override
  Future<void> saveGrave(String id, LatLng location) =>
      runWrite((transaction) async {
        final ref = _notices.doc(id);
        final data = (await transaction.get(ref)).data();
        if (data == null) return _missing;
        final notice = _notice(id, data);
        final plan = notice.plan;
        if (plan == null) return 'Önce cenaze programını ekleyin.';
        if (!notice.canSaveGrave(DateTime.now())) {
          return 'Mezar yeri cenaze gününden önce kaydedilemez.';
        }
        if (!plan.cemetery.contains(location)) {
          return 'Seçtiğiniz yer ${plan.cemetery.name} dışında görünüyor.';
        }
        // Mezar kaydı bildirimin kimliğini taşır.
        transaction
          ..update(ref, {
            'graveLocation': geoPointOf(location),
            'updatedAt': FieldValue.serverTimestamp(),
          })
          ..set(_graves.doc(id), {
            'name': notice.name,
            'cemeteryId': plan.cemetery.id,
            'cemetery': plan.cemetery.name,
            'location': geoPointOf(location),
            'burialDate': Timestamp.fromDate(plan.at),
            'searchKeys': searchPrefixes(notice.name),
          });
        return null;
      });

  @override
  Future<void> remove(String id) => runWrite((transaction) async {
    final ref = _notices.doc(id);
    final data = (await transaction.get(ref)).data();
    if (data == null) return null;
    transaction.delete(ref);
    if (data['graveLocation'] != null) transaction.delete(_graves.doc(id));
    return null;
  });

  /// `listedAt`, duyurunun listelendiği tarihtir: tören saati, program belli
  /// değilse [createdAt]. Mezarlığın adı ve yeri de yazılır; okurken ayrıca
  /// sorgu gerekmez.
  static Map<String, Object?> _planFields(
    FuneralPlan? plan, {
    required Object? createdAt,
  }) => {
    'ceremonyAt': plan == null ? null : Timestamp.fromDate(plan.at),
    'prayer': plan?.prayer ?? '',
    'mosque': plan?.mosque ?? '',
    'cemeteryId': plan?.cemetery.id,
    'cemetery': plan?.cemetery.name ?? '',
    'cemeteryLocation': plan == null
        ? null
        : geoPointOf(plan.cemetery.location),
    'listedAt': plan == null ? createdAt : Timestamp.fromDate(plan.at),
  };

  static DeathNotice _notice(String id, Map<String, dynamic> data) {
    final ceremonyAt = dateOf(data['ceremonyAt']);
    final cemeteryId = data['cemeteryId'] as String?;
    return DeathNotice(
      id: id,
      ownerId: (data['ownerId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      condolence: (data['condolence'] as String?) ?? '',
      plan: ceremonyAt == null || cemeteryId == null
          ? null
          : FuneralPlan(
              at: ceremonyAt,
              prayer: (data['prayer'] as String?) ?? '',
              mosque: (data['mosque'] as String?) ?? '',
              cemetery: Cemetery(
                id: cemeteryId,
                name: (data['cemetery'] as String?) ?? '',
                location: pointOf(data['cemeteryLocation']),
              ),
            ),
      graveLocation: data['graveLocation'] == null
          ? null
          : pointOf(data['graveLocation']),
      createdAt: dateOf(data['createdAt']) ?? DateTime.now(),
    );
  }
}
