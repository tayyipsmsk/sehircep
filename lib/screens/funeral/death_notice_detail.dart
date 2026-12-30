// P-14.4 – Cenaze Duyuruları ve duyuru ayrıntısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/citizen/location_picker_screen.dart';
import 'package:sehircep/screens/funeral/death_notice_plan.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/screens/funeral/notice_card.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Cenaze duyurusunun ayrıntısı. Bildiren kişi, belli olmayan cenaze programını
/// ve defin sonrası mezar yerini buradan ekler, duyuruyu buradan kaldırır;
/// başkası yalnızca okur ve paylaşır.
class DeathNoticeDetailScreen extends StatefulWidget {
  const DeathNoticeDetailScreen({
    super.key,
    required this.noticeId,
    this.initial,
  });

  final String noticeId;

  /// Açan ekranda bulunan kayıt; güncel hali gelene kadar gösterilir.
  final DeathNotice? initial;

  @override
  State<DeathNoticeDetailScreen> createState() =>
      _DeathNoticeDetailScreenState();
}

class _DeathNoticeDetailScreenState extends State<DeathNoticeDetailScreen> {
  late final _live = LiveData(
    () => DeathNoticeRepository.instance.watchOne(widget.noticeId),
  );

  /// Mezar yeri kaydedilirken ya da duyuru kaldırılırken düğmeler kapalıdır.
  bool _busy = false;

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  /// [action] başarılıysa [done] mesajını gösterir ve `true` döner.
  Future<bool> _run(
    Future<void> Function() action, {
    required String done,
  }) async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    setState(() => _busy = true);
    var message = done;
    var succeeded = true;
    try {
      await action();
    } on AppFailure catch (failure) {
      message = failure.message;
      succeeded = false;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) setState(() => _busy = false);
    return succeeded;
  }

  /// Duyuruyu yalnızca bildiren kişi değiştirir.
  static bool _isMine(DeathNotice? notice) =>
      notice != null && notice.ownerId == SessionStore.instance.user?.id;

  /// Duyuruyu değiştiren her işlem bildirim yetkisi ister.
  void _guarded(VoidCallback action) => requireSignIn(
    context,
    reason: SignInReason.funeral,
    permission: Permission.createRequests,
    action: action,
  );

  void _editPlan(DeathNotice notice) => _guarded(
    () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DeathNoticePlanScreen(notice: notice),
      ),
    ),
  );

  Future<void> _markGrave(DeathNotice notice, Cemetery cemetery) async {
    // Önceki mesaj haritadaki konum düğmesini kapatmasın.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final place = await Navigator.of(context).push<PickedPlace>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: notice.graveLocation ?? cemetery.location,
          title: 'Mezar Yerini İşaretleyin',
          hint:
              'Mezarın başındaysanız konum düğmesine dokunun; değilseniz '
              'haritayı kaydırıp iğneyi mezarın üzerine getirin.',
          action: 'Mezar Yerini Kaydet',
          zoom: 18,
          showAddress: false,
          check: cemetery.graveProblem,
        ),
      ),
    );
    if (place == null || !mounted) return;
    await _run(
      () => DeathNoticeRepository.instance.saveGrave(notice.id, place.point),
      done: 'Mezar yeri kaydedildi.',
    );
  }

  Future<void> _remove(DeathNotice notice) async {
    final confirmed = await confirmNoticeRemoval(context, notice);
    if (!mounted || !confirmed) return;
    final navigator = Navigator.of(context);
    final removed = await _run(
      () => DeathNoticeRepository.instance.remove(notice.id),
      done: 'Cenaze duyurusu kaldırıldı.',
    );
    if (removed && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _live,
    builder: (context, _) {
      final waiting = _live.loading || _live.error != null;
      final notice = _live.value ?? (waiting ? widget.initial : null);
      return Scaffold(
        backgroundColor: AppBrand.background,
        appBar: screenAppBar(
          _isMine(notice) ? 'Vefat Bildirimi' : 'Cenaze Duyurusu',
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: notice == null
                  ? SingleChildScrollView(child: _placeholder())
                  : _content(notice),
            ),
          ),
        ),
        bottomNavigationBar: notice == null ? null : _actions(notice),
      );
    },
  );

  Widget _placeholder() {
    if (_live.loading) {
      return const LoadingView(message: 'Duyuru yükleniyor…');
    }
    if (_live.error case final message?) {
      return ErrorRetryView(message: message, onRetry: _live.retry);
    }
    return const EmptyStateView(
      icon: Icons.search_off_rounded,
      title: 'Bildirim bulunamadı',
      message: 'Bu duyuru kaldırılmış olabilir.',
    );
  }

  /// Bildirene sıradaki adımın düğmesi, herkese paylaşma.
  Widget _actions(DeathNotice notice) {
    final mine = _isMine(notice);
    final plan = notice.plan;
    final next = !mine
        ? null
        : plan == null
        ? (
            Icons.event_available_outlined,
            'Programı Ekle',
            () => _editPlan(notice),
          )
        : notice.graveLocation == null && notice.canSaveGrave(DateTime.now())
        ? (
            Icons.add_location_alt_outlined,
            'Mezar Yerini Kaydet',
            () => _guarded(() => _markGrave(notice, plan.cemetery)),
          )
        : null;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppBrand.card,
        border: Border(top: BorderSide(color: AppBrand.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mine &&
                  plan != null &&
                  notice.graveLocation == null &&
                  next == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_clock_outlined,
                        size: 18,
                        color: funeralTeal,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Mezar yerini işaretleme ${longDate(plan.at)} günü '
                          'burada açılır.',
                          style: const TextStyle(
                            color: AppBrand.ink,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  if (next case (final icon, final label, final onPressed)) ...[
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : onPressed,
                        style: FilledButton.styleFrom(
                          backgroundColor: funeralTeal,
                          minimumSize: const Size(0, 48),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: Icon(icon, size: 19),
                        label: FittedBox(child: Text(label)),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: Builder(
                      builder: (context) => OutlinedButton.icon(
                        onPressed: () => shareNotice(context, notice),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: funeralTeal,
                          side: const BorderSide(color: funeralTeal),
                          minimumSize: const Size(0, 48),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.share_outlined, size: 19),
                        label: FittedBox(
                          child: Text(
                            next == null ? 'Duyuruyu Paylaş' : 'Paylaş',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(DeathNotice notice) {
    final mine = _isMine(notice);
    final plan = notice.plan;
    final grave = notice.graveLocation;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        if (_live.error case final message?)
          ErrorBanner(message: message, onRetry: _live.retry),
        Align(
          alignment: Alignment.centerLeft,
          child: ReportStatusChip(notice.stage.label),
        ),
        const SizedBox(height: 8),
        Text(
          notice.name,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 23,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          mine
              ? 'Duyuru, $noticesTitle ekranında herkese açık.'
              : 'Bu duyuruyu vefat edenin yakınları yayımladı.',
          style: const TextStyle(color: AppBrand.muted),
        ),
        const SizedBox(height: 16),
        if (plan != null && grave != null) ...[
          GravePlacePanel(
            location: grave,
            cemetery: plan.cemetery,
            onEdit: _busy || !mine
                ? null
                : () => _guarded(() => _markGrave(notice, plan.cemetery)),
          ),
          const SizedBox(height: 12),
        ],
        if (plan != null)
          FuneralPlanPanel(
            plan: plan,
            showMap: grave == null,
            onEdit: mine && grave == null ? () => _editPlan(notice) : null,
          )
        else
          AppPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FuneralPanelTitle('Cenaze Programı'),
                const SizedBox(height: 6),
                Text(
                  mine
                      ? 'Henüz belli değil. Namazın saati ve yeri kesinleşince '
                            'ekleyin; duyurunuz hemen yenilenir.'
                      : 'Henüz belli değil. Belli olunca burada yazacak.',
                  style: const TextStyle(color: AppBrand.muted, height: 1.4),
                ),
              ],
            ),
          ),
        if (notice.condolence.isNotEmpty) ...[
          const SizedBox(height: 12),
          AppPanel(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: InfoRow(
              icon: Icons.home_outlined,
              label: 'Taziye adresi',
              value: notice.condolence,
            ),
          ),
        ],
        if (mine) ..._ownerSection(notice),
      ],
    );
  }

  /// Bildirenin süreç takibi ve duyuruyu kaldırma düğmesi.
  List<Widget> _ownerSection(DeathNotice notice) {
    final plan = notice.plan;
    final grave = notice.graveLocation;
    return [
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
      AppPanel(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 2),
        child: Column(
          children: [
            _TimelineStep(
              title: 'Duyuru Yayımlandı',
              subtitle: dateAndTime(notice.createdAt),
              done: true,
              lineDone: plan != null,
              last: false,
            ),
            _TimelineStep(
              title: 'Cenaze Programı',
              subtitle: plan == null
                  ? 'Belli olunca siz ekleyeceksiniz.'
                  : dateAndTime(plan.at),
              done: plan != null,
              lineDone: grave != null,
              last: false,
            ),
            _TimelineStep(
              title: 'Mezar Yeri',
              subtitle: grave != null
                  ? 'Haritada işaretlendi, Mezar Yeri Bul ekranında aranabilir.'
                  : plan == null
                  ? 'Program eklendikten sonra, cenaze günü işaretlersiniz.'
                  : 'Cenaze gününden itibaren haritada siz işaretlersiniz.',
              done: grave != null,
              lineDone: false,
              last: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: TextButton.icon(
          onPressed: _busy ? null : () => _guarded(() => _remove(notice)),
          style: TextButton.styleFrom(foregroundColor: noticeRemoveColor),
          icon: const Icon(Icons.delete_outline_rounded, size: 19),
          label: const Text('Duyuruyu Kaldır'),
        ),
      ),
    ];
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.lineDone,
    required this.last,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool lineDone;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 26,
          child: Column(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: done ? funeralTeal : AppBrand.cardBorder,
                child: Icon(
                  done ? Icons.check : Icons.circle,
                  color: Colors.white,
                  size: done ? 15 : 8,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: lineDone ? funeralTeal : AppBrand.cardBorder,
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
                  style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
