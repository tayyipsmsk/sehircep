// P-3.2 – Bildirim ve talep

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

enum OperationStatus {
  received,
  assigned,
  inProgress,
  awaitingApproval,
  completed,

  /// Vatandaşın, ekip atanmadan iptal ettiği bildirim. Yalnızca kendi
  /// İşlemlerim listesinde kalır; haritada ve personel ekranlarında bulunmaz.
  cancelled;

  /// Personelin yürüttüğü sürecin adımları, sırasıyla.
  static const process = [
    received,
    assigned,
    inProgress,
    awaitingApproval,
    completed,
  ];
}

/// Panellerdeki "Son İşlemler" listesinin bir satırı.
@immutable
class OperationActivity {
  const OperationActivity({
    required this.ticketId,
    required this.label,
    required this.time,
  });

  final String ticketId;
  final String label;
  final DateTime time;
}

/// Vatandaşın bildirim ya da talebinin personel ekranlarındaki görünümü.
@immutable
class OperationTicket {
  const OperationTicket({
    required this.id,
    required this.title,
    required this.category,
    required this.address,
    required this.description,
    required this.createdAt,
    required this.status,
    required this.assignedTeam,
    required this.staffNote,
    required this.managerNote,
    this.previousReportTitle,
    this.department = '',
    this.location,
    this.hasPhoto = false,
    this.hasAfterPhoto = false,
  });

  final String id;
  final String title;
  final String category;
  final String address;
  final String description;
  final DateTime createdAt;
  final OperationStatus status;
  final String assignedTeam;
  final String staffNote;
  final String managerNote;
  final String? previousReportTitle;

  /// Kategorinin bağlı olduğu ya da talebin atandığı birimin adı.
  final String department;

  /// Bildirimin haritadaki yeri.
  final LatLng? location;
  final bool hasPhoto;
  final bool hasAfterPhoto;
}
