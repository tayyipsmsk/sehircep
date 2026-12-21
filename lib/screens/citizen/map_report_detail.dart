import 'package:flutter/material.dart';

import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

const _teal = AppBrand.primaryDark;

/// Haritadaki ve İşlemlerim'deki bildirimlerin ayrıntı ve çözüm görünümü.
class MapReportDetailScreen extends StatefulWidget {
  const MapReportDetailScreen({
    super.key,
    required this.title,
    required this.address,
    this.category,
    required this.status,
    required this.isResolved,
    required this.count,
    required this.selected,
    required this.onToggle,
    required this.onDirections,
    this.isDraft = false,
    this.note,
    this.dateLabel,
    this.previousReportTitle,
  });

  final String title;
  final String address;
  final String? category;
  final String status;
  final bool isResolved;
  final int? count;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onDirections;

  /// Vatandaşın kendi oluşturduğu bildirim; destekleme ve yol tarifi
  /// düğmeleri gösterilmez.
  final bool isDraft;
  final String? note;
  final String? dateLabel;
  final String? previousReportTitle;

  @override
  State<MapReportDetailScreen> createState() => _MapReportDetailScreenState();
}

class _MapReportDetailScreenState extends State<MapReportDetailScreen> {
  late bool _selected = widget.selected;

  void _toggle() => requireSignIn(
    context,
    reason: SignInReason.support,
    action: () {
      setState(() => _selected = !_selected);
      widget.onToggle();
    },
  );

