import 'package:flutter/foundation.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/models/funeral_request.dart';
import 'package:sehircep/models/operation_ticket.dart';
import 'package:sehircep/providers/funeral_requests_store.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

export 'package:sehircep/models/operation_ticket.dart';

/// Oturumda tutulan cenaze talebinin süreç bilgisi.
class _FuneralProgress {
  OperationStatus status = OperationStatus.received;
  String team = '';
  String staffNote = '';
  String managerNote = '';
}

/// Personel panellerinin ortak talep havuzu.
///
/// Arıza bildirimleri ve işlem geçmişi Firestore'dan canlı izlenir; durum
/// değişiklikleri oraya yazılır ve vatandaşa bildirim olarak gider. Cenaze
/// talepleri Firestore'a taşınana kadar yalnızca oturumda tutulur.
class OperationsStore extends ChangeNotifier {
  OperationsStore._() {
    funeralRequests.addListener(_refresh);
    OrganizationStore.instance.addListener(_refresh);
    _refresh();
  }

  static final OperationsStore instance = OperationsStore._();

  LiveData<List<Report>>? _reports;
  LiveData<List<TicketActivity>>? _history;

  final Map<String, _FuneralProgress> _funeralProgress = {};
  final List<OperationActivity> _funeralActivities = [];

  List<OperationTicket> _tickets = const [];
  List<OperationActivity> _activities = const [];

  /// Bildirimler ilk kez yükleniyor.
  bool get loading => _reports?.loading ?? false;

  /// Bildirimler ya da işlem geçmişi okunamadıysa açıklaması.
  String? get error => _reports?.error ?? _history?.error;

  /// Hatadan sonra yeniden bağlanır.
  void retry() {
    if (_reports?.error != null) _reports!.retry();
    if (_history?.error != null) _history!.retry();
  }

  /// Oturum açan personelin görebildiği bildirimleri izlemeye başlar: tüm
  /// talepleri görme yetkisi olan herkesi, diğerleri kendi birimini izler.
  void connect(AppUser user) {
    _close();
    final departmentId = OrganizationStore.instance.departmentIdOf(
      user.department,
    );
    final all = user.can(Permission.viewAllTickets);
    final own =
        departmentId != null &&
        (user.can(Permission.viewDepartmentTickets) ||
            user.can(Permission.viewTeamTasks));
    if (all || own) {
      _reports = LiveData(
        () => all
            ? ReportRepository.instance.watchAll()
            : ReportRepository.instance.watchDepartment(departmentId!),
      )..addListener(_refresh);
      _history = LiveData(
        () => ReportRepository.instance.watchActivities(
          departmentId: all ? null : departmentId,
        ),
      )..addListener(_refresh);
    }
    _refresh();
  }

  /// Oturum kapanınca izlemeyi bitirir.
  void disconnect() {
    _close();
    _refresh();
  }

  void _close() {
    _reports?.dispose();
    _history?.dispose();
    _reports = null;
    _history = null;
  }

  /// Bildirimler, vatandaşların cenaze talepleri ve örnek cenaze talebi.
  List<OperationTicket> get tickets => _tickets;

  /// Son işlemler, yeniden eskiye.
  List<OperationActivity> get activities => _activities;

  /// Kullanıcının görebildiği talepler.
  List<OperationTicket> ticketsFor(AppUser user) =>
      _tickets.where((t) => canViewTicket(user, t)).toList(growable: false);

