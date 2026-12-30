// P-3.2 – Bildirim ve talep

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'package:sehircep/models/operation_ticket.dart';

export 'package:latlong2/latlong.dart' show LatLng;
export 'package:sehircep/models/operation_ticket.dart' show OperationStatus;

/// Arıza bildirimi kategorisi (`report_categories`). [departmentId], bu
/// kategorideki bildirimlerin iletildiği birimdir.
@immutable
class ReportCategory {
  const ReportCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.departmentId,
    this.order = 0,
  });

  final String id;
  final String name;
  final String description;
  final String departmentId;
  final int order;
}

/// Vatandaşın gördüğü aşamalar: personelin beş adımlı sürecinin özeti ve
/// vatandaşın kendi iptali.
enum ReportStage {
  open('Açık'),
  inProgress('İnceleniyor'),
  resolved('Çözüldü'),
  cancelled('İptal Edildi');

  const ReportStage(this.label);
  final String label;

  /// Haritada gösterilen aşamalar; iptal edilen bildirim haritadan kalkar.
  static const onMap = [open, inProgress, resolved];
}

/// Vatandaşın bildirime verdiği tepki: açık bildirime destek, çözülen
/// bildirime beğeni. Her kişi her tepkiyi bir kez verebilir.
enum ReactionKind { support, like }

/// Fotoğrafın çekildiği an: vatandaşın bildirimi ya da ekibin çalışması.
enum ReportPhotoKind { before, after }

/// `reports` belgesi. Haritada herkese açıktır; bu yüzden vatandaşın adı,
/// telefonu ve personelin iç notları burada tutulmaz.
@immutable
class Report {
  const Report({
    required this.id,
    required this.ownerId,
    required this.categoryId,
    required this.category,
    required this.title,
    required this.address,
    required this.location,
    required this.departmentId,
    required this.createdAt,
    this.note = '',
    this.status = OperationStatus.received,
    this.supportCount = 0,
    this.likeCount = 0,
    this.hasPhoto = false,
    this.hasAfterPhoto = false,
    this.resolutionNote = '',
    this.previousReportTitle,
    this.completedAt,
  });

  final String id;

  /// Bildirimi oluşturan vatandaşın kullanıcı kimliği.
  final String ownerId;
  final String categoryId;
  final String category;
  final String title;
  final String address;
  final LatLng location;

  /// Sorumlu birim: önce kategorinin birimi, atamadan sonra atanan birim.
  final String departmentId;
  final String note;
  final OperationStatus status;
  final int supportCount;
  final int likeCount;
  final bool hasPhoto;
  final bool hasAfterPhoto;

  /// Yönetici onaylayınca vatandaşa gösterilen ekip notu.
  final String resolutionNote;
  final String? previousReportTitle;
  final DateTime createdAt;
  final DateTime? completedAt;

  ReportStage get stage => switch (status) {
    OperationStatus.received => ReportStage.open,
    OperationStatus.assigned ||
    OperationStatus.inProgress ||
    OperationStatus.awaitingApproval => ReportStage.inProgress,
    OperationStatus.completed => ReportStage.resolved,
    OperationStatus.cancelled => ReportStage.cancelled,
  };

  bool get isResolved => status == OperationStatus.completed;
  bool get isCancelled => status == OperationStatus.cancelled;

  /// Bildirimi yapan kişi, ekip atanana kadar vazgeçebilir.
  bool get canCancel => status == OperationStatus.received;

  /// Bildirimi yapan kişi sürecin ayrıntısını da görür ("Alındı", "Saha
  /// ekibine atandı"); haritadaki herkese üç aşamalı durum gösterilir.
  String statusLabel({required bool own}) => switch (status) {
    OperationStatus.received when own => 'Alındı',
    OperationStatus.assigned when own => 'Saha ekibine atandı',
    _ => stage.label,
  };

  int countOf(ReactionKind kind) =>
      kind == ReactionKind.like ? likeCount : supportCount;

  /// Bu aşamada verilebilen tepki.
  ReactionKind get reaction =>
      isResolved ? ReactionKind.like : ReactionKind.support;
}

/// Bildirim formunun gönderdiği bilgiler. Kategori adı ve sorumlu birim,
/// kayıt sırasında `report_categories` belgesinden alınır.
@immutable
class ReportDraft {
  const ReportDraft({
    required this.categoryId,
    required this.address,
    required this.location,
    required this.photo,
    this.note = '',
    this.previousReportTitle,
  });

  final String categoryId;
  final String address;
  final LatLng location;

  /// Küçültülmüş JPEG (bkz. PhotoService).
  final Uint8List photo;
  final String note;
  final String? previousReportTitle;
}
