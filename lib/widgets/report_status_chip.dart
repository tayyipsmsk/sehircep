// P-10.2 – Harita

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

/// Arıza ve vefat bildirimi durumlarının ortak renkleri; harita,
/// İşlemlerim ve ayrıntı ekranında aynı durum aynı renkte görünür.
Color reportStatusColor(String status) => switch (status) {
  'Çözüldü' || 'Mezar Yeri Kayıtlı' => const Color(0xFF398B61),
  'İnceleniyor' ||
  'Saha ekibine atandı' ||
  'Program Bekleniyor' => const Color(0xFFB07A00),
  'Açık' => const Color(0xFFC44843),
  'İptal Edildi' => AppBrand.muted,
  _ => AppBrand.primary,
};

/// Bildirim durumunu renkli küçük bir etiketle gösterir.
class ReportStatusChip extends StatelessWidget {
  const ReportStatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = reportStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
