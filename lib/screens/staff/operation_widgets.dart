import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/report.dart' show ReportPhotoKind;
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/report_photo_view.dart';

/// Personel panellerinin talep ve görev ekranlarında ortak kullanılan
/// parçalar: durum adı ve rengi, kartlar, detay bölümleri, fotoğraf ve
/// harita, işlem düğmeleri.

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
    'Su & Kanal' => Icons.water_drop_outlined,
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
                      // Çok dar alanda (küçük ekran, büyük yazı) "Örnek"
                      // etiketi gizlenir; işlem adı kalan yerin tamamını alır.
                      child: LayoutBuilder(
                        builder: (context, box) => Row(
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
                            if (activity.isSample && box.maxWidth >= 120) ...[
                              const SizedBox(width: 6),
                              const OperationSampleTag(),
                            ],
                          ],
                        ),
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

/// Talebin türüne göre detay satırları (konum, açıklama, cenaze bilgileri).
List<Widget> operationDetailLines(OperationTicket ticket) {
  final funeral = ticket.kind == OperationKind.funeral;
  return [
    if (funeral)
      OperationInfoLine(
        icon: Icons.confirmation_number_outlined,
        label: 'Talep kodu',
        value: ticket.id.startsWith('funeral-')
            ? ticket.id.substring('funeral-'.length)
            : ticket.id,
      ),
    OperationInfoLine(
      icon: Icons.location_on_outlined,
      label: 'Konum',
      value: ticket.address,
    ),
    OperationInfoLine(
      icon: Icons.description_outlined,
      label: 'Açıklama',
      value: ticket.description.isEmpty
          ? 'Açıklama eklenmemiş.'
          : ticket.description,
    ),
    OperationInfoLine(
      icon: Icons.calendar_today_outlined,
      label: 'Oluşturulma',
      value: operationDate(ticket.createdAt),
    ),
    if (!funeral && ticket.previousReportTitle?.trim().isNotEmpty == true)
      OperationInfoLine(
        icon: Icons.history_rounded,
        label: 'Önceki bildirim',
        value: ticket.previousReportTitle!,
      ),
    if (ticket.services.isNotEmpty)
      OperationInfoLine(
        icon: Icons.checklist_rounded,
        label: 'Talep edilen hizmetler',
        value: ticket.services.join(' · '),
      ),
    if (funeral && ticket.deceasedName.isNotEmpty)
      OperationInfoLine(
        icon: Icons.person_outline,
        label: 'Vefat eden kişi',
        value: ticket.deceasedName,
      ),
    if (funeral && ticket.relationship.isNotEmpty)
      OperationInfoLine(
        icon: Icons.family_restroom_outlined,
        label: 'Yakınlık derecesi',
        value: ticket.relationship,
      ),
    if (funeral && ticket.locationType.isNotEmpty)
      OperationInfoLine(
        icon: Icons.home_work_outlined,
        label: 'Bulunduğu yer',
        value: ticket.locationType,
      ),
    if (funeral && ticket.tentAddress.isNotEmpty)
      OperationInfoLine(
        icon: Icons.location_city_outlined,
        label: 'Taziye çadırı adresi',
        value: ticket.tentAddress,
      ),
    if (funeral && ticket.tentDetails.isNotEmpty)
      OperationInfoLine(
        icon: Icons.event_seat_outlined,
        label: 'Çadır / sandalye bilgisi',
        value: ticket.tentDetails,
      ),
    if (funeral && ticket.contactName.isNotEmpty)
      OperationInfoLine(
        icon: Icons.person_outline,
        label: 'Başvuran',
        value: ticket.contactName,
      ),
    if (funeral && ticket.contactPhone.isNotEmpty)
      OperationInfoLine(
        icon: Icons.phone_outlined,
        label: 'İletişim',
        value: ticket.contactPhone,
      ),
  ];
}

/// Bildirimin fotoğrafları ve haritadaki yeri; saha ekibi buradan yol
/// tarifi alır.
class OperationMediaSection extends StatelessWidget {
  const OperationMediaSection({super.key, required this.ticket});

  final OperationTicket ticket;

