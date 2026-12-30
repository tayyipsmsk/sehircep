// P-14.4 – Cenaze Duyuruları ve duyuru ayrıntısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/funeral/notice_card.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';

enum _DayFilter {
  all('Tümü'),
  today('Bugün'),
  tomorrow('Yarın'),
  past('Son 7 gün');

  const _DayFilter(this.label);
  final String label;
}

/// Yakınlarının yayımladığı cenaze duyuruları: bugünkü ve yaklaşan törenler,
/// programı beklenenler ve son bir hafta. Giriş yapmadan görülebilir.
class DeathNoticesScreen extends StatefulWidget {
  const DeathNoticesScreen({super.key, this.manage = false});

  /// Sistem Yöneticisinin görünümü: son bir yılın duyuruları listelenir ve
  /// yanlış ya da uygunsuz olan kaldırılır.
  final bool manage;

  @override
  State<DeathNoticesScreen> createState() => _DeathNoticesScreenState();
}

class _DeathNoticesScreenState extends State<DeathNoticesScreen> {
  late final LiveData<List<DeathNotice>> _notices;
  _DayFilter _filter = _DayFilter.all;
  String _query = '';

  /// Kaldırılmakta olan duyurunun kimliği.
  String? _removing;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final since = DateTime(
      now.year,
      now.month,
      now.day - (widget.manage ? 365 : 7),
    );
    _notices = LiveData(
      () => DeathNoticeRepository.instance.watchRecent(since: since),
    );
  }

  @override
  void dispose() {
    _notices.dispose();
    super.dispose();
  }

  Future<void> _remove(DeathNotice notice) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmNoticeRemoval(context, notice);
    if (!mounted || !confirmed) return;
    setState(() => _removing = notice.id);
    var message = 'Cenaze duyurusu kaldırıldı.';
    try {
      await DeathNoticeRepository.instance.remove(notice.id);
    } on AppFailure catch (failure) {
      message = failure.message;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (mounted) setState(() => _removing = null);
  }

  /// Önce bugünkü ve yaklaşan törenler, sonra programı beklenen duyurular, en
  /// sonda geçmiştekiler (yakından uzağa).
  List<DeathNotice> _visible(List<DeathNotice> all, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final query = searchKey(_query);
    final pending = <DeathNotice>[];
    final coming = <(DateTime, DeathNotice)>[];
    final past = <(DateTime, DeathNotice)>[];
    for (final notice in all) {
      final plan = notice.plan;
      final text =
          '${notice.name} ${plan?.mosque ?? ''} '
          '${plan?.cemetery.name ?? ''} ${notice.condolence}';
      if (!searchKey(text).contains(query)) continue;
      if (plan == null) {
        pending.add(notice);
      } else {
        (plan.at.isBefore(today) ? past : coming).add((plan.at, notice));
      }
    }
    coming.sort((a, b) => a.$1.compareTo(b.$1));
    past.sort((a, b) => b.$1.compareTo(a.$1));
    return [
      if (_filter != _DayFilter.past)
        for (final (at, notice) in coming)
          if (_filter == _DayFilter.all || nearDay(at, now) == _filter.label)
            notice,
      if (_filter == _DayFilter.all) ...pending,
      if (_filter == _DayFilter.all || _filter == _DayFilter.past)
        for (final (_, notice) in past) notice,
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(noticesTitle),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: _notices,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'İsim, cami veya mezarlık ara',
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                    filled: true,
                    fillColor: AppBrand.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppBrand.cardBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final filter in _DayFilter.values)
                      AppChoiceChip(
                        label: widget.manage && filter == _DayFilter.past
                            ? 'Geçmiş'
                            : filter.label,
                        selected: _filter == filter,
                        onSelected: () => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                ..._content(),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppBrand.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.manage
                            ? 'Kaldırılan duyuru geri getirilemez; varsa mezar '
                                  'yeri kaydı da silinir. Duyuruyu yayımlayana '
                                  'bildirim gitmez.'
                            : 'Duyuruları vefat edenlerin yakınları yayımlar; '
                                  'program değişirse duyuru da yenilenir.',
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content() {
    final all = _notices.value;
    if (all == null) {
      return [
        if (_notices.error case final message?)
          ErrorRetryView(message: message, onRetry: _notices.retry)
        else
          const LoadingView(message: 'Duyurular yükleniyor…'),
      ];
    }
    final now = DateTime.now();
    final visible = _visible(all, now);
    return [
      if (_notices.error case final message?)
        ErrorBanner(message: message, onRetry: _notices.retry),
      if (all.isEmpty)
        EmptyStateView(
          icon: Icons.feed_outlined,
          title: 'Yayında cenaze duyurusu yok',
          message: widget.manage
              ? 'Son bir yıla ve önümüzdeki günlere ait duyuru bulunmuyor.'
              : 'Son bir haftaya ve önümüzdeki günlere ait duyuru bulunmuyor.',
        )
      else if (visible.isEmpty)
        const EmptyStateView(
          icon: Icons.feed_outlined,
          title: 'Duyuru bulunamadı',
          message:
              'Seçtiğiniz tarihte veya aramanıza uygun cenaze duyurusu yok.',
        )
      else
        for (final notice in visible)
          NoticeCard(
            notice,
            key: ValueKey(notice.id),
            now: now,
            manage: widget.manage,
            onRemove: _removing == null ? () => _remove(notice) : null,
            onUpdate: notice.ownerId == SessionStore.instance.user?.id
                ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DeathNoticeDetailScreen(
                        noticeId: notice.id,
                        initial: notice,
                      ),
                    ),
                  )
                : null,
          ),
    ];
  }
}
