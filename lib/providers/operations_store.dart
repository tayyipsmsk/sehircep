// P-11.1 – Ortak talep havuzu

import 'package:flutter/foundation.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/models/operation_ticket.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/repositories/report_repository.dart';

export 'package:sehircep/models/operation_ticket.dart';

/// Personel panellerinin ortak talep havuzu.
///
/// Arıza bildirimleri ve işlem geçmişi Firestore'dan canlı izlenir; durum
/// değişiklikleri oraya yazılır ve talebin sahibine bildirim olarak gider.
class OperationsStore extends ChangeNotifier {
  OperationsStore._() {
    OrganizationStore.instance.addListener(_refresh);
    _refresh();
  }

  static final OperationsStore instance = OperationsStore._();

  LiveData<List<Report>>? _reports;
  LiveData<List<TicketActivity>>? _history;

  List<OperationTicket> _tickets = const [];
  List<OperationActivity> _activities = const [];

  List<LiveData<Object?>> get _sources => [?_reports, ?_history];

  /// Talepler ilk kez yükleniyor.
  bool get loading => _reports?.loading ?? false;

  /// Talepler ya da işlem geçmişi okunamadıysa açıklaması.
  String? get error {
    for (final source in _sources) {
      if (source.error case final message?) return message;
    }
    return null;
  }

  /// Hatadan sonra yeniden bağlanır.
  void retry() {
    for (final source in _sources) {
      if (source.error != null) source.retry();
    }
  }

  /// Oturum açan personelin görebildiği talepleri izlemeye başlar: tüm
  /// talepleri görme yetkisi olan herkesinkini, diğerleri kendi birimininkini
  /// izler.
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
    for (final source in _sources) {
      source.dispose();
    }
    _reports = null;
    _history = null;
  }

  /// Arıza bildirimleri, yeniden eskiye.
  List<OperationTicket> get tickets => _tickets;

  /// Son işlemler, yeniden eskiye.
  List<OperationActivity> get activities => _activities;

  /// Panellerin "Son İşlemler" listesi: [tickets] içinden en son işlem
  /// görenler, yeniden eskiye. Her talep bir kez, son işlemiyle yer alır.
  List<OperationActivity> recentActivities(
    Iterable<OperationTicket> tickets, {
    int limit = 5,
  }) {
    final waiting = {for (final ticket in tickets) ticket.id};
    return _activities
        .where((activity) => waiting.remove(activity.ticketId))
        .take(limit)
        .toList(growable: false);
  }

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
    String staffNote(String id) => staffNotes[id] ?? '';
    String managerNote(String id) => managerNotes[id] ?? '';
    _tickets = List.unmodifiable(
      [
        for (final report in _reports?.value ?? const <Report>[])
          _reportTicket(
            report,
            staffNote: staffNote(report.id),
            managerNote: managerNote(report.id),
          ),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
    );
    _activities = List.unmodifiable([
      for (final activity in history)
        OperationActivity(
          ticketId: activity.ticketId,
          label: _labelOf(activity),
          time: activity.createdAt,
        ),
    ]);
    notifyListeners();
  }

  static String _departmentName(String id) =>
      OrganizationStore.instance.departmentNames[id] ?? '';

  static String _labelOf(TicketActivity activity) => switch (activity.type) {
    TicketActivityType.received => 'Bildirim alındı',
    TicketActivityType.assigned =>
      'Ekibe atandı: ${_departmentName(activity.departmentId)}',
    TicketActivityType.started => 'Saha çalışması başlatıldı',
    TicketActivityType.submitted => 'Yönetici onayına gönderildi',
    TicketActivityType.approved => 'Tamamlanma onaylandı',
    TicketActivityType.returned => 'Ekibe geri gönderildi',
    TicketActivityType.cancelled => 'Vatandaş iptal etti',
  };

  static OperationTicket _reportTicket(
    Report report, {
    required String staffNote,
    required String managerNote,
  }) {
    final department = _departmentName(report.departmentId);
    return OperationTicket(
      id: report.id,
      title: report.title,
      category: report.category,
      address: report.address,
      description: report.note,
      createdAt: report.createdAt,
      status: report.status,
      assignedTeam: report.status == OperationStatus.received ? '' : department,
      staffNote: staffNote,
      managerNote: managerNote,
      previousReportTitle: report.previousReportTitle,
      department: department,
      location: report.location,
      hasPhoto: report.hasPhoto,
      hasAfterPhoto: report.hasAfterPhoto,
    );
  }

  /// Arıza bildirimini [team] birimine atar. Başarılıysa `null`, değilse
  /// kullanıcıya gösterilecek açıklama döner; diğer işlemler de aynı şekilde
  /// çalışır.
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
      from: {...OperationStatus.process}..remove(OperationStatus.completed),
      to: OperationStatus.assigned,
      type: TicketActivityType.assigned,
      departmentId: departmentId,
      // Aynı birime yeniden atama kayıt ve bildirim üretmez.
      check: (ticket) =>
          ticket.assignedTeam == name ? 'Talep zaten $name biriminde.' : null,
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
          '${ticket.title} (${ticket.address}) tamamlandı. Yapılan '
          'çalışmayı bildirimin ayrıntısında görebilirsiniz.',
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

  /// [check], yetki ve durum uygunken işlemi engelleyen bir neden varsa onu
  /// döner.
  Future<String?> _advance(
    String id, {
    required AppUser? by,
    required Permission permission,
    required Set<OperationStatus> from,
    required OperationStatus to,
    required TicketActivityType type,
    String? departmentId,
    String note = '',
    Uint8List? afterPhoto,
    String? Function(OperationTicket ticket)? check,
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
    if (check?.call(ticket) case final reason?) return reason;
    final transition = ReportTransition(
      reportId: id,
      from: from,
      to: to,
      type: type,
      actorId: by?.id ?? '',
      departmentId: departmentId,
      note: note,
      resolutionNote: to == OperationStatus.completed ? ticket.staffNote : null,
      afterPhoto: afterPhoto,
      notice: notice?.call(ticket),
    );
    try {
      await ReportRepository.instance.apply(transition);
      return null;
    } on AppFailure catch (failure) {
      return failure.message;
    }
  }
}