  @override
  Widget build(BuildContext context) {
    final location = ticket.location;
    Widget photo(ReportPhotoKind kind, String label) => ReportPhotoView(
      reportId: ticket.id,
      kind: kind,
      available: kind == ReportPhotoKind.before
          ? ticket.hasPhoto
          : ticket.hasAfterPhoto,
      label: label,
      status: ticket.status,
      height: ticket.hasAfterPhoto ? 150 : 180,
    );
    return OperationSection(
      title: 'Fotoğraf ve Konum',
      children: [
        if (ticket.hasAfterPhoto)
          Row(
            children: [
              Expanded(child: photo(ReportPhotoKind.before, 'Öncesi')),
              const SizedBox(width: 10),
              Expanded(child: photo(ReportPhotoKind.after, 'Sonrası')),
            ],
          )
        else
          photo(ReportPhotoKind.before, 'Bildirim fotoğrafı'),
        if (location != null) ...[
          const SizedBox(height: 10),
          MapPreview(point: location, height: 140),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => openDirections(context, location),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                foregroundColor: AppBrand.primaryDark,
                side: const BorderSide(color: AppBrand.cardBorder),
              ),
              icon: const Icon(Icons.directions_outlined, size: 19),
              label: const Text('Yol Tarifi'),
            ),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Detay ekranlarının üstündeki başlık kartı: ikon, başlık, kategori, durum.
class OperationTicketHeader extends StatelessWidget {
  const OperationTicketHeader({super.key, required this.ticket});

  final OperationTicket ticket;

  @override
  Widget build(BuildContext context) {
    final funeral = ticket.kind == OperationKind.funeral;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(operationIcon(ticket), size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      funeral ? 'Cenaze & Defin Talebi' : ticket.category,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OperationStatusBadge(ticket.status),
              if (ticket.isSample)
                const OperationSampleTag(label: 'Örnek kayıt'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Süreç çizgisi: Alındı → Atandı → İşlemde → Onayda → Tamamlandı adımları.
class OperationProcessSteps extends StatelessWidget {
  const OperationProcessSteps({super.key, required this.status});

  final OperationStatus status;

  static const _labels = [
    'Alındı',
    'Atandı',
    'İşlemde',
    'Onayda',
    'Tamamlandı',
  ];

  @override
  Widget build(BuildContext context) {
    final current = status.index;
    final finished = status == OperationStatus.completed;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _labels.length; i++)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: 24,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == 0
                              ? Colors.transparent
                              : i <= current
                              ? AppBrand.primary
                              : AppBrand.cardBorder,
                        ),
                      ),
                      _StepDot(
                        done: i < current || finished,
                        current: i == current && !finished,
                        color: operationStatusColor(status),
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == _labels.length - 1
                              ? Colors.transparent
                              : i < current
                              ? AppBrand.primary
                              : AppBrand.cardBorder,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      color: i <= current ? AppBrand.ink : AppBrand.muted,
                      fontSize: 11.5,
                      fontWeight: i == current
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.done,
    required this.current,
    required this.color,
  });

  final bool done;
  final bool current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return const CircleAvatar(
        radius: 11,
        backgroundColor: AppBrand.primary,
        child: Icon(Icons.check_rounded, size: 14, color: Colors.white),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: current ? color : AppBrand.card,
        border: Border.all(
          color: current ? color : AppBrand.cardBorder,
          width: 2,
        ),
      ),
      child: current
          ? const Icon(Icons.circle, size: 8, color: Colors.white)
          : null,
    );
  }
}

/// Başlıklı beyaz detay bölümü.
class OperationSection extends StatelessWidget {
  const OperationSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );
}

/// İkon, küçük etiket ve değerden oluşan detay satırı.
class OperationInfoLine extends StatelessWidget {
  const OperationInfoLine({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppBrand.primaryDark, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppBrand.muted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Detay ekranlarındaki bilgi kutusu: salt okunur uyarısı, yönetici notu,
/// görevin durumu gibi. [color] verilmezse marka rengi kullanılır.
class OperationNotice extends StatelessWidget {
  const OperationNotice({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.color,
  });

  final IconData icon;
  final String text;
  final String? title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tint == null ? AppBrand.softTint : tint.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: title == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tint ?? AppBrand.primaryDark, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      color: tint ?? AppBrand.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  text,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ekranın altında sabit duran işlem düğmeleri.
class OperationActionBar extends StatelessWidget {
  const OperationActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppBrand.card,
      border: Border(top: BorderSide(color: AppBrand.cardBorder)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              children[i],
            ],
          ],
        ),
      ),
    ),
  );
}

/// Cenaze talepleri Firestore'a taşınana kadar gösterilen açıklama.
const funeralSessionNote =
    'Cenaze talebindeki değişiklikler şimdilik yalnızca bu oturumda saklanır.';

/// Alt işlem çubuğundaki dolu veya çerçeveli düğme.
class OperationActionButton extends StatelessWidget {
  const OperationActionButton.filled({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
  }) : outlined = false;

  const OperationActionButton.outlined({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
  }) : outlined = true;

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  /// İşlem kaydedilirken düğme kapanır ve gösterge döner.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final onPressed = busy ? null : this.onPressed;
    final icon = busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          )
        : Icon(this.icon);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    const size = Size.fromHeight(50);
    const text = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
    return outlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              shape: shape,
              foregroundColor: AppBrand.primaryDark,
              side: const BorderSide(color: AppBrand.cardBorder),
              textStyle: text,
            ),
            icon: icon,
            label: Text(label),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: size,
              shape: shape,
              backgroundColor: AppBrand.primary,
              textStyle: text,
            ),
            icon: icon,
            label: Text(label),
          );
  }
}
