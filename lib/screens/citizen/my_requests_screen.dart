// P-10.4 – İşlemlerim

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart';
import 'package:sehircep/screens/citizen/citizen_map.dart';
import 'package:sehircep/screens/citizen/infrastructure_report.dart';
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/report_category_icon.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

const _teal = AppBrand.primaryDark;

/// Vatandaşın kendi arıza ve vefat bildirimleri.
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key, this.initialTab = 0});

  /// 0: arıza bildirimleri, 1: vefat bildirimleri.
  final int initialTab;

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  /// `null`: tüm durumlar.
  ReportStage? _filter;
  LiveData<List<Report>>? _reports;
  LiveData<List<DeathNotice>>? _notices;

  @override
  void initState() {
    super.initState();
    if (SessionStore.instance.user?.id case final userId?) {
      _reports = LiveData(() => ReportRepository.instance.watchOwned(userId));
      _notices = LiveData(
        () => DeathNoticeRepository.instance.watchOwned(userId),
      );
    }
  }

  @override
  void dispose() {
    _reports?.dispose();
    _notices?.dispose();
    super.dispose();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          title: const Text(
            'İşlemlerim',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              height: 46,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppBrand.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppBrand.cardBorder),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: _teal,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppBrand.ink,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: 'Arıza Bildirimleri'),
                  Tab(text: 'Vefat Bildirimleri'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            if (_reports case final reports?)
              ListenableBuilder(
                listenable: reports,
                builder: (context, _) => _buildReports(reports),
              )
            else
              const SizedBox.shrink(),
            if (_notices case final notices?)
              ListenableBuilder(
                listenable: notices,
                builder: (context, _) => _buildNotices(notices),
              )
            else
              const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
            child: Row(
              children: [
                _MyRequestsNavItem(
                  icon: Icons.home_outlined,
                  label: 'Ana sayfa',
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const CitizenHomeScreen(),
                    ),
                    (route) => false,
                  ),
                ),
                _MyRequestsNavItem(
                  icon: Icons.map_outlined,
                  label: 'Harita',
                  onTap: () => _push(const CitizenMapScreen()),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: _teal,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => requireSignIn(
                            context,
                            reason: SignInReason.report,
                            permission: Permission.createRequests,
                            action: () =>
                                _push(const InfrastructureReportScreen()),
                          ),
                          child: const SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.add_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Arıza Bildir',
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                _MyRequestsNavItem(
                  icon: Icons.format_list_bulleted_rounded,
                  label: 'İşlemlerim',
                  selected: true,
                  onTap: () {},
                ),
                _MyRequestsNavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profil',
                  onTap: () {
                    final name = SessionStore.instance.user?.name ?? '';
                    _push(
                      ProfileScreen(
                        name: name,
                        roleLabel: 'Vatandaş hesabı',
                        initials: initialsOf(name),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// İlk veri gelene kadar gösterilen yükleniyor ya da hata görünümü.
  Widget _pending(LiveData<Object?> source, String message) => Center(
    child: SingleChildScrollView(
      child: source.error == null
          ? LoadingView(message: message)
          : ErrorRetryView(message: source.error!, onRetry: source.retry),
    ),
  );

  Widget _buildNotices(LiveData<List<DeathNotice>> notices) {
    final all = notices.value;
    if (all == null) return _pending(notices, 'Bildirimleriniz yükleniyor…');
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (notices.error case final message?)
          ErrorBanner(message: message, onRetry: notices.retry),
        for (final notice in all)
          _RequestListItem(
            icon: Icons.volunteer_activism_outlined,
            title: notice.name,
            subtitle: 'Vefat bildirimi · ${shortDate(notice.createdAt)}',
            status: notice.stage.label,
            onTap: () => _push(
              DeathNoticeDetailScreen(noticeId: notice.id, initial: notice),
            ),
          ),
        if (all.isEmpty)
          const EmptyStateView(
            icon: Icons.volunteer_activism_outlined,
            title: 'Henüz vefat bildiriminiz yok',
            message:
                'Cenaze hizmetleri menüsünden vefat bildirimi yapabilirsiniz.',
          ),
      ],
    );
  }

  Widget _buildReports(LiveData<List<Report>> reports) {
    final all = reports.value;
    if (all == null) return _pending(reports, 'Bildirimleriniz yükleniyor…');
    final shown = [
      for (final report in all)
        if (_filter == null || report.stage == _filter) report,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in [null, ...ReportStage.values])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter?.label ?? 'Tümü'),
                    selected: _filter == filter,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _filter = filter),
                    selectedColor: _teal,
                    backgroundColor: AppBrand.card,
                    side: BorderSide(
                      color: _filter == filter ? _teal : AppBrand.cardBorder,
                    ),
                    labelStyle: TextStyle(
                      color: _filter == filter ? Colors.white : AppBrand.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: const StadiumBorder(),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (reports.error case final message?)
          ErrorBanner(message: message, onRetry: reports.retry),
        for (final report in shown)
          _RequestListItem(
            icon: reportCategoryIcon(report.categoryId),
            title: report.title,
            subtitle: '${report.address} · ${shortDate(report.createdAt)}',
            status: report.statusLabel(own: true),
            onTap: () => _push(
              MapReportDetailScreen(reportId: report.id, initial: report),
            ),
          ),
        if (all.isEmpty)
          const EmptyStateView(
            icon: Icons.inbox_outlined,
            title: 'Henüz bildiriminiz yok',
            message:
                'Çevrenizdeki bir sorunu aşağıdaki Arıza Bildir düğmesiyle '
                'belediyeye iletebilirsiniz.',
          )
        else if (shown.isEmpty)
          const EmptyStateView(
            icon: Icons.inbox_outlined,
            title: 'Bu durumda bildiriminiz yok',
            message: 'Farklı bir durum seçebilirsiniz.',
          ),
      ],
    );
  }
}

class _MyRequestsNavItem extends StatelessWidget {
  const _MyRequestsNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? _teal : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.black87,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RequestListItem extends StatelessWidget {
  const _RequestListItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: AppBrand.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppBrand.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppBrand.softTint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: _teal, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ReportStatusChip(status),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
            ],
          ),
        ),
      ),
    ),
  );
}
