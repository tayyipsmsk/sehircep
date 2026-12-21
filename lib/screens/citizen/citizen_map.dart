import 'package:flutter/material.dart';

import 'package:sehircep/screens/citizen/citizen_home.dart'
    show CitizenHomeScreen;
import 'package:sehircep/screens/citizen/infrastructure_report.dart'
    show InfrastructureReportScreen;
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

const _teal = AppBrand.primaryDark;

enum _ReportStatus {
  open('Açık'),
  inProgress('İnceleniyor'),
  resolved('Çözüldü');

  const _ReportStatus(this.label);
  final String label;
  Color get color => reportStatusColor(label);
}

class _MapReport {
  const _MapReport({
    required this.id,
    required this.status,
    required this.title,
    required this.address,
    required this.x,
    required this.y,
    required this.count,
    this.category,
  });

  final int id;
  final _ReportStatus status;
  final String title;
  final String address;
  final double x;
  final double y;
  final int count;
  final String? category;
}

const _reports = <_MapReport>[
  _MapReport(
    id: 1,
    status: _ReportStatus.open,
    title: 'Kırık kaldırım taşı',
    address: 'Atatürk Cad. No: 28',
    x: .19,
    y: .18,
    count: 9,
  ),
  _MapReport(
    id: 2,
    status: _ReportStatus.open,
    title: 'Yol çukuru',
    address: 'Cumhuriyet Mahallesi',
    x: .08,
    y: .35,
    count: 4,
  ),
  _MapReport(
    id: 3,
    status: _ReportStatus.open,
    title: 'Kırık kaldırım',
    address: 'İnönü Caddesi',
    x: .25,
    y: .59,
    count: 3,
  ),
  _MapReport(
    id: 4,
    status: _ReportStatus.open,
    title: 'Taşan konteyner',
    address: 'Çınar Sokak',
    x: .52,
    y: .65,
    count: 6,
  ),
  _MapReport(
    id: 5,
    status: _ReportStatus.open,
    title: 'Kırık bank',
    address: 'Güven Parkı',
    x: .86,
    y: .73,
    count: 2,
  ),
  _MapReport(
    id: 6,
    status: _ReportStatus.open,
    title: 'Yol çukuru',
    address: 'Bahçe Caddesi',
    x: .44,
    y: .30,
    count: 5,
  ),
  _MapReport(
    id: 7,
    status: _ReportStatus.open,
    title: 'Kaldırım sorunu',
    address: 'Merkez Mahallesi',
    x: .38,
    y: .77,
    count: 2,
  ),
  _MapReport(
    id: 8,
    status: _ReportStatus.open,
    title: 'Çöp konteyneri sorunu',
    address: 'Güneş Sokak',
    x: .73,
    y: .22,
    count: 3,
  ),
  _MapReport(
    id: 9,
    status: _ReportStatus.open,
    title: 'Aydınlatma arızası',
    address: 'Papatya Sokak',
    x: .90,
    y: .44,
    count: 1,
  ),
  _MapReport(
    id: 10,
    status: _ReportStatus.open,
    title: 'Trafik levhası devrildi',
    address: 'Kavak Caddesi',
    x: .63,
    y: .41,
    count: 6,
  ),
  _MapReport(
    id: 11,
    status: _ReportStatus.open,
    title: 'Açık rögar kapağı',
    address: 'Yıldız Sokak',
    x: .12,
    y: .82,
    count: 3,
  ),
  _MapReport(
    id: 12,
    status: _ReportStatus.open,
    title: 'Kırık oyun grubu',
    address: 'Merkez Park',
    x: .77,
    y: .85,
    count: 4,
  ),
  _MapReport(
    id: 13,
    status: _ReportStatus.inProgress,
    title: 'Sokak lambası çalışmıyor',
    address: 'Atatürk Cad. No: 28',
    x: .59,
    y: .16,
    count: 14,
  ),
  _MapReport(
    id: 14,
    status: _ReportStatus.inProgress,
    title: 'Su borusu arızası',
    address: 'Merkez Mahallesi',
    x: .68,
    y: .30,
    count: 8,
  ),
  _MapReport(
    id: 15,
    status: _ReportStatus.inProgress,
    title: 'Bozuk kaldırım',
    address: 'İnönü Caddesi',
    x: .67,
    y: .55,
    count: 5,
  ),
  _MapReport(
    id: 16,
    status: _ReportStatus.inProgress,
    title: 'Aydınlatma arızası',
    address: 'Güven Mahallesi',
    x: .35,
    y: .71,
    count: 6,
  ),
  _MapReport(
    id: 17,
    status: _ReportStatus.inProgress,
    title: 'Park bakım talebi',
    address: 'Çınar Parkı',
    x: .62,
    y: .76,
    count: 4,
  ),
  _MapReport(
    id: 18,
    category: 'Aydınlatma',
    status: _ReportStatus.resolved,
    title: 'Sokak lambası onarıldı',
    address: 'Atatürk Cad. No: 28',
    x: .82,
    y: .13,
    count: 24,
  ),
  _MapReport(
    id: 19,
    category: 'Yol & Kaldırım',
    status: _ReportStatus.resolved,
    title: 'Kaldırım onarıldı',
    address: 'Cumhuriyet Caddesi',
    x: .84,
    y: .28,
    count: 12,
  ),
  _MapReport(
    id: 20,
    category: 'Çöp & Temizlik',
    status: _ReportStatus.resolved,
    title: 'Çöp alanı temizlendi',
    address: 'Güven Mahallesi',
    x: .49,
    y: .38,
    count: 8,
  ),
  _MapReport(
    id: 21,
    category: 'Park & Bahçe',
    status: _ReportStatus.resolved,
    title: 'Park bankı onarıldı',
    address: 'Merkez Park',
    x: .39,
    y: .47,
    count: 10,
  ),
  _MapReport(
    id: 22,
    category: 'Su & Kanal',
    status: _ReportStatus.resolved,
    title: 'Su arızası giderildi',
    address: 'Güneş Sokak',
    x: .70,
    y: .62,
    count: 7,
  ),
  _MapReport(
    id: 23,
    category: 'Su & Kanal',
    status: _ReportStatus.resolved,
    title: 'Rögar kapağı onarıldı',
    address: 'Çınar Sokak',
    x: .30,
    y: .87,
    count: 6,
  ),
  _MapReport(
    id: 24,
    category: 'Aydınlatma',
    status: _ReportStatus.resolved,
    title: 'Aydınlatma yenilendi',
    address: 'Bahçe Caddesi',
    x: .57,
    y: .86,
    count: 11,
  ),
  _MapReport(
    id: 25,
    category: 'Yol & Kaldırım',
    status: _ReportStatus.resolved,
    title: 'Yol onarıldı',
    address: 'Yıldız Sokak',
    x: .91,
    y: .55,
    count: 5,
  ),
];

