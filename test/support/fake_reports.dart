// P-20.1 – Test altyapısı

import 'dart:async';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/repositories/notification_repository.dart';
import 'package:sehircep/repositories/report_photo_repository.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/services/directions_service.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/services/photo_service.dart';

/// Testlerde kullanılan küçük, geçerli bir JPEG.
final testPhoto = img.encodeJpg(img.Image(width: 8, height: 8));

/// Değişince dinleyenlere haber veren, bellekteki veri. Firestore gibi önce
/// son değeri, sonra her değişikliği gönderir.
class LiveSource {
  final _listeners = <void Function()>{};

  void changed() {
    for (final notify in [..._listeners]) {
      notify();
    }
  }

  Stream<T> watch<T>(T Function() read, {AppFailure? Function()? failure}) =>
      Stream.multi((controller) {
        if (failure?.call() case final problem?) {
          controller.addError(problem);
          return;
        }
        controller.add(read());
        void send() => controller.addSync(read());
        _listeners.add(send);
        controller.onCancel = () => _listeners.remove(send);
      });
}

/// `reports`, `report_categories`, `report_supports` ve `ticket_activities`
/// koleksiyonlarının bellekteki karşılığı.
class FakeReportRepository implements ReportRepository {
  final _live = LiveSource();
  final reports = <Report>[];
  final activities = <TicketActivity>[];
  final reactions = <(String, Reaction)>{};
  final notifications = FakeNotificationRepository();
  final photos = FakeReportPhotoRepository();
  int _nextId = 0;

  /// Bir sonraki yazma işleminde bu hatayı fırlatır.
  AppFailure? failNext;

  /// Doluyken canlı izlemeler bu hatayı verir (bağlantı sorunu denemeleri).
  AppFailure? streamFailure;

  static const categories = [
    ReportCategory(
      id: 'yol-kaldirim',
      name: 'Yol & Kaldırım',
      description: 'Çukur, kırık kaldırım',
      departmentId: 'fen-isleri',
      order: 1,
    ),
    ReportCategory(
      id: 'aydinlatma',
      name: 'Aydınlatma',
      description: 'Yanmayan sokak lambası',
      departmentId: 'elektrik-aydinlatma',
      order: 2,
    ),
    ReportCategory(
      id: 'cop-temizlik',
      name: 'Çöp & Temizlik',
      description: 'Taşan konteyner',
      departmentId: 'temizlik-isleri',
      order: 3,
    ),
    ReportCategory(
      id: 'su-kanal',
      name: 'Su & Kanal',
      description: 'Su kaçağı, tıkalı rögar',
      departmentId: 'su-kanalizasyon',
      order: 4,
    ),
    ReportCategory(
      id: 'park-bahce',
      name: 'Park & Bahçe',
      description: 'Kırık bank, ağaç bakımı',
      departmentId: 'park-bahceler',
      order: 5,
    ),
    ReportCategory(
      id: 'sokak-hayvani',
      name: 'Sokak Hayvanı',
      description: 'Yaralı veya hasta hayvan',
      departmentId: 'veteriner-isleri',
      order: 6,
    ),
  ];

  /// Beş hazır bildirim: biri atanmış, biri yeni, üçü sahada.
  void reset() {
    reports.clear();
    activities.clear();
    reactions.clear();
    notifications.reset();
    photos.saved.clear();
    failNext = null;
    streamFailure = null;
    _nextId = 0;
    void add(
      String id,
      int category,
      String title,
      String address,
      String note,
      OperationStatus status,
      int hour, {
      int supports = 0,
    }) {
      final north = reports.length * .003;
      seed(
        Report(
          id: id,
          ownerId: 'baska-vatandas',
          categoryId: categories[category].id,
          category: categories[category].name,
          title: title,
          address: address,
          location: LatLng(
            AppBrand.mapCenter.latitude + north,
            AppBrand.mapCenter.longitude,
          ),
          departmentId: categories[category].departmentId,
          createdAt: DateTime(2026, 1, 1, hour),
          note: note,
          status: status,
          supportCount: supports,
        ),
      );
    }

    add(
      'demo-infrastructure-1',
      1,
      'Sokak lambası çalışmıyor',
      'Papatya Mahallesi, Lale Sokak',
      'Sokak lambası yanmıyor.',
      OperationStatus.assigned,
      10,
    );
    add(
      'demo-infrastructure-2',
      0,
      'Kırık kaldırım taşı',
      'Papatya Mahallesi, Gül Caddesi',
      'Kaldırım taşları hasarlı.',
      OperationStatus.received,
      9,
      supports: 9,
    );
    add(
      'demo-drain',
      3,
      'Yağmur ızgarası temizliği',
      'Çınar Mahallesi, Dere Sokak',
      'Yağmurdan sonra ızgara önünde su birikiyor.',
      OperationStatus.inProgress,
      7,
    );
    add(
      'demo-pavement',
      0,
      'Kaldırım onarımı',
      'Güneş Mahallesi, Okul Caddesi',
      'Okul girişindeki birkaç kaldırım taşı yerinden çıkmış.',
      OperationStatus.inProgress,
      6,
    );
    add(
      'demo-park',
      4,
      'Parkta dal budama',
      'Bahar Mahallesi, Çamlık Parkı',
      'Alçalan dallar parkın yürüyüş yolunu kapatıyor.',
      OperationStatus.inProgress,
      5,
    );
  }

