import 'package:flutter/material.dart';

import 'package:kentbag/core/date_texts.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/widgets/app_surfaces.dart';

/// Operasyon panelinin ekranlarında ortak kullanılan parçalar.

/// Talep durumunun kullanıcıya gösterilen adı.
String operationStatusLabel(OperationStatus status) => switch (status) {
  OperationStatus.received => 'Atama Bekliyor',
  OperationStatus.assigned => 'Ekibe Atandı',
  OperationStatus.inProgress => 'İşlemde',
  OperationStatus.awaitingApproval => 'Onay Bekliyor',
  OperationStatus.completed => 'Tamamlandı',
};

/// Her durumun panelde, listede ve detayda aynı kalan rengi.
Color operationStatusColor(OperationStatus status) => switch (status) {
  OperationStatus.received => const Color(0xFFAD7005),
  OperationStatus.assigned => const Color(0xFF32698A),
  OperationStatus.inProgress => AppBrand.primary,
  OperationStatus.awaitingApproval => const Color(0xFF795494),
  OperationStatus.completed => const Color(0xFF267B58),
};

/// Talep türüne ve kategorisine göre ikon.
IconData operationIcon(OperationTicket ticket) {
  if (ticket.kind == OperationKind.funeral) {
    return Icons.volunteer_activism_outlined;
  }
  return switch (ticket.category) {
    'Aydınlatma' => Icons.lightbulb_outline_rounded,
    'Çöp & Temizlik' => Icons.delete_outline_rounded,
    'Su & Kanal' || 'Su & Kanalizasyon' => Icons.water_drop_outlined,
    'Park & Bahçe' => Icons.park_outlined,
    'Sokak Hayvanı' => Icons.pets_outlined,
    _ => Icons.construction_outlined,
  };
}

/// "01.01.2026 · 09.00" biçiminde tarih ve saat.
String operationDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.${date.year} · '
    '${date.hour.toString().padLeft(2, '0')}.'
    '${date.minute.toString().padLeft(2, '0')}';

/// Renkli, yuvarlak durum etiketi.
class OperationStatusBadge extends StatelessWidget {
  const OperationStatusBadge(this.status, {super.key});

  final OperationStatus status;

  @override
  Widget build(BuildContext context) {
    final color = operationStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        operationStatusLabel(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

/// Örnek kayıtları belirten küçük etiket.
class OperationSampleTag extends StatelessWidget {
  const OperationSampleTag({super.key, this.label = 'Örnek'});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppBrand.primaryDark,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Beyaz, ince kenarlı ve dokunulabilir kart.
class OperationCard extends StatelessWidget {
  const OperationCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Panel ve listelerdeki boş durum yazısı.
class OperationEmptyNotice extends StatelessWidget {
  const OperationEmptyNotice(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Text(text, style: const TextStyle(color: AppBrand.muted)),
  );
}

/// Son işlemler listesindeki kart: işlem adı, zamanı, talep ve adresi.
class OperationActivityCard extends StatelessWidget {
  const OperationActivityCard({
    super.key,
    required this.activity,
    required this.ticket,
    required this.onTap,
  });
  final OperationActivity activity;
  final OperationTicket? ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ticket = this.ticket;
    return OperationCard(
      onTap: ticket == null ? null : onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        children: [
          TintedIcon(
            ticket == null ? Icons.history_rounded : operationIcon(ticket),
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              activity.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppBrand.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          if (activity.isSample) ...[
                            const SizedBox(width: 6),
                            const OperationSampleTag(),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      relativeTime(activity.time, DateTime.now()),
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ticket?.title ?? 'Kayıt artık bulunmuyor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                if (ticket != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    ticket.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (ticket != null)
            const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
        ],
      ),
    );
  }
}
