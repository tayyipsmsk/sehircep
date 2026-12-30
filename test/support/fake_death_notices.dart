// P-20.1 – Test altyapısı

import 'dart:ui';

import 'package:sehircep/repositories/cemetery_repository.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/services/phone_service.dart';
import 'package:sehircep/services/share_service.dart';

import 'fake_reports.dart';

const testCemeteries = [
  Cemetery(
    id: 'cebeci-asri',
    name: 'Cebeci Asri Mezarlığı',
    address: 'Altındağ',
    location: LatLng(39.94925, 32.88958),
  ),
  Cemetery(
    id: 'karsiyaka',
    name: 'Karşıyaka Mezarlığı',
    address: 'Yenimahalle',
    location: LatLng(39.99979, 32.78905),
  ),
];

/// Bugünden [day] gün sonra öğle namazı, Karşıyaka Mezarlığı.
FuneralPlan testFuneralPlan({String mosque = 'Merkez Camii', int day = 1}) {
  final now = DateTime.now();
  return FuneralPlan(
    at: DateTime(now.year, now.month, now.day + day, 13),
    prayer: 'Öğle',
    mosque: mosque,
    cemetery: testCemeteries[1],
  );
}

/// `death_notices` koleksiyonunun bellekteki karşılığı. Mezar kayıtları
/// [FakeCemeteryRepository] ile ortaktır.
class FakeDeathNoticeRepository implements DeathNoticeRepository {
  FakeDeathNoticeRepository(this._cemeteries);

  final FakeCemeteryRepository _cemeteries;
  final _live = LiveSource();
  final notices = <DeathNotice>[];

  /// Bir sonraki yazma işleminde bu hatayı fırlatır.
  AppFailure? failNext;

  /// Doluyken canlı izlemeler bu hatayı verir (bağlantı sorunu denemeleri).
  AppFailure? streamFailure;

  void reset() {
    notices.clear();
    failNext = null;
    streamFailure = null;
  }

  /// Hazır duyuru; [day] verilmezse programı belli değildir.
  DeathNotice seed(
    String name, {
    int? day,
    String ownerId = 'baska-vatandas',
    String condolence = '',
    LatLng? graveLocation,
    DateTime? createdAt,
  }) {
    final notice = DeathNotice(
      id: name,
      ownerId: ownerId,
      name: name,
      plan: day == null ? null : testFuneralPlan(day: day),
      condolence: condolence,
      graveLocation: graveLocation,
      createdAt: createdAt ?? DateTime.now(),
    );
    notices.add(notice);
    _live.changed();
    return notice;
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  Stream<T> _watch<T>(T Function() read) =>
      _live.watch(read, failure: () => streamFailure);

  List<DeathNotice> _where(bool Function(DeathNotice) test) =>
      notices.where(test).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<DeathNotice>> watchRecent({required DateTime since}) =>
      _watch(() => _where((n) => !(n.plan?.at ?? n.createdAt).isBefore(since)));

  @override
  Stream<List<DeathNotice>> watchOwned(String ownerId) =>
      _watch(() => _where((n) => n.ownerId == ownerId));

  @override
  Stream<DeathNotice?> watchOne(String id) =>
      _watch(() => _where((n) => n.id == id).firstOrNull);

  @override
  Future<String> create(
    DeathNoticeDraft draft, {
    required String ownerId,
  }) async {
    _maybeFail();
    final id = 'duyuru-${notices.length}';
    notices.add(
      DeathNotice(
        id: id,
        ownerId: ownerId,
        name: draft.name,
        plan: draft.plan,
        condolence: draft.condolence,
        createdAt: DateTime.now(),
      ),
    );
    _live.changed();
    return id;
  }

  void _update(
    String id, {
    FuneralPlan? plan,
    String? condolence,
    LatLng? graveLocation,
  }) {
    _maybeFail();
    final index = notices.indexWhere((n) => n.id == id);
    final old = notices[index];
    notices[index] = DeathNotice(
      id: id,
      ownerId: old.ownerId,
      name: old.name,
      plan: plan ?? old.plan,
      condolence: condolence ?? old.condolence,
      graveLocation: graveLocation ?? old.graveLocation,
      createdAt: old.createdAt,
    );
    _live.changed();
  }

  @override
  Future<void> savePlan(
    String id,
    FuneralPlan plan, {
    required String condolence,
  }) async => _update(id, plan: plan, condolence: condolence);

  @override
  Future<void> saveGrave(String id, LatLng location) async {
    _update(id, graveLocation: location);
    final notice = notices.firstWhere((n) => n.id == id);
    final plan = notice.plan!;
    _cemeteries.graves
      ..removeWhere((grave) => grave.id == id)
      ..add(
        Grave(
          id: id,
          name: notice.name,
          cemeteryId: plan.cemetery.id,
          cemetery: plan.cemetery.name,
          burialDate: plan.at,
          location: location,
        ),
      );
  }

  @override
  Future<void> remove(String id) async {
    _maybeFail();
    notices.removeWhere((n) => n.id == id);
    _cemeteries.graves.removeWhere((grave) => grave.id == id);
    _live.changed();
  }
}

/// `cemeteries` ve `graves` koleksiyonlarının bellekteki karşılığı.
class FakeCemeteryRepository implements CemeteryRepository {
  AppFailure? failure;
  final searches = <String>[];
  final graves = <Grave>[];

  static Grave _grave(String id, String name, Cemetery cemetery) => Grave(
    id: id,
    name: name,
    cemeteryId: cemetery.id,
    cemetery: cemetery.name,
    burialDate: DateTime(2019, 3, 14),
    location: cemetery.location,
  );

  void reset() {
    failure = null;
    searches.clear();
    graves
      ..clear()
      ..addAll([
        _grave('1', 'Ahmet Örnek', testCemeteries[0]),
        _grave('2', 'Mehmet Ali Örnek', testCemeteries[1]),
        _grave('3', 'İsmail Örnek', testCemeteries[0]),
        _grave('4', 'Fatma Örnek', testCemeteries[1]),
      ]);
  }

  @override
  Future<List<Cemetery>> fetchCemeteries() async {
    if (failure case final problem?) throw problem;
    return testCemeteries;
  }

  @override
  Future<List<Grave>> searchGraves(String query, {String? cemeteryId}) async {
    searches.add(query);
    if (failure case final problem?) throw problem;
    final words = graveSearchWords(query);
    return [
      for (final grave in graves)
        if ((cemeteryId == null || grave.cemeteryId == cemeteryId) &&
            graveNameMatches(grave.name, words))
          grave,
    ];
  }
}

class FakePhoneService implements PhoneService {
  final dialed = <String>[];
  bool works = true;

  void reset() {
    dialed.clear();
    works = true;
  }

  @override
  Future<bool> dial(String number) async {
    dialed.add(number);
    return works;
  }
}

class FakeShareService implements ShareService {
  final shared = <String>[];
  bool works = true;

  void reset() {
    shared.clear();
    works = true;
  }

  @override
  Future<bool> shareText(String text, {String? subject, Rect? origin}) async {
    shared.add(text);
    return works;
  }
}