class CitizenMapScreen extends StatefulWidget {
  const CitizenMapScreen({super.key});

  @override
  State<CitizenMapScreen> createState() => _CitizenMapScreenState();
}

class _CitizenMapScreenState extends State<CitizenMapScreen> {
  final _enabled = _ReportStatus.values.toSet();
  final _searchController = TextEditingController();
  final _supported = <int>{};
  final _liked = <int>{};
  _MapReport? _selected;
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _message(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  void _openPage(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  void _goHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const CitizenHomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _reports.where((report) {
      final query = _search.trim().toLowerCase();
      return _enabled.contains(report.status) &&
          (query.isEmpty ||
              '${report.title} ${report.address}'.toLowerCase().contains(
                query,
              ));
    }).toList();

    return Scaffold(
      backgroundColor: AppBrand.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Geri',
                        onPressed: _goHome,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Harita',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppBrand.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (value) => setState(() {
                            _search = value;
                            _selected = null;
                          }),
                          decoration: InputDecoration(
                            hintText: 'Mahalle, sokak veya sorun ara',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: AppBrand.muted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppBrand.muted,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: AppBrand.card,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppBrand.cardBorder,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (final status in _ReportStatus.values)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: status == _ReportStatus.resolved
                                        ? 0
                                        : 5,
                                  ),
                                  child: _StatusFilter(
                                    status: status,
                                    count: _reports
                                        .where(
                                          (report) => report.status == status,
                                        )
                                        .length,
                                    selected: _enabled.contains(status),
                                    onTap: () => setState(() {
                                      if (!_enabled.add(status)) {
                                        _enabled.remove(status);
                                      }
                                      if (_selected?.status == status &&
                                          !_enabled.contains(status)) {
                                        _selected = null;
                                      }
                                    }),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selected = null),
                          child: CustomPaint(painter: _MapBackgroundPainter()),
                        ),
                      ),
                      const Positioned(
                        left: 12,
                        top: 12,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xEEFFFFFF),
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                  color: AppBrand.muted,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Örnek harita ve veriler',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppBrand.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      for (final report in visible)
                        Positioned(
                          left: (constraints.maxWidth * report.x - 20).clamp(
                            0.0,
                            constraints.maxWidth - 40,
                          ),
                          top: (constraints.maxHeight * report.y - 20).clamp(
                            0.0,
                            constraints.maxHeight - 40,
                          ),
                          child: Semantics(
                            button: true,
                            label: '${report.status.label}: ${report.title}',
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => setState(() => _selected = report),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Icon(
                                  Icons.location_on,
                                  size: _selected?.id == report.id ? 37 : 32,
                                  color: report.status.color,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (_selected case final report?)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onVerticalDragEnd: (details) {
                              if ((details.primaryVelocity ?? 0) > 100) {
                                setState(() => _selected = null);
                              }
                            },
                            child: _ReportCard(
                              report: report,
                              supported: _supported.contains(report.id),
                              liked: _liked.contains(report.id),
                              onSupport: () => requireSignIn(
                                context,
                                reason: SignInReason.support,
                                action: () => setState(() {
                                  if (!_supported.add(report.id)) {
                                    _supported.remove(report.id);
                                  }
                                }),
                              ),
                              onLike: () => requireSignIn(
                                context,
                                reason: SignInReason.support,
                                action: () => setState(() {
                                  if (!_liked.add(report.id)) {
                                    _liked.remove(report.id);
                                  }
                                }),
                              ),
                              onDirections: () => _message(
                                'Yol tarifi harita bağlantısı eklendiğinde kullanılabilecek.',
                              ),
                              onDetails: () {
                                final isResolved =
                                    report.status == _ReportStatus.resolved;
                                final selections = isResolved
                                    ? _liked
                                    : _supported;
                                _openPage(
                                  MapReportDetailScreen(
                                    title: report.title,
                                    address: report.address,
                                    category: report.category,
                                    status: report.status.label,
                                    isResolved: isResolved,
                                    count: report.count,
                                    selected: selections.contains(report.id),
                                    onToggle: () => setState(() {
                                      if (!selections.add(report.id)) {
                                        selections.remove(report.id);
                                      }
                                    }),
                                    onDirections: () => _message(
                                      'Yol tarifi harita bağlantısı eklendiğinde kullanılabilecek.',
                                    ),
                                  ),
                                );
                              },
                              onClose: () => setState(() => _selected = null),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            _MapNavigationBar(
              onHome: _goHome,
              onReport: () => requireSignIn(
                context,
                reason: SignInReason.report,
                action: () => _openPage(const InfrastructureReportScreen()),
              ),
              onRequests: () => requireSignIn(
                context,
                reason: SignInReason.requests,
                action: () => _openPage(const MyRequestsScreen()),
              ),
              onProfile: () => requireSignIn(
                context,
                reason: SignInReason.profile,
                action: () {
                  final name = SessionStore.instance.user!.name;
                  _openPage(
                    ProfileScreen(
                      name: name,
                      roleLabel: 'Vatandaş hesabı',
                      initials: initialsOf(name),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.status,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final _ReportStatus status;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${status.label}, $count örnek kayıt',
    child: Material(
      color: selected ? status.color.withValues(alpha: .12) : AppBrand.card,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? status.color : AppBrand.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.circle,
                  size: 16,
                  color: selected ? status.color : AppBrand.cardBorder,
                ),
                const SizedBox(width: 4),
                Text(
                  '${status.label} ($count)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    color: selected ? AppBrand.ink : AppBrand.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.supported,
    required this.liked,
    required this.onSupport,
    required this.onLike,
    required this.onDirections,
    required this.onDetails,
    required this.onClose,
  });
  final _MapReport report;
  final bool supported;
  final bool liked;
  final VoidCallback onSupport;
  final VoidCallback onLike;
  final VoidCallback onDirections;
  final VoidCallback onDetails;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final resolved = report.status == _ReportStatus.resolved;
    final count = report.count + ((resolved ? liked : supported) ? 1 : 0);
    final buttonStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      foregroundColor: _teal,
      side: const BorderSide(color: AppBrand.cardBorder),
      shape: const StadiumBorder(),
    );
    return Material(
      color: AppBrand.card,
      elevation: 10,
      shadowColor: Colors.black26,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 10, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppBrand.cardBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                ReportStatusChip(report.status.label),
                const Spacer(),
                IconButton(
                  tooltip: 'Kartı kapat',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.title,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppBrand.muted,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          report.address,
                          style: const TextStyle(
                            color: AppBrand.muted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Icon(
                        resolved ? Icons.favorite : Icons.thumb_up_alt,
                        size: 14,
                        color: AppBrand.muted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        resolved ? '$count beğeni' : '$count destekçi',
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: resolved ? onLike : onSupport,
                          style: buttonStyle,
                          icon: Icon(
                            resolved
                                ? (liked
                                      ? Icons.favorite
                                      : Icons.favorite_border)
                                : (supported
                                      ? Icons.thumb_up_alt
                                      : Icons.thumb_up_alt_outlined),
                            size: 17,
                            color: resolved ? const Color(0xFFB83F43) : _teal,
                          ),
                          label: FittedBox(
                            child: Text(
                              resolved
                                  ? (liked ? 'Beğenildi' : 'Beğen')
                                  : (supported ? 'Desteklendi' : 'Destekle'),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onDirections,
                          style: buttonStyle,
                          icon: const Icon(Icons.directions_outlined, size: 17),
                          label: const FittedBox(child: Text('Yol Tarifi')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: onDetails,
                          style: FilledButton.styleFrom(
                            backgroundColor: _teal,
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            shape: const StadiumBorder(),
                          ),
                          child: FittedBox(
                            child: Text(resolved ? 'Çözümü Gör' : 'Detaylar'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapNavigationBar extends StatelessWidget {
  const _MapNavigationBar({
    required this.onHome,
    required this.onReport,
    required this.onRequests,
    required this.onProfile,
  });
  final VoidCallback onHome;
  final VoidCallback onReport;
  final VoidCallback onRequests;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
    child: Row(
      children: [
        _NavItem(icon: Icons.home_outlined, label: 'Ana sayfa', onTap: onHome),
        _NavItem(
          icon: Icons.map_rounded,
          label: 'Harita',
          onTap: () {},
          selected: true,
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: 'Arıza Bildir',
                child: Material(
                  color: _teal,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onReport,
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
              ),
              const SizedBox(height: 3),
              const Text('Arıza Bildir', style: TextStyle(fontSize: 10)),
            ],
          ),
        ),
        _NavItem(
          icon: Icons.format_list_bulleted_rounded,
          label: 'İşlemlerim',
          onTap: onRequests,
        ),
        _NavItem(
          icon: Icons.person_outline_rounded,
          label: 'Profil',
          onTap: onProfile,
        ),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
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

class _MapBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final background = Paint()..color = const Color(0xFFE9EFEC);
    canvas.drawRect(Offset.zero & size, background);
    final park = Paint()..color = const Color(0xFFCDE3D4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .04,
          size.height * .10,
          size.width * .23,
          size.height * .13,
        ),
        const Radius.circular(20),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .70,
          size.height * .53,
          size.width * .24,
          size.height * .16,
        ),
        const Radius.circular(25),
      ),
      park,
    );
    final road = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..strokeWidth = 5;
    for (var i = -5; i < 12; i++) {
      final x = i * size.width / 6;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.width * .42, size.height),
        road,
      );
    }
    for (var i = 0; i < 14; i++) {
      final y = i * size.height / 12;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y - size.height * .15),
        road,
      );
    }
    final mainRoad = Paint()
      ..color = const Color(0xFFF9F7E9)
      ..strokeWidth = 14;
    canvas.drawLine(
      Offset(size.width * .03, size.height * .74),
      Offset(size.width * .94, size.height * .12),
      mainRoad,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
