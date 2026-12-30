// P-3.2 – Bildirim ve talep

import 'package:flutter/foundation.dart';

/// Talep sürecindeki işlemler. Her işlem `ticket_activities` koleksiyonuna
/// bir kayıt ekler; kayıtlar değiştirilmez ve silinmez.
enum TicketActivityType {
  received,
  assigned,
  started,
  submitted,
  approved,
  returned,

  /// Bildirimi yapan vatandaş vazgeçti.
  cancelled,
}

@immutable
class TicketActivity {
  const TicketActivity({
    required this.id,
    required this.ticketId,
    required this.type,
    required this.departmentId,
    required this.actorId,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String ticketId;
  final TicketActivityType type;

  /// İşlem yapıldığında talepten sorumlu olan birim.
  final String departmentId;
  final String actorId;

  /// Ekibin çalışma notu ya da yöneticinin düzeltme notu; yalnızca personel
  /// okur.
  final String note;
  final DateTime createdAt;
}
