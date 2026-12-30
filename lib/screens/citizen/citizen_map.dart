// P-10.2 – Harita

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/citizen_feed_store.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/report_repository.dart';
import 'package:sehircep/screens/citizen/citizen_home.dart'
    show CitizenHomeScreen;
import 'package:sehircep/screens/citizen/infrastructure_report.dart'
    show InfrastructureReportScreen;
import 'package:sehircep/screens/citizen/map_report_detail.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/profile/profile_screen.dart';
import 'package:sehircep/services/location_service.dart';
import 'package:sehircep/widgets/city_map.dart';
import 'package:sehircep/widgets/report_status_chip.dart';
import 'package:sehircep/widgets/state_views.dart';

const _teal = AppBrand.primaryDark;

Color _stageColor(ReportStage stage) => reportStatusColor(stage.label);

/// Şehirdeki arıza bildirimleri, gerçek harita üzerinde. Herkese açıktır;
/// destek ve beğeni için giriş gerekir.
class CitizenMapScreen extends StatefulWidget {
  const CitizenMapScreen({super.key});

  @override
  State<CitizenMapScreen> createState() => _CitizenMapScreenState();
}

class _CitizenMapScreenState extends State<CitizenMapScreen> {
  final _enabled = ReportStage.onMap.toSet();
  final _searchController = TextEditingController();
  final _map = MapController();
  late final _reports = LiveData(ReportRepository.instance.watchAll);
  late final _changes = Listenable.merge([_reports, CitizenFeedStore.instance]);
  String? _selectedId;
  String _search = '';

  LatLng? _userPoint;
  bool _locating = false;
  bool _mapReady = false;

  /// Kullanıcı haritayı kendisi konumlandırdı; artık kendiliğinden kaymaz.
  bool _positioned = false;

  @override
  void initState() {
    super.initState();
    _reports.addListener(_positionMap);
    _findUser();
  }

