// P-14.4 – Cenaze Duyuruları ve duyuru ayrıntısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Vatandaşın kendi cenaze duyuruları. Cenaze Hizmetleri ekranının sonunda durur;
/// programı ve mezar yerini eklemek için duyuru buradan açılır.
class OwnNotices extends StatefulWidget {
  const OwnNotices({
    super.key,
    required this.ownerId,
    required this.placeholder,
  });

  final String ownerId;

  /// Henüz duyurusu olmayan vatandaşa gösterilen bölüm.
  final Widget placeholder;

  @override
  State<OwnNotices> createState() => _OwnNoticesState();
}

class _OwnNoticesState extends State<OwnNotices> {
  /// Burada gösterilen en fazla duyuru; tamamı İşlemlerim ekranındadır.
  static const _shown = 3;

  late final _notices = LiveData(
    () => DeathNoticeRepository.instance.watchOwned(widget.ownerId),
  );

  @override
  void dispose() {
    _notices.dispose();
    super.dispose();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  /// Duyuruda sırada ne olduğu.
  static String _nextStep(DeathNotice notice, DateTime now) {
    final plan = notice.plan;
    if (plan == null) return 'Belli olunca cenaze programını ekleyin.';
    if (notice.graveLocation != null) return 'Mezar yeri haritada işaretli.';
    return notice.canSaveGrave(now)
        ? 'Mezar yerini haritada işaretleyin.'
        : 'Mezar yerini ${longDate(plan.at)} gününden itibaren '
              'işaretlersiniz.';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _notices,
    builder: (context, _) {
      final error = _notices.error;
      if (error != null) {
        return ErrorBanner(message: error, onRetry: _notices.retry);
      }
      final all = _notices.value;
      if (all == null) return const SizedBox.shrink();
      if (all.isEmpty) return widget.placeholder;
      final now = DateTime.now();
      // Önce eklenecek bilgisi olanlar.
      final ordered = [
        for (final done in [false, true])
          for (final notice in all)
            if ((notice.graveLocation != null) == done) notice,
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Bildirdiğim Vefatlar',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (all.length > _shown)
                TextButton(
                  onPressed: () => _push(const MyRequestsScreen(initialTab: 1)),
                  style: TextButton.styleFrom(foregroundColor: funeralTeal),
                  child: Text('Tümü (${all.length})'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final notice in ordered.take(_shown))
            ServiceCard(
              icon: Icons.edit_calendar_outlined,
              title: notice.name,
              subtitle: _nextStep(notice, now),
              status: ReportStatusChip(notice.stage.label),
              onTap: () => _push(
                DeathNoticeDetailScreen(noticeId: notice.id, initial: notice),
              ),
            ),
        ],
      );
    },
  );
}