  @override
  Widget build(BuildContext context) {
    final resolved = widget.isResolved;
    final count = widget.count == null
        ? null
        : widget.count! + (_selected ? 1 : 0);
    final details = [
      if (widget.category != null)
        (Icons.category_outlined, 'Kategori', widget.category!),
      if (widget.dateLabel != null)
        (Icons.event_outlined, 'Oluşturulma', widget.dateLabel!),
      if (widget.previousReportTitle != null)
        (Icons.history_rounded, 'Önceki bildirim', widget.previousReportTitle!),
    ];
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: Text(
          resolved ? 'Çözüm Detayı' : 'Bildirim Detayı',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppBrand.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      if (resolved)
                        const Row(
                          children: [
                            Expanded(
                              child: _PhotoPlaceholder(
                                label: 'Öncesi',
                                height: 200,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _PhotoPlaceholder(
                                label: 'Sonrası',
                                height: 200,
                                after: true,
                              ),
                            ),
                          ],
                        )
                      else
                        const _PhotoPlaceholder(
                          label: 'Bildirim fotoğrafı',
                          height: 190,
                        ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ReportStatusChip(widget.status),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 23,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: AppBrand.muted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.address,
                              style: const TextStyle(
                                color: AppBrand.muted,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (details.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _Card(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          child: Column(
                            children: [
                              for (final (index, (icon, label, value))
                                  in details.indexed) ...[
                                if (index > 0)
                                  const Divider(
                                    height: 1,
                                    color: AppBrand.cardBorder,
                                  ),
                                _DetailRow(
                                  icon: icon,
                                  label: label,
                                  value: value,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _NoteCard(resolved: resolved, note: widget.note),
                      const SizedBox(height: 24),
                      const Text(
                        'Süreç Takibi',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Timeline(
                        stage: resolved
                            ? 3
                            : widget.status == 'İnceleniyor' ||
                                  widget.status == 'Saha ekibine atandı'
                            ? 2
                            : 1,
                        reviewLabel: widget.status == 'Saha ekibine atandı'
                            ? 'Saha ekibine atandı'
                            : 'İlgili birim inceliyor',
                        receivedLabel: widget.dateLabel == null
                            ? 'Bildirim kaydedildi'
                            : '${widget.dateLabel} tarihinde kaydedildi',
                      ),
                    ],
                  ),
                ),
                if (!widget.isDraft)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    decoration: const BoxDecoration(
                      color: AppBrand.card,
                      border: Border(
                        top: BorderSide(color: AppBrand.cardBorder),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _toggle,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _teal,
                                  minimumSize: const Size(0, 48),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                icon: Icon(
                                  resolved
                                      ? (_selected
                                            ? Icons.favorite
                                            : Icons.favorite_border)
                                      : (_selected
                                            ? Icons.thumb_up_alt
                                            : Icons.thumb_up_alt_outlined),
                                  size: 19,
                                ),
                                label: FittedBox(
                                  child: Text(
                                    resolved
                                        ? '${_selected ? 'Beğenildi' : 'Beğen'}${count == null ? '' : ' ($count)'}'
                                        : '${_selected ? 'Desteklendi' : 'Destekle'}${count == null ? '' : ' ($count)'}',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: widget.onDirections,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                  shape: const StadiumBorder(),
                                  foregroundColor: _teal,
                                  side: const BorderSide(color: _teal),
                                ),
                                icon: const Icon(
                                  Icons.directions_outlined,
                                  size: 19,
                                ),
                                label: const FittedBox(
                                  child: Text('Yol Tarifi'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (resolved && widget.category != null)
                          TextButton(
                            onPressed: () => requireSignIn(
                              context,
                              reason: SignInReason.report,
                              action: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => InfrastructureReportScreen(
                                    previousReportTitle: widget.title,
                                    previousReportAddress: widget.address,
                                    previousReportCategory: widget.category,
                                  ),
                                ),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppBrand.muted,
                              visualDensity: VisualDensity.compact,
                            ),
                            child: const Text(
                              'Sorun devam ediyorsa bildir',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: child,
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.label,
    required this.height,
    this.after = false,
  });
  final String label;
  final double height;
  final bool after;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFFDCE8E6),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Stack(
      children: [
        const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_outlined, color: _teal, size: 40),
              SizedBox(height: 6),
              Text(
                'Fotoğraf henüz yok',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppBrand.muted),
              ),
            ],
          ),
        ),
        Positioned(
          left: 10,
          top: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: after
                  ? reportStatusColor('Çözüldü')
                  : const Color(0xFF526563),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        Icon(icon, size: 20, color: _teal),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(color: AppBrand.muted, fontSize: 13),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.resolved, this.note});
  final bool resolved;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final hasNote = note != null && note!.isNotEmpty;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                resolved ? Icons.engineering_outlined : Icons.notes_rounded,
                size: 20,
                color: _teal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  resolved ? 'Ekip Çözüm Notu' : 'Vatandaş Açıklaması',
                  style: const TextStyle(
                    color: _teal,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hasNote
                ? note!
                : resolved
                ? 'Çözüm notu eklenmemiş.'
                : 'Açıklama eklenmemiş.',
            style: TextStyle(
              color: hasNote ? AppBrand.ink : AppBrand.muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Alındı → İnceleniyor → Çözüldü adımları. [stage] tamamlanan adım sayısıdır.
class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.stage,
    required this.reviewLabel,
    required this.receivedLabel,
  });
  final int stage;
  final String reviewLabel;
  final String receivedLabel;

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('Bildirim Alındı', receivedLabel),
      ('İnceleniyor', stage >= 2 ? reviewLabel : 'Bekleniyor'),
      ('Çözüldü', stage >= 3 ? 'Sorun giderildi' : 'Bekleniyor'),
    ];
    return _Card(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 2),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _TimelineStep(
              title: steps[i].$1,
              subtitle: steps[i].$2,
              done: i < stage,
              current: stage == 2 && i == 1,
              last: i == steps.length - 1,
              lineDone: i + 1 < stage,
            ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.current,
    required this.last,
    required this.lineDone,
  });
  final String title;
  final String subtitle;
  final bool done;
  final bool current;
  final bool last;
  final bool lineDone;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? (current ? reportStatusColor('İnceleniyor') : _teal)
        : AppBrand.cardBorder;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: color,
                  child: Icon(
                    done && !current ? Icons.check : Icons.circle,
                    color: Colors.white,
                    size: done && !current ? 15 : 8,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: lineDone ? _teal : AppBrand.cardBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: done ? AppBrand.ink : AppBrand.muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
