import 'package:flutter/foundation.dart';

import 'funeral_requests_store.dart';
import 'infrastructure_requests_store.dart';

/// Bu durumlar yalnızca gösterim içindir; gerçek bir belediye servisine bağlı değildir.
enum OperationKind { infrastructure, funeral }

enum OperationStatus {
  received,
  assigned,
  inProgress,
  awaitingApproval,
  completed,
}

const _ongoingExamples = [
  (id: 'demo-drain', title: 'Yağmur ızgarası temizliği', category: 'Su & Kanalizasyon',
   address: 'Çınar Mahallesi, Dere Sokak', team: 'Su ve Kanalizasyon',
   note: 'Yağmurdan sonra ızgara önünde su birikiyor.',
   fieldAction: 'Izgara temizliğine başlandı', minute: 45),
  (id: 'demo-pavement', title: 'Kaldırım onarımı', category: 'Yol & Kaldırım',
   address: 'Güneş Mahallesi, Okul Caddesi', team: 'Fen İşleri',
   note: 'Okul girişindeki birkaç kaldırım taşı yerinden çıkmış.',
   fieldAction: 'Hasarlı taşlar söküldü', minute: 30),
  (id: 'demo-park', title: 'Parkta dal budama', category: 'Park & Bahçe',
   address: 'Bahar Mahallesi, Çamlık Parkı', team: 'Park ve Bahçeler',
   note: 'Alçalan dallar parkın yürüyüş yolunu kapatıyor.',
   fieldAction: 'Budama alanı güvenliğe alındı', minute: 15),
];

/// Bir oturumda kaydedilen gerçek veya açıkça işaretlenmiş örnek işlem.
@immutable
class OperationActivity {
  const OperationActivity({
    required this.ticketId,
    required this.label,
    required this.time,
    required this.isSample,
  });

  final String ticketId;
  final String label;
  final DateTime time;
  final bool isSample;
}

/// Vatandaş ekranlarında bulunan alanları değiştirmeden oluşturulan işlem görünümü.
@immutable
class OperationTicket {
  const OperationTicket({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    required this.address,
    required this.description,
    required this.createdAt,
    required this.services,
    required this.contactName,
    required this.contactPhone,
    required this.isSample,
    required this.status,
    required this.assignedTeam,
    required this.staffNote,
    required this.managerNote,
    required this.locationType,
    required this.tentAddress,
    required this.tentDetails,
    required this.deceasedName,
    required this.relationship,
    required this.previousReportTitle,
  });

  final String id;
  final OperationKind kind;
  final String title;
  final String category;
  final String address;
  final String description;
  final DateTime createdAt;
  final List<String> services;
  final String contactName;
  final String contactPhone;
  final bool isSample;
  final OperationStatus status;
  final String assignedTeam;
  final String staffNote;
  final String managerNote;
  final String locationType;
  final String tentAddress;
  final String tentDetails;
  final String deceasedName;
  final String relationship;
  final String? previousReportTitle;
}

class _Progress {
  _Progress({
    this.status = OperationStatus.received,
    this.assignedTeam = '',
    this.staffNote = '',
    this.managerNote = '',
  });

  OperationStatus status;
  String assignedTeam;
  String staffNote;
  String managerNote;
}

/// Yönetici ve saha arayüzleri için ortak, yalnızca oturumda yaşayan demo havuzu.
/// Vatandaş verileri mevcut listelerden okunur; durum değişiklikleri bu demo
/// havuzuyla sınırlıdır ve vatandaş ekranına veya bir sunucuya iletilmez.
class OperationsStore extends ChangeNotifier {
  OperationsStore._() {
    infrastructureRequests.addListener(_sourceChanged);
    funeralRequests.addListener(_sourceChanged);
    _seedProgress();
    _seedActivities();
    _syncSourceActivities();
  }

  static final OperationsStore instance = OperationsStore._();

  final Map<String, _Progress> _progress = {};
  final List<OperationActivity> _activities = [];
  final Set<String> _knownSourceIds = {};

  /// Son işlemler, zamanına göre yeniden eskiye doğru listelenir.
  List<OperationActivity> get activities => _newestFirst(_activities);

  static final _fieldExamples = [
    for (final example in _ongoingExamples)
      OperationActivity(ticketId: example.id, label: example.fieldAction,
          time: DateTime(2026, 1, 1, 10, example.minute), isSample: true),
  ];

  /// Saha içi örnek adımlar yöneticinin işlem geçmişini değiştirmez.
  List<OperationActivity> get fieldActivities => _newestFirst([..._activities, ..._fieldExamples]);