  @override
  void dispose() {
    _reports.dispose();
    _map.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Konum izni önceden verildiyse harita kullanıcının çevresinde açılır.
  Future<void> _findUser() async {
    setState(() => _locating = true);
    final point = await LocationService.instance.currentIfAllowed();
    if (!mounted) return;
    setState(() {
      _userPoint = point;
      _locating = false;
    });
    _positionMap();
  }

  /// Haritayı kullanıcının çevresine, konumu yoksa tüm bildirimlere getirir.
  ///
  /// Firestore önce telefonda kayıtlı birkaç bildirimi, sonra tamamını
  /// verebildiği için kullanıcı haritaya dokunana kadar yinelenir.
  void _positionMap() {
    if (_positioned || !_mapReady || _locating) return;
    if (_userPoint case final point?) {
      _positioned = true;
      _map.move(point, 15);
    } else if (_reports.value case final reports?) {
      _showAll(reports);
    }
  }

  void _showAll(List<Report> reports) {
    if (reports.isEmpty) return;
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final report in reports) report.location],
        padding: const EdgeInsets.fromLTRB(44, 64, 44, 44),
        maxZoom: 16,
      ),
    );
  }

  /// Seçilen iğneyi, alttan açılan kartın örtmeyeceği yere kaydırır.
  void _select(Report report) {
    _positioned = true;
    setState(() => _selectedId = report.id);
    const cardHeight = 230.0;
    final camera = _map.camera;
    final bottom = camera.nonRotatedSize.height - cardHeight;
    if (camera.latLngToScreenOffset(report.location).dy > bottom) {
      _map.move(
        report.location,
        camera.zoom,
        offset: const Offset(0, -cardHeight / 2),
      );
    }
  }

  Future<void> _goToUser() async {
    setState(() => _locating = true);
    try {
      final point = await LocationService.instance.current();
      if (!mounted) return;
      setState(() => _userPoint = point);
      _positioned = true;
      _map.move(point, 16);
    } on AppFailure catch (failure) {
      if (mounted) _message(failure.message);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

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

  void _toggleReaction(Report report) => requireSignIn(
    context,
    reason: SignInReason.support,
    permission: Permission.supportReports,
    action: () async {
      final error = await CitizenFeedStore.instance.toggleReaction(report);
      if (error != null && mounted) _message(error);
    },
  );

  List<Report> _visible(List<Report> all) {
    final query = searchKey(_search);
    return [
      for (final report in all)
        if (_enabled.contains(report.stage) &&
            (query.isEmpty ||
                searchKey(
                  '${report.title} ${report.address} ${report.category}',
                ).contains(query)))
          report,
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _changes,
        builder: (context, _) {
          final all = _reports.value ?? const <Report>[];
          final visible = _visible(all);
          return Column(
            children: [
              _buildHeader(all),
              if (_reports.loading)
                const LinearProgressIndicator(
                  minHeight: 3,
                  color: AppBrand.primary,
                  backgroundColor: AppBrand.softTint,
                  semanticsLabel: 'Bildirimler yükleniyor',
                ),
              if (_reports.error case final message?)
                ErrorBanner(message: message, onRetry: _reports.retry),
              Expanded(child: _buildMap(visible)),
              _MapNavigationBar(
                onHome: _goHome,
                onReport: () => requireSignIn(
                  context,
                  reason: SignInReason.report,
                  permission: Permission.createRequests,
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
          );
        },
      ),
    ),
  );

  Widget _buildHeader(List<Report> all) => Padding(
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
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() {
                  _search = value;
                  _selectedId = null;
                }),
                // Arama bitince harita sonuçların bulunduğu yere gider.
                onSubmitted: (_) {
                  final found = _visible(all);
                  if (found.isEmpty) {
                    _message('Aramanıza uyan bildirim bulunamadı.');
                  } else {
                    _positioned = true;
                    _showAll(found);
                  }
                },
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
                    borderSide: const BorderSide(color: AppBrand.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final stage in ReportStage.onMap)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: stage == ReportStage.resolved ? 0 : 5,
                        ),
                        child: _StatusFilter(
                          stage: stage,
                          count: all.where((r) => r.stage == stage).length,
                          selected: _enabled.contains(stage),
                          onTap: () => setState(() {
                            if (!_enabled.add(stage)) _enabled.remove(stage);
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
  );

  Widget _buildMap(List<Report> visible) {
    Report? selected;
    for (final report in visible) {
      if (report.id == _selectedId) selected = report;
    }
    return Stack(
      children: [
        Positioned.fill(
          child: CityMap(
            controller: _map,
            center: AppBrand.mapCenter,
            onReady: () {
              _mapReady = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _positionMap();
              });
            },
            onTap: () => setState(() => _selectedId = null),
            onMoved: (_) => _positioned = true,
            layers: [
              MarkerLayer(
                markers: [
                  if (_userPoint case final point?) userMarker(point),
                  // Seçilen iğne en üstte kalsın diye en son çizilir.
                  for (final report in visible)
                    if (report != selected) _marker(report, selected: false),
                  if (selected != null) _marker(selected, selected: true),
                ],
              ),
            ],
          ),
        ),
        if (selected case final report?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) > 100) {
                  setState(() => _selectedId = null);
                }
              },
              child: _ReportCard(
                report: report,
                own: report.ownerId == SessionStore.instance.user?.id,
                reacted: CitizenFeedStore.instance.hasReacted(report),
                busy: CitizenFeedStore.instance.isPending(report),
                onReact: () => _toggleReaction(report),
                onDirections: () => openDirections(context, report.location),
                onDetails: () => _openPage(
                  MapReportDetailScreen(reportId: report.id, initial: report),
                ),
                onClose: () => setState(() => _selectedId = null),
              ),
            ),
          )
        else
          Positioned(
            right: 12,
            bottom: 12,
            child: Column(
              children: [
                MapRoundButton(
                  icon: Icons.zoom_out_map_rounded,
                  tooltip: 'Tüm bildirimleri göster',
                  onPressed: () => _showAll(visible),
                ),
                const SizedBox(height: 10),
                MapRoundButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Konumuma git',
                  busy: _locating,
                  onPressed: _goToUser,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Marker _marker(Report report, {required bool selected}) => Marker(
    key: ValueKey('marker-${report.id}'),
    point: report.location,
    width: 44,
    height: 44,
    alignment: Alignment.topCenter,
    child: Semantics(
      button: true,
      label: '${report.stage.label}: ${report.title}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(report),
        child: MapPin(
          color: _stageColor(report.stage),
          size: selected ? 39 : 32,
        ),
      ),
    ),
  );
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.stage,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final ReportStage stage;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${stage.label}, $count bildirim',
    child: Material(
      color: selected
          ? _stageColor(stage).withValues(alpha: .12)
          : AppBrand.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? _stageColor(stage) : AppBrand.cardBorder,
        ),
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
                  color: selected ? _stageColor(stage) : AppBrand.cardBorder,
                ),
                const SizedBox(width: 4),
                Text(
                  '${stage.label} ($count)',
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
    required this.own,
    required this.reacted,
    required this.busy,
    required this.onReact,
    required this.onDirections,
    required this.onDetails,
    required this.onClose,
  });
  final Report report;

  /// Kişi kendi açık bildirimini destekleyemez.
  final bool own;
  final bool reacted;
  final bool busy;
  final VoidCallback onReact;
  final VoidCallback onDirections;
  final VoidCallback onDetails;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final resolved = report.isResolved;
    final count = report.countOf(report.reaction);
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
                ReportStatusChip(report.stage.label),
                if (own) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Sizin bildiriminiz',
                    style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
                  ),
                ],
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
                      if (!own || resolved) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : onReact,
                            style: buttonStyle,
                            icon: Icon(
                              resolved
                                  ? (reacted
                                        ? Icons.favorite
                                        : Icons.favorite_border)
                                  : (reacted
                                        ? Icons.thumb_up_alt
                                        : Icons.thumb_up_alt_outlined),
                              size: 17,
                              color: resolved ? const Color(0xFFB83F43) : _teal,
                            ),
                            label: FittedBox(
                              child: Text(
                                resolved
                                    ? (reacted ? 'Beğenildi' : 'Beğen')
                                    : (reacted ? 'Desteklendi' : 'Destekle'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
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
