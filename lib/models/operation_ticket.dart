import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Personelin takip ettiği talep türleri.
enum OperationKind { infrastructure, funeral }

enum OperationStatus {
  received,
  assigned,
  inProgress,
  awaitingApproval,
  completed,
}

/// Panellerdeki "Son İşlemler" listesinin bir satırı.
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

/// Vatandaşın bildirim ya da talebinin personel ekranlarındaki görünümü.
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
    this.department = '',
    this.location,
    this.hasPhoto = false,
    this.hasAfterPhoto = false,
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

  /// Kategorinin bağlı olduğu ya da talebin atandığı birimin adı.
  final String department;

  /// Bildirimin haritadaki yeri; cenaze taleplerinde yoktur.
  final LatLng? location;
  final bool hasPhoto;
  final bool hasAfterPhoto;
}