  List<OperationActivity> _newestFirst(Iterable<OperationActivity> events) {
    final sorted = List<OperationActivity>.of(events);
    sorted.sort((a, b) => b.time.compareTo(a.time));
    return List.unmodifiable(sorted);
  }

  void _record(String id, String label, {required bool isSample, DateTime? time}) {
    _activities.insert(0, OperationActivity(
      ticketId: id,
      label: label,
      time: time ?? DateTime.now(),
      isSample: isSample,
    ));
  }

  void _seedActivities() {
    // Hazır demo kayıtlarının tarihleri ve etkinlikleri de örnektir.
    _record('demo-infrastructure-1', 'Örnek görev atandı', isSample: true, time: DateTime(2026, 1, 1, 10));
    _record('demo-infrastructure-2', 'Örnek bildirim alındı', isSample: true, time: DateTime(2026, 1, 1, 9));
    _record('demo-funeral-1', 'Örnek cenaze talebi alındı', isSample: true, time: DateTime(2026, 1, 1, 8));
  }

  void _syncSourceActivities() {
    final current = <String>{};
    for (final request in infrastructureRequests.value) {
      final id = _infrastructureId(request);
      current.add(id);
      if (!_knownSourceIds.contains(id)) {
        _record(id, 'Bildirim alındı', isSample: false, time: request.createdAt);
      }
    }
    for (final request in funeralRequests.value) {
      final id = 'funeral-${request.id}';
      current.add(id);
      if (!_knownSourceIds.contains(id)) {
        _record(id, 'Cenaze talebi alındı', isSample: false, time: request.createdAt);
      }
    }
    final removed = _knownSourceIds.difference(current);
    if (removed.isNotEmpty) {
      _activities.removeWhere((event) => removed.contains(event.ticketId));
      for (final id in removed) {
        _progress.remove(id);
      }
    }
    _knownSourceIds
      ..clear()
      ..addAll(current);
  }

  void _sourceChanged() {
    _syncSourceActivities();
    notifyListeners();
  }

  void _seedProgress() {
    for (final example in _ongoingExamples) {
      _progress[example.id] = _Progress(status: OperationStatus.inProgress, assignedTeam: example.team);
    }
    _progress['demo-infrastructure-1'] = _Progress(
      status: OperationStatus.assigned,
      assignedTeam: 'Elektrik ve Aydınlatma',
    );
    _progress['demo-funeral-1'] = _Progress();
    _progress['demo-infrastructure-2'] = _Progress();
  }

  String _infrastructureId(InfrastructureRequest request) =>
      'infrastructure-${request.createdAt.microsecondsSinceEpoch}-${identityHashCode(request)}';

  OperationTicket _ticket({
    required String id,
    required OperationKind kind,
    required String title,
    required String category,
    required String address,
    required String description,
    required DateTime createdAt,
    List<String> services = const [],
    String contactName = '',
    String contactPhone = '',
    bool isSample = false,
    String locationType = '',
    String tentAddress = '',
    String tentDetails = '',
    String deceasedName = '',
    String relationship = '',
    String? previousReportTitle,
  }) {
    final state = _progress.putIfAbsent(id, _Progress.new);
    return OperationTicket(
      id: id,
      kind: kind,
      title: title,
      category: category,
      address: address,
      description: description,
      createdAt: createdAt,
      services: List.unmodifiable(services),
      contactName: contactName,
      contactPhone: contactPhone,
      isSample: isSample,
      status: state.status,
      assignedTeam: state.assignedTeam,
      staffNote: state.staffNote,
      managerNote: state.managerNote,
      locationType: locationType,
      tentAddress: tentAddress,
      tentDetails: tentDetails,
      deceasedName: deceasedName,
      relationship: relationship,
      previousReportTitle: previousReportTitle,
    );
  }

