import 'package:flutter/material.dart';

import 'package:kentbag/core/auth_gate.dart';
import 'package:kentbag/screens/citizen/infrastructure_report.dart';

const _teal = Color(0xFF07575E);
const _green = Color(0xFF399B67);
const _muted = Color(0xFF718180);

/// Haritadaki örnek kayıtlar için ayrıntı ve çözüm görünümü.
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: Text(
          resolved ? 'Çözüm Detayı' : 'Bildirim Detayı',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF193939),
            fontWeight: FontWeight.w800,
            fontSize: 21,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                'ŞEHİR',
                style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                    children: [
                      if (resolved)
                        const Row(
                          children: [
                            Expanded(
                              child: _PhotoPlaceholder(
                                label: 'Öncesi',
                                height: 230,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _PhotoPlaceholder(
                                label: 'Sonrası',
                                height: 230,
                                after: true,
                              ),
                            ),
                          ],
                        )
                      else
                        const _PhotoPlaceholder(
                          label: 'Bildirim fotoğrafı',
                          height: 180,
                        ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              widget.address,
                              style: const TextStyle(
                                color: Color(0xFF405755),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusBadge(
                            status: widget.status,
                            resolved: resolved,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 23,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.isDraft
                            ? 'Demo bildirim belediye sistemine iletilmedi.'
                            : resolved
                            ? 'Örnek kayıt · tamamlanma zamanı mevcut değil'
                            : 'Örnek kayıt · mesafe hesaplanmadı',
                        style: const TextStyle(fontSize: 13, color: _muted),
                      ),
                      const SizedBox(height: 20),
                      if (widget.category != null) ...[
                        Text(
                          'Kategori: ${widget.category}',
                          style: const TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (widget.dateLabel != null) ...[
                        Text(
                          'Oluşturulma: ${widget.dateLabel}',
                          style: const TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (widget.previousReportTitle != null) ...[
                        Text(
                          'Önceki bildirim: ${widget.previousReportTitle}',
                          style: const TextStyle(color: _muted),
                        ),
                        const SizedBox(height: 8),
                      ],
                      _NoteCard(resolved: resolved, note: widget.note),
                      const SizedBox(height: 24),
                      if (widget.isDraft) ...[
                        const Text(
                          'Süreç Takibi',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const _TimelineStep(
                          icon: Icons.check,
                          color: _teal,
                          title: 'Taslak oluşturuldu',
                          subtitle: 'Belediyeye iletilmedi.',
                        ),
                      ] else if (resolved)
                        const _ResolvedTimeline()
                      else ...[
                        const Text(
                          'Süreç Takibi',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _OpenTimeline(
                          inProgress:
                              widget.status == 'İnceleniyor' ||
                              widget.status == 'Saha ekibine atandı',
                        ),
                      ],
                    ],
                  ),
                ),
                if (!widget.isDraft)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE8EEEE))),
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
                                  minimumSize: const Size(0, 46),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                ),
                                icon: Icon(
                                  resolved
                                      ? (_selected
                                            ? Icons.favorite
                                            : Icons.favorite_border)
                                      : Icons.arrow_drop_up_rounded,
                                  size: 20,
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
                              child: OutlinedButton(
                                onPressed: widget.onDirections,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 46),
                                  foregroundColor: _teal,
                                  side: const BorderSide(color: _teal),
                                ),
                                child: const FittedBox(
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
                              foregroundColor: _muted,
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
      borderRadius: BorderRadius.circular(16),
    ),
    child: Stack(
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.image_outlined, color: _teal, size: 40),
              const SizedBox(height: 6),
              Text(
                'Fotoğraf henüz yok',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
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
              color: after ? _green : const Color(0xFF526563),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ),
      ],
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.resolved});
  final String status;
  final bool resolved;
  @override
  Widget build(BuildContext context) {
    final color = resolved
        ? _green
        : status == 'Açık'
        ? const Color(0xFFC44843)
        : const Color(0xFFAE7D00);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.resolved, this.note});
  final bool resolved;
  final String? note;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE3E9E8)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x12000000),
          blurRadius: 10,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          resolved ? 'Ekip Çözüm Notu' : 'Vatandaş Açıklaması',
          style: const TextStyle(
            color: _teal,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          note != null && note!.isNotEmpty
              ? note!
              : resolved
              ? 'Bu örnek kayıt için çözüm notu henüz yok.'
              : 'Bu örnek kayıt için açıklama henüz yok.',
          style: const TextStyle(height: 1.4),
        ),
      ],
    ),
  );
}

class _OpenTimeline extends StatelessWidget {
  const _OpenTimeline({required this.inProgress});
  final bool inProgress;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _TimelineStep(
        icon: Icons.check,
        color: _teal,
        title: 'Bildirim Alındı',
        subtitle: 'Örnek bildirim',
        lineColor: inProgress ? _teal : const Color(0xFFD2DADA),
      ),
      _TimelineStep(
        icon: Icons.circle_outlined,
        color: inProgress ? const Color(0xFFBE9000) : const Color(0xFFB9C4C3),
        title: 'İnceleniyor',
        subtitle: inProgress ? 'İlgili birim incelemesinde' : 'Bekleniyor',
        lineColor: const Color(0xFFD2DADA),
      ),
      const _TimelineStep(
        icon: Icons.circle,
        color: Color(0xFFCCD5D4),
        title: 'Çözüldü',
        subtitle: 'Bekleniyor',
      ),
    ],
  );
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.lineColor,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Color? lineColor;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 34,
          child: Column(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 15),
              ),
              if (lineColor != null)
                Expanded(child: Container(width: 2, color: lineColor)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ResolvedTimeline extends StatelessWidget {
  const _ResolvedTimeline();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) Expanded(child: Container(height: 3, color: _green)),
            const CircleAvatar(
              radius: 12,
              backgroundColor: _green,
              child: Icon(Icons.check, color: Colors.white, size: 16),
            ),
          ],
        ],
      ),
      const SizedBox(height: 8),
      const Row(
        children: [
          Expanded(
            child: Text(
              'Bildirim Alındı',
              textAlign: TextAlign.left,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
            ),
          ),
          Expanded(
            child: Text(
              'İncelendi',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
            ),
          ),
          Expanded(
            child: Text(
              'Çözüldü',
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
            ),
          ),
        ],
      ),
    ],
  );
}
