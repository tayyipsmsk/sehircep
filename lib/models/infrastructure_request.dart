import 'package:flutter/foundation.dart';

/// Vatandaşın arıza bildirimi. Firebase bağlanana kadar yalnızca uygulama
/// açıkken bellekte tutulur.
@immutable
class InfrastructureRequest {
  const InfrastructureRequest({
    required this.ownerId,
    required this.category,
    required this.address,
    required this.note,
    required this.createdAt,
    this.previousReportTitle,
  });

  /// Talebi oluşturan vatandaşın kullanıcı kimliği. İşlemlerim yalnızca
  /// kişinin kendi taleplerini gösterir; personel ise tüm talepleri görür.
  final String ownerId;
  final String category;
  final String address;
  final String note;
  final DateTime createdAt;
  final String? previousReportTitle;
}