  List<OperationTicket> get tickets {
    final citizenInfrastructure = infrastructureRequests.value.map(
      (request) => _ticket(
        id: _infrastructureId(request),
        kind: OperationKind.infrastructure,
        title: '${request.category} bildirimi',
        category: request.category,
        address: request.address,
        description: request.note,
        createdAt: request.createdAt,
        previousReportTitle: request.previousReportTitle,
      ),
    );
    final citizenFunerals = funeralRequests.value.map(
      (request) => _ticket(
        id: 'funeral-${request.id}',
        kind: OperationKind.funeral,
        title: 'Cenaze ve defin hizmeti',
        category: 'Cenaze ve defin',
        address: request.locationAddress,
        description: request.notes,
        createdAt: request.createdAt,
        services: request.services,
        contactName: request.applicantName,
        contactPhone: request.phone,
        locationType: request.locationType,
        tentAddress: request.tentAddress,
        tentDetails: request.tentDetails,
        deceasedName: request.deceasedName,
        relationship: request.relationship,
      ),
    );
    // Gerçek kayıtlarla karışmaması için tüm örnekler isSample ile işaretlidir.
    final samples = [
      _ticket(
        id: 'demo-infrastructure-1',
        kind: OperationKind.infrastructure,
        title: 'Sokak lambası çalışmıyor',
        category: 'Aydınlatma',
        address: 'Örnek Mahalle, Örnek Sokak',
        description: 'Örnek kayıt: Sokak lambası yanmıyor.',
        createdAt: DateTime(2026, 1, 1, 10),
        isSample: true,
      ),
      _ticket(
        id: 'demo-infrastructure-2',
        kind: OperationKind.infrastructure,
        title: 'Kırık kaldırım taşı',
        category: 'Yol & Kaldırım',
        address: 'Örnek Mahalle, Örnek Cadde',
        description: 'Örnek kayıt: Kaldırım taşları hasarlı.',
        createdAt: DateTime(2026, 1, 1, 9),
        isSample: true,
      ),
      _ticket(
        id: 'demo-funeral-1',
        kind: OperationKind.funeral,
        title: 'Cenaze ve defin hizmeti',
        category: 'Cenaze ve defin',
        address: 'Örnek adres',
        description: 'Bu talep yalnızca örnektir.',
        createdAt: DateTime(2026, 1, 1, 8),
        services: const ['Cenaze nakil aracı', 'Defin işlemi / mezar yeri'],
        contactName: 'Örnek başvuran',
        isSample: true,
        locationType: 'Örnek konum',
        deceasedName: 'Örnek kişi',
      ),
      for (final example in _ongoingExamples)
        _ticket(
          id: example.id, kind: OperationKind.infrastructure,
          title: example.title, category: example.category, address: example.address,
          description: example.note, createdAt: DateTime(2026, 1, 1, 7), isSample: true,
        ),
    ];
    return List.unmodifiable([
      ...citizenInfrastructure,
      ...citizenFunerals,
      ...samples,
    ]);
  }

  OperationTicket? _find(String id) {
    for (final ticket in tickets) {
      if (ticket.id == id) return ticket;
    }
    return null;
  }

  /// Önceden silinmiş vatandaş kayıtları için null döner.
  OperationTicket? ticketById(String id) => _find(id);

  bool assign(String id, String team) {
    final ticket = _find(id);
    if (ticket == null ||
        team.trim().isEmpty ||
        ticket.status == OperationStatus.completed) {
      return false;
    }
    final state = _progress[id]!;
    state.assignedTeam = team.trim();
    state.status = OperationStatus.assigned;
    _record(id, 'Ekibe atandı: ${team.trim()}', isSample: ticket.isSample);
    notifyListeners();
    return true;
  }

  bool start(String id) {
    final ticket = _find(id);
    if (ticket == null || ticket.status != OperationStatus.assigned) {
      return false;
    }
    _progress[id]!.status = OperationStatus.inProgress;
    _record(id, 'Saha çalışması başlatıldı', isSample: ticket.isSample);
    notifyListeners();
    return true;
  }

  bool submitForApproval(String id, String note) {
    final ticket = _find(id);
    if (ticket == null ||
        ticket.status != OperationStatus.inProgress ||
        note.trim().isEmpty) {
      return false;
    }
    final state = _progress[id]!;
    state.staffNote = note.trim();
    state.status = OperationStatus.awaitingApproval;
    _record(id, 'Yönetici onayına gönderildi', isSample: ticket.isSample);
    notifyListeners();
    return true;
  }

  bool approve(String id) {
    final ticket = _find(id);
    if (ticket == null || ticket.status != OperationStatus.awaitingApproval) {
      return false;
    }
    _progress[id]!.status = OperationStatus.completed;
    _record(id, 'Tamamlanma onaylandı', isSample: ticket.isSample);
    notifyListeners();
    return true;
  }

  bool returnForWork(String id, String note) {
    final ticket = _find(id);
    if (ticket == null ||
        ticket.status != OperationStatus.awaitingApproval ||
        note.trim().isEmpty) {
      return false;
    }
    final state = _progress[id]!;
    state.managerNote = note.trim();
    state.status = OperationStatus.assigned;
    _record(id, 'Ekibe geri gönderildi', isSample: ticket.isSample);
    notifyListeners();
    return true;
  }

  /// Testlerde veya demoyu sıfırlarken yalnız operasyon durumlarını yeniler.
  /// Vatandaşın oluşturduğu kayıtları silmez.
  void reset() {
    _progress.clear();
    _activities.clear();
    _knownSourceIds.clear();
    _seedProgress();
    _seedActivities();
    _syncSourceActivities();
    notifyListeners();
  }
}
