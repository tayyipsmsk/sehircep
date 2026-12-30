// P-3.2 – Bildirim ve talep

import 'package:flutter/foundation.dart';

import 'package:sehircep/models/app_notification.dart';
import 'package:sehircep/models/operation_ticket.dart';
import 'package:sehircep/models/ticket_activity.dart';

/// Bir bildirimdeki durum değişikliği: personelin adımları ya da vatandaşın
/// iptali. Yeni durum, işlem kaydı ve vatandaşa giden bildirim birlikte
/// yazılır.
@immutable
class ReportTransition {
  const ReportTransition({
    required this.reportId,
    required this.from,
    required this.to,
    required this.type,
    required this.actorId,
    this.departmentId,
    this.note = '',
    this.resolutionNote,
    this.afterPhoto,
    this.notice,
  });

  /// Vatandaşın kendi bildirimini iptali; yalnızca ekip atanana kadar yapılır.
  const ReportTransition.cancel({required this.reportId, required this.actorId})
    : from = const {OperationStatus.received},
      to = OperationStatus.cancelled,
      type = TicketActivityType.cancelled,
      departmentId = null,
      note = '',
      resolutionNote = null,
      afterPhoto = null,
      notice = null;

  final String reportId;

  /// İşlemin yapılabildiği durumlar; kayıt o sırada başka bir duruma
  /// geçmişse işlem uygulanmaz.
  final Set<OperationStatus> from;
  final OperationStatus to;
  final TicketActivityType type;
  final String actorId;

  /// Yalnızca atamada verilir: talebin yeni sorumlu birimi.
  final String? departmentId;

  /// Personelin iç notu; yalnızca işlem kaydına yazılır.
  final String note;

  /// Onayda verilir: vatandaşa gösterilecek ekip notu.
  final String? resolutionNote;

  /// Ekibin çalışma sonrası çektiği fotoğraf (isteğe bağlı).
  final Uint8List? afterPhoto;

  /// Bildirimi yapan vatandaşa gidecek bildirim; `null` ise gönderilmez.
  final ({NotificationKind kind, String title, String body})? notice;
}