  /// Hazır bir bildirim ve durumuna kadarki işlem kayıtları.
  void seed(Report report) {
    reports.add(report);
    final steps = switch (report.status) {
      OperationStatus.received || OperationStatus.cancelled => 1,
      OperationStatus.assigned => 2,
      OperationStatus.inProgress => 3,
      OperationStatus.awaitingApproval => 4,
      OperationStatus.completed => 5,
    };
    for (final (index, type) in TicketActivityType.values.take(steps).indexed) {
      _log(
        report,
        type,
        actorId: 'hazir',
        time: report.createdAt.add(Duration(minutes: index)),
        note: type == TicketActivityType.submitted ? 'Çalışma bitti.' : '',
      );
    }
    _live.changed();
  }

  void _log(
    Report report,
    TicketActivityType type, {
    required String actorId,
    required DateTime time,
    String note = '',
  }) => activities.add(
    TicketActivity(
      id: 'islem-${activities.length}',
      ticketId: report.id,
      type: type,
      departmentId: report.departmentId,
      actorId: actorId,
      createdAt: time,
      note: note,
    ),
  );

  Report byId(String id) => reports.firstWhere((r) => r.id == id);

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  List<Report> _where(bool Function(Report) test) =>
      reports.where(test).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<List<ReportCategory>> fetchCategories() async {
    _maybeFail();
    return categories;
  }

  @override
  Stream<List<Report>> watchAll() => _live.watch(
    () => _where((r) => !r.isCancelled),
    failure: () => streamFailure,
  );

  @override
  Stream<List<Report>> watchDepartment(String departmentId) => _live.watch(
    () => _where((r) => r.departmentId == departmentId && !r.isCancelled),
    failure: () => streamFailure,
  );

  @override
  Stream<List<Report>> watchOwned(String ownerId) => _live.watch(
    () => _where((r) => r.ownerId == ownerId),
    failure: () => streamFailure,
  );

  @override
  Stream<Report?> watchOne(String id) => _live.watch(
    () => _where((r) => r.id == id).firstOrNull,
    failure: () => streamFailure,
  );

  @override
  Future<List<Report>> fetchUnresolved(String categoryId) async => _where(
    (r) => r.categoryId == categoryId && !r.isResolved && !r.isCancelled,
  );

  @override
  Future<String> create(ReportDraft draft, {required String ownerId}) async {
    _maybeFail();
    final category = categories.firstWhere((c) => c.id == draft.categoryId);
    final report = Report(
      id: 'yeni-${_nextId++}',
      ownerId: ownerId,
      categoryId: category.id,
      category: category.name,
      title: '${category.name} bildirimi',
      address: draft.address,
      location: draft.location,
      departmentId: category.departmentId,
      createdAt: DateTime.now(),
      note: draft.note,
      hasPhoto: true,
      previousReportTitle: draft.previousReportTitle,
    );
    photos.saved[(report.id, ReportPhotoKind.before)] = draft.photo;
    reports.add(report);
    _log(
      report,
      TicketActivityType.received,
      actorId: ownerId,
      time: report.createdAt,
    );
    _live.changed();
    return report.id;
  }

  @override
  Stream<Set<Reaction>> watchReactions(String userId) => _live.watch(
    () => {
      for (final (owner, reaction) in reactions)
        if (owner == userId) reaction,
    },
  );

  @override
  Future<void> setReaction(
    Reaction reaction, {
    required String userId,
    required bool on,
  }) async {
    _maybeFail();
    final key = (userId, reaction);
    if (reactions.contains(key) == on) return;
    on ? reactions.add(key) : reactions.remove(key);
    final report = byId(reaction.reportId);
    final by = on ? 1 : -1;
    _replace(
      report,
      supportCount: reaction.kind == ReactionKind.support
          ? report.supportCount + by
          : null,
      likeCount: reaction.kind == ReactionKind.like
          ? report.likeCount + by
          : null,
    );
    _live.changed();
  }

