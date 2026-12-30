// P-3.2 – Bildirim ve talep

import 'package:flutter/material.dart';

/// Vatandaşa gönderilen bildirimin türü; simgesi ve rengi buna göre seçilir.
enum NotificationKind {
  requestStatus(
    'Talep',
    Icons.assignment_turned_in_outlined,
    Color(0xFF0C6E73),
  ),
  fieldTeam('Saha ekibi', Icons.engineering_outlined, Color(0xFFB7791F)),
  announcement('Duyuru', Icons.campaign_outlined, Color(0xFF2F6FB0));

  const NotificationKind(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  /// Talep ve saha ekibi bildirimleri kullanıcının kendi işlemleriyle ilgilidir.
  bool get relatesToRequest => this != announcement;
}

/// `notifications` belgesi; yalnızca bildirimin sahibi okur.
@immutable
class AppNotification {
  const AppNotification({
    this.id = '',
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.reportId,
    this.read = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Bildirimin ilgili olduğu arıza kaydı.
  final String? reportId;
  final bool read;
}
