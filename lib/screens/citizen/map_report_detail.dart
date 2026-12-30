// P-10.3 – Bildirim ayrıntısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/report_photo_view.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

const _teal = AppBrand.primaryDark;
const _cancelColor = Color(0xFFB3261E);

/// Bir arıza bildiriminin ayrıntı ve çözüm görünümü. Harita, İşlemlerim ve
/// Bildirimler ekranlarından açılır; durum değiştikçe kendini yeniler.
class MapReportDetailScreen extends StatefulWidget {
  const MapReportDetailScreen({
    super.key,
    required this.reportId,
    this.initial,
  });

  final String reportId;

  /// Açan ekranda bulunan kayıt; güncel hali gelene kadar gösterilir.
  final Report? initial;

  @override
  State<MapReportDetailScreen> createState() => _MapReportDetailScreenState();
}

class _MapReportDetailScreenState extends State<MapReportDetailScreen> {
  late final _live = LiveData(
    () => ReportRepository.instance.watchOne(widget.reportId),
  );
  late final _changes = Listenable.merge([_live, CitizenFeedStore.instance]);

  /// İptal kaydedilirken düğme kapalıdır.
  bool _cancelling = false;

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  void _toggle(Report report) => requireSignIn(
    context,
    reason: SignInReason.support,
    permission: Permission.supportReports,
    action: () async {
      final error = await CitizenFeedStore.instance.toggleReaction(report);
      if (error == null || !mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    },
  );

  /// Onay alındıktan sonra vatandaşın kendi bildirimini iptal eder. Bu sırada
  /// ekip atandıysa işlem uygulanmaz, nedeni gösterilir.
  Future<void> _cancel(Report report) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppBrand.card,
        surfaceTintColor: Colors.transparent,
        title: const Text('Bildirim iptal edilsin mi?'),
        content: const Text(
          'Bildiriminiz haritadan ve belediyenin listesinden kalkar, '
          'İşlemlerim ekranında iptal edilmiş olarak kalır. Bu işlem geri '
          'alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _cancelColor),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    setState(() => _cancelling = true);
    var message = 'Bildiriminiz iptal edildi.';
    try {
      await ReportRepository.instance.apply(
        ReportTransition.cancel(reportId: report.id, actorId: report.ownerId),
      );
    } on AppFailure catch (failure) {
      message = _live.value?.canCancel ?? true
          ? failure.message
          : 'Bildiriminize ekip atandığı için iptal edilemedi.';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) setState(() => _cancelling = false);
  }

  void _reportAgain(Report report) => requireSignIn(
    context,
    reason: SignInReason.report,
    permission: Permission.createRequests,
    action: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InfrastructureReportScreen(previous: report),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _changes,
    builder: (context, _) {
      final settled = !_live.loading && _live.error == null;
      final report = settled ? _live.value : _live.value ?? widget.initial;
      return Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          title: Text(
            report?.isResolved ?? false ? 'Çözüm Detayı' : 'Bildirim Detayı',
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
              child: report != null
                  ? _buildReport(report)
                  : settled
                  ? const EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'Bildirim bulunamadı',
                      message: 'Bu bildirim kaldırılmış olabilir.',
                    )
                  : _live.error != null
                  ? ErrorRetryView(message: _live.error!, onRetry: _live.retry)
                  : const LoadingView(message: 'Bildirim yükleniyor…'),
            ),
          ),
        ),
      );
    },
  );

  Widget _buildReport(Report report) {
    final own = report.ownerId == SessionStore.instance.user?.id;
    final resolved = report.isResolved;
    final details = [
      (Icons.category_outlined, 'Kategori', report.category),
      (Icons.event_outlined, 'Oluşturulma', fullDate(report.createdAt)),
      if (report.completedAt case final date?)
        (Icons.event_available_outlined, 'Çözülme', fullDate(date)),
      if (report.previousReportTitle case final title?)
        (Icons.history_rounded, 'Önceki bildirim', title),
    ];
    return Column(
      children: [
        if (_live.error case final message?)
          ErrorBanner(message: message, onRetry: _live.retry),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (resolved)
                Row(
                  children: [
                    Expanded(
                      child: ReportPhotoView(
                        reportId: report.id,
                        kind: ReportPhotoKind.before,
                        available: report.hasPhoto,
                        label: 'Öncesi',
                        height: 200,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ReportPhotoView(
                        reportId: report.id,
                        kind: ReportPhotoKind.after,
                        available: report.hasAfterPhoto,
                        label: 'Sonrası',
                        status: report.status,
                        height: 200,
                      ),
                    ),
                  ],
                )
              else
                ReportPhotoView(
                  reportId: report.id,
                  kind: ReportPhotoKind.before,
                  available: report.hasPhoto,
                  label: 'Bildirim fotoğrafı',
                  height: 190,
                ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: ReportStatusChip(report.statusLabel(own: own)),
              ),
              const SizedBox(height: 8),
              Text(
                report.title,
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
                      report.address,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              MapPreview(point: report.location, height: 130),
              const SizedBox(height: 12),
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
                        const Divider(height: 1, color: AppBrand.cardBorder),
                      _DetailRow(icon: icon, label: label, value: value),
                    ],
                  ],
                ),
              ),
              if (resolved) ...[
                const SizedBox(height: 12),
                _NoteCard(resolved: true, note: report.resolutionNote),
              ],
              if (!resolved || report.note.isNotEmpty) ...[
                const SizedBox(height: 12),
                _NoteCard(resolved: false, note: report.note),
              ],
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
                stage: report.stage.index + 1,
                cancelledLabel: !report.isCancelled
                    ? null
                    : own
                    ? 'Bildirimi siz iptal ettiniz'
                    : 'Bildirimi yapan kişi iptal etti',
                reviewLabel: switch (report.status) {
                  OperationStatus.assigned => 'Saha ekibine atandı',
                  OperationStatus.inProgress => 'Saha ekibi çalışıyor',
                  OperationStatus.awaitingApproval =>
                    'Çalışma bitti, birim onayı bekleniyor',
                  _ => 'İlgili birim inceledi',
                },
                receivedLabel:
                    '${fullDate(report.createdAt)} tarihinde kaydedildi',
              ),
              if (own && report.canCancel) ...[
                const SizedBox(height: 12),
                Center(
                  child: TextButton.icon(
                    onPressed: _cancelling
                        ? null
                        : () => requireSignIn(
                            context,
                            reason: SignInReason.report,
                            permission: Permission.createRequests,
                            action: () => _cancel(report),
                          ),
                    style: TextButton.styleFrom(foregroundColor: _cancelColor),
                    icon: const Icon(Icons.cancel_outlined, size: 19),
                    label: const Text('Bildirimi İptal Et'),
                  ),
                ),
                const Text(
                  'Ekip görevlendirilene kadar iptal edebilirsiniz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
        // Kişi kendi açık bildirimini, kimse iptal edilen bildirimi
        // destekleyemez; çubuk gösterilmez.
        if (!report.isCancelled && (!own || resolved)) _buildActions(report),
      ],
    );
  }

  Widget _buildActions(Report report) {
    final feed = CitizenFeedStore.instance;
    final reacted = feed.hasReacted(report);
    final resolved = report.isResolved;
    final count = report.countOf(report.reaction);
    final label = resolved
        ? (reacted ? 'Beğenildi' : 'Beğen')
        : (reacted ? 'Desteklendi' : 'Destekle');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      decoration: const BoxDecoration(
        color: AppBrand.card,
        border: Border(top: BorderSide(color: AppBrand.cardBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: feed.isPending(report)
                      ? null
                      : () => _toggle(report),
                  style: FilledButton.styleFrom(
                    backgroundColor: _teal,
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    resolved
                        ? (reacted ? Icons.favorite : Icons.favorite_border)
                        : (reacted
                              ? Icons.thumb_up_alt
                              : Icons.thumb_up_alt_outlined),
                    size: 19,
                  ),
                  label: FittedBox(child: Text('$label ($count)')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => openDirections(context, report.location),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                    foregroundColor: _teal,
                    side: const BorderSide(color: _teal),
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 19),
                  label: const FittedBox(child: Text('Yol Tarifi')),
                ),
              ),
            ],
          ),
          if (resolved)
            TextButton(
              onPressed: () => _reportAgain(report),
              style: TextButton.styleFrom(
                foregroundColor: AppBrand.muted,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text(
                'Sorun devam ediyorsa bildir',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ),
        ],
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
  const _NoteCard({required this.resolved, required this.note});
  final bool resolved;
  final String note;

  @override
  Widget build(BuildContext context) {
    final hasNote = note.isNotEmpty;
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
                ? note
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
/// [cancelledLabel] verilirse süreç, alındıktan sonra iptalle biter.
class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.stage,
    required this.reviewLabel,
    required this.receivedLabel,
    this.cancelledLabel,
  });
  final int stage;
  final String reviewLabel;
  final String receivedLabel;
  final String? cancelledLabel;

  @override
  Widget build(BuildContext context) {
    final cancelled = cancelledLabel;
    final steps = [
      ('Bildirim Alındı', receivedLabel),
      if (cancelled != null)
        ('İptal Edildi', cancelled)
      else ...[
        ('İnceleniyor', stage >= 2 ? reviewLabel : 'Bekleniyor'),
        ('Çözüldü', stage >= 3 ? 'Sorun giderildi' : 'Bekleniyor'),
      ],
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
              cancelled: cancelled != null && i == 1,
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
    required this.cancelled,
    required this.last,
    required this.lineDone,
  });
  final String title;
  final String subtitle;
  final bool done;
  final bool current;
  final bool cancelled;
  final bool last;
  final bool lineDone;

  @override
  Widget build(BuildContext context) {
    final color = cancelled
        ? AppBrand.muted
        : done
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
                    cancelled
                        ? Icons.close
                        : done && !current
                        ? Icons.check
                        : Icons.circle,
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
