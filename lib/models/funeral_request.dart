import 'package:flutter/foundation.dart';

/// Vatandaşın cenaze ve defin hizmeti talebi.
@immutable
class FuneralRequest {
  const FuneralRequest({
    required this.id,
    required this.ownerId,
    required this.deceasedName,
    required this.relationship,
    required this.locationType,
    required this.locationAddress,
    required this.services,
    required this.applicantName,
    required this.phone,
    required this.notes,
    required this.tentAddress,
    required this.tentDetails,
    required this.createdAt,
    this.publishNotice = false,
  });

  final String id;

  /// Talebi oluşturan vatandaşın kullanıcı kimliği. İşlemlerim yalnızca
  /// kişinin kendi taleplerini gösterir; personel ise tüm talepleri görür.
  final String ownerId;
  final String deceasedName;
  final String relationship;
  final String locationType;
  final String locationAddress;
  final List<String> services;
  final String applicantName;
  final String phone;
  final String notes;
  final String tentAddress;
  final String tentDetails;
  final DateTime createdAt;

  /// Aile, talep onaylandığında vefat ilanı yayımlanmasını istedi.
  final bool publishNotice;
}