  @override
  Stream<List<TicketActivity>> watchActivities({String? departmentId}) =>
      _live.watch(
        () => [
          for (final activity in activities.reversed)
            if (departmentId == null || activity.departmentId == departmentId)
              activity,
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        failure: () => streamFailure,
      );

  @override
  Future<void> apply(ReportTransition change) async {
    _maybeFail();
    final current = byId(change.reportId);
    if (!change.from.contains(current.status)) {
      throw const AppFailure(
        'Talebin durumu bu sırada değişti; güncel durumu kontrol edin.',
      );
    }
    final completed = change.to == OperationStatus.completed;
    final next = _replace(
      current,
      status: change.to,
      departmentId: change.departmentId,
      hasAfterPhoto: change.afterPhoto == null ? null : true,
      resolutionNote: change.resolutionNote,
      completedAt: completed ? DateTime.now() : null,
    );
    if (change.afterPhoto case final bytes?) {
      photos.saved[(next.id, ReportPhotoKind.after)] = bytes;
    }
    _log(
      next,
      change.type,
      actorId: change.actorId,
      time: DateTime.now(),
      note: change.note,
    );
    if (change.notice case (:final kind, :final title, :final body)) {
      notifications.send(
        next.ownerId,
        AppNotification(
          id: 'bildirim-${activities.length}',
          kind: kind,
          title: title,
          body: body,
          createdAt: DateTime.now(),
          reportId: next.id,
        ),
      );
    }
    _live.changed();
  }

  Report _replace(
    Report report, {
    OperationStatus? status,
    String? departmentId,
    int? supportCount,
    int? likeCount,
    bool? hasAfterPhoto,
    String? resolutionNote,
    DateTime? completedAt,
  }) {
    final next = Report(
      id: report.id,
      ownerId: report.ownerId,
      categoryId: report.categoryId,
      category: report.category,
      title: report.title,
      address: report.address,
      location: report.location,
      departmentId: departmentId ?? report.departmentId,
      createdAt: report.createdAt,
      note: report.note,
      status: status ?? report.status,
      supportCount: supportCount ?? report.supportCount,
      likeCount: likeCount ?? report.likeCount,
      hasPhoto: report.hasPhoto,
      hasAfterPhoto: hasAfterPhoto ?? report.hasAfterPhoto,
      resolutionNote: resolutionNote ?? report.resolutionNote,
      previousReportTitle: report.previousReportTitle,
      completedAt: completedAt ?? report.completedAt,
    );
    reports[reports.indexOf(report)] = next;
    return next;
  }
}

class FakeReportPhotoRepository implements ReportPhotoRepository {
  final saved = <(String, ReportPhotoKind), Uint8List>{};

  @override
  Future<Uint8List?> fetch(String reportId, ReportPhotoKind kind) async =>
      saved[(reportId, kind)];
}

class FakeNotificationRepository implements NotificationRepository {
  final _live = LiveSource();
  final sent = <(String, AppNotification)>[];

  void reset() => sent.clear();

  void send(String userId, AppNotification notification) {
    sent.add((userId, notification));
    _live.changed();
  }

  @override
  Stream<List<AppNotification>> watch(String userId) => _live.watch(
    () => [
      for (final (owner, item) in sent)
        if (owner == userId) item,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
  );

  @override
  Future<void> markRead(Iterable<String> ids) async {
    for (final (index, (owner, item)) in [...sent.indexed]) {
      if (!ids.contains(item.id)) continue;
      sent[index] = (
        owner,
        AppNotification(
          id: item.id,
          kind: item.kind,
          title: item.title,
          body: item.body,
          createdAt: item.createdAt,
          reportId: item.reportId,
          read: true,
        ),
      );
    }
    _live.changed();
  }
}

class FakeLocationService implements LocationService {
  /// Telefonun konumu; hazır bildirimlerin uzağındadır.
  static const phone = LatLng(39.95, 32.8541);

  LatLng point = phone;
  String? address;
  LocationFailure? failure;
  bool allowed = false;
  int settingsOpened = 0;

  void reset() {
    point = phone;
    address = 'Atatürk Caddesi No: 28, Çankaya';
    failure = null;
    allowed = false;
    settingsOpened = 0;
  }

  @override
  Future<LatLng> current() async {
    if (failure case final problem?) throw problem;
    return point;
  }

  @override
  Future<LatLng?> currentIfAllowed() async => allowed ? point : null;

  @override
  Future<String?> addressOf(LatLng point) async => address;

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class FakePhotoService implements PhotoService {
  Uint8List? photo;
  AppFailure? failure;
  final picked = <PhotoSource>[];
  final crops = <PhotoCrop>[];

  void reset() {
    photo = testPhoto;
    failure = null;
    hasCamera = true;
    picked.clear();
    crops.clear();
  }

  @override
  bool hasCamera = true;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    picked.add(source);
    if (failure case final problem?) throw problem;
    return photo;
  }

  @override
  Future<Uint8List> crop(PhotoCrop crop) async {
    crops.add(crop);
    return crop.photo;
  }
}

class FakeDirectionsService implements DirectionsService {
  final opened = <LatLng>[];
  final pages = <Uri>[];
  bool works = true;

  void reset() {
    opened.clear();
    pages.clear();
    works = true;
  }

  @override
  Future<bool> openTo(LatLng destination) async {
    opened.add(destination);
    return works;
  }

  @override
  Future<bool> openPage(Uri page) async {
    pages.add(page);
    return works;
  }
}