  /// Silinmiş kayıtlar için `null` döner.
  OperationTicket? ticketById(String id) {
    for (final ticket in _tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  /// Kaynaklardan biri değişince görünümleri yeniden kurar.
  void _refresh() {
    final history = _history?.value ?? const <TicketActivity>[];
    final staffNotes = <String, String>{};
    final managerNotes = <String, String>{};
    // Geçmiş yeniden eskiye geldiğinden ilk görülen not en günceldir.
    for (final activity in history) {
      if (activity.type == TicketActivityType.submitted) {
        staffNotes.putIfAbsent(activity.ticketId, () => activity.note);
      } else if (activity.type == TicketActivityType.returned) {
        managerNotes.putIfAbsent(activity.ticketId, () => activity.note);
      }
    }
    final funerals = [
      for (final request in funeralRequests.value) _funeralTicket(request),
      _funeralTicket(_sampleFuneral, isSample: true),
    ];
    _tickets = List.unmodifiable([
      for (final report in _reports?.value ?? const <Report>[])
        _reportTicket(
          report,
          staffNote: staffNotes[report.id] ?? '',
          managerNote: managerNotes[report.id] ?? '',
        ),
      ...funerals,
    ]);
    _activities = List.unmodifiable(
      [
        for (final activity in history)
          OperationActivity(
            ticketId: activity.ticketId,
            label: _labelOf(activity),
            time: activity.createdAt,
            isSample: false,
          ),
        for (final ticket in funerals)
          OperationActivity(
            ticketId: ticket.id,
            label: 'Cenaze talebi alındı',
            time: ticket.createdAt,
            isSample: ticket.isSample,
          ),
        ..._funeralActivities,
      ]..sort((a, b) => b.time.compareTo(a.time)),
    );
    notifyListeners();
  }

  static String _departmentName(String id) =>
      OrganizationStore.instance.departmentNames[id] ?? '';

  static String _assignedLabel(String team) => 'Ekibe atandı: $team';

  static String _labelOf(TicketActivity activity) => switch (activity.type) {
    TicketActivityType.received => 'Bildirim alındı',
    TicketActivityType.assigned => _assignedLabel(
      _departmentName(activity.departmentId),
    ),
    TicketActivityType.started => 'Saha çalışması başlatıldı',
    TicketActivityType.submitted => 'Yönetici onayına gönderildi',
    TicketActivityType.approved => 'Tamamlanma onaylandı',
    TicketActivityType.returned => 'Ekibe geri gönderildi',
  };

  static OperationTicket _reportTicket(
    Report report, {
    required String staffNote,
    required String managerNote,
  }) {
    final department = _departmentName(report.departmentId);
    return OperationTicket(
      id: report.id,
      kind: OperationKind.infrastructure,
      title: report.title,
      category: report.category,
      address: report.address,
      description: report.note,
      createdAt: report.createdAt,
      services: const [],
      contactName: '',
      contactPhone: '',
      isSample: false,
      status: report.status,
      assignedTeam: report.status == OperationStatus.received ? '' : department,
      staffNote: staffNote,
      managerNote: managerNote,
      locationType: '',
      tentAddress: '',
      tentDetails: '',
      deceasedName: '',
      relationship: '',
      previousReportTitle: report.previousReportTitle,
      department: department,
      location: report.location,
      hasPhoto: report.hasPhoto,
      hasAfterPhoto: report.hasAfterPhoto,
    );
  }

  static final _sampleFuneral = FuneralRequest(
    id: 'demo-funeral-1',
    ownerId: '',
    deceasedName: 'Örnek kişi',
    relationship: '',
    locationType: 'Örnek konum',
    locationAddress: 'Örnek adres',
    services: const ['Cenaze nakil aracı', 'Defin işlemi / mezar yeri'],
    applicantName: 'Örnek başvuran',
    phone: '',
    notes: 'Bu talep yalnızca örnektir.',
    tentAddress: '',
    tentDetails: '',
    createdAt: DateTime(2026, 1, 1, 8),
  );

  OperationTicket _funeralTicket(
    FuneralRequest request, {
    bool isSample = false,
  }) {
    final id = isSample ? request.id : 'funeral-${request.id}';
    final state = _funeralProgress[id] ?? _FuneralProgress();
    return OperationTicket(
      id: id,
      kind: OperationKind.funeral,
      title: 'Cenaze ve defin hizmeti',
      category: 'Cenaze ve defin',
      address: request.locationAddress,
      description: request.notes,
      createdAt: request.createdAt,
      services: List.unmodifiable(request.services),
      contactName: request.applicantName,
      contactPhone: request.phone,
      isSample: isSample,
      status: state.status,
      assignedTeam: state.team,
      staffNote: state.staffNote,
      managerNote: state.managerNote,
      locationType: request.locationType,
      tentAddress: request.tentAddress,
      tentDetails: request.tentDetails,
      deceasedName: request.deceasedName,
      relationship: request.relationship,
      previousReportTitle: null,
    );
  }

  /// Talebi [team] birimine atar. Başarılıysa `null`, değilse kullanıcıya
  /// gösterilecek açıklama döner; diğer işlemler de aynı şekilde çalışır.
  ///
  /// [by] verilirse yetkisi ve talebi görme hakkı burada da kontrol edilir;
  /// asıl denetim Firestore güvenlik kurallarındadır.
  Future<String?> assign(String id, String team, {AppUser? by}) {
    final name = team.trim();
    final departmentId = OrganizationStore.instance.departmentIdOf(name);
    if (departmentId == null) return Future.value('Birim bulunamadı.');
    return _advance(
      id,
      by: by,
      permission: Permission.assignTickets,
      from: {...OperationStatus.values}..remove(OperationStatus.completed),
      to: OperationStatus.assigned,
      type: TicketActivityType.assigned,
      departmentId: departmentId,
      team: name,
      notice: (ticket) => (
        kind: NotificationKind.fieldTeam,
        title: 'Saha ekibi atandı',
        body:
            '${ticket.title} (${ticket.address}) için $name birimi '
            'görevlendirildi.',
      ),
    );
  }

  Future<String?> start(String id, {AppUser? by}) => _advance(
    id,
    by: by,
    permission: Permission.workOnTasks,
    from: const {OperationStatus.assigned},
    to: OperationStatus.inProgress,
    type: TicketActivityType.started,
    notice: (ticket) => (
      kind: NotificationKind.fieldTeam,
      title: 'Çalışma başladı',
      body: 'Ekip ${ticket.title} (${ticket.address}) için çalışmaya başladı.',
    ),
  );

  /// Çalışma notunu ve varsa çalışma sonrası fotoğrafı yöneticiye gönderir.
  Future<String?> submitForApproval(
    String id,
    String note, {
    AppUser? by,
    Uint8List? afterPhoto,
  }) {
    if (note.trim().isEmpty) {
      return Future.value('Lütfen yapılan iş için kısa bir not ekleyin.');
    }
    return _advance(
      id,
      by: by,
      permission: Permission.workOnTasks,
      from: const {OperationStatus.inProgress},
      to: OperationStatus.awaitingApproval,
      type: TicketActivityType.submitted,
      note: note.trim(),
      afterPhoto: afterPhoto,
    );
  }

  /// Çalışmayı onaylayıp talebi kapatır; ekibin notu vatandaşa gösterilir.
  Future<String?> approve(String id, {AppUser? by}) => _advance(
    id,
    by: by,
    permission: Permission.reviewTickets,
    from: const {OperationStatus.awaitingApproval},
    to: OperationStatus.completed,
    type: TicketActivityType.approved,
    notice: (ticket) => (
      kind: NotificationKind.requestStatus,
      title: 'Bildiriminiz çözüldü',
      body:
          '${ticket.title} (${ticket.address}) tamamlandı. Yapılan çalışmayı '
          'bildirimin ayrıntısında görebilirsiniz.',
    ),
  );

  Future<String?> returnForWork(String id, String note, {AppUser? by}) {
    if (note.trim().isEmpty) return Future.value('Düzeltme notu girin.');
    return _advance(
      id,
      by: by,
      permission: Permission.reviewTickets,
      from: const {OperationStatus.awaitingApproval},
      to: OperationStatus.assigned,
      type: TicketActivityType.returned,
      note: note.trim(),
    );
  }

  Future<String?> _advance(
    String id, {
    required AppUser? by,
    required Permission permission,
    required Set<OperationStatus> from,
    required OperationStatus to,
    required TicketActivityType type,
    String? departmentId,
    String team = '',
    String note = '',
    Uint8List? afterPhoto,
    ({NotificationKind kind, String title, String body}) Function(
      OperationTicket ticket,
    )?
    notice,
  }) async {
    final ticket = ticketById(id);
    if (ticket == null) return 'Talep bulunamadı.';
    if (by != null && !canActOnTicket(by, ticket, permission)) {
      return 'Bu işlem için yetkiniz yok.';
    }
    if (!from.contains(ticket.status)) {
      return 'Talebin durumu değişti; güncel durumu kontrol edin.';
    }
    if (ticket.kind == OperationKind.funeral) {
      _advanceFuneral(ticket, to: to, type: type, team: team, note: note);
      return null;
    }
    try {
      await ReportRepository.instance.apply(
        ReportTransition(
          reportId: id,
          from: from,
          to: to,
          type: type,
          actorId: by?.id ?? '',
          departmentId: departmentId,
          note: note,
          resolutionNote: to == OperationStatus.completed
              ? ticket.staffNote
              : null,
          afterPhoto: afterPhoto,
          notice: notice?.call(ticket),
        ),
      );
      return null;
    } on AppFailure catch (failure) {
      return failure.message;
    }
  }

  void _advanceFuneral(
    OperationTicket ticket, {
    required OperationStatus to,
    required TicketActivityType type,
    required String team,
    required String note,
  }) {
    final state = _funeralProgress.putIfAbsent(ticket.id, _FuneralProgress.new);
    state.status = to;
    if (type == TicketActivityType.assigned) state.team = team;
    if (type == TicketActivityType.submitted) state.staffNote = note;
    if (type == TicketActivityType.returned) state.managerNote = note;
    _funeralActivities.add(
      OperationActivity(
        ticketId: ticket.id,
        label: type == TicketActivityType.assigned
            ? _assignedLabel(team)
            : _labelOf(
                TicketActivity(
                  id: '',
                  ticketId: ticket.id,
                  type: type,
                  departmentId: '',
                  actorId: '',
                  createdAt: DateTime.now(),
                ),
              ),
        time: DateTime.now(),
        isSample: ticket.isSample,
      ),
    );
    _refresh();
  }

  /// Testlerde oturumda tutulan cenaze sürecini başa döndürür.
  @visibleForTesting
  void reset() {
    _funeralProgress.clear();
    _funeralActivities.clear();
    _refresh();
  }
}
