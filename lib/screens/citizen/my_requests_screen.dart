import 'package:flutter/material.dart';

import 'package:kentbag/core/date_texts.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/funeral_requests_store.dart';
import 'package:kentbag/providers/infrastructure_requests_store.dart';
import 'package:kentbag/providers/session_store.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart';
import 'package:kentbag/screens/citizen/citizen_map.dart';
import 'package:kentbag/screens/citizen/infrastructure_report.dart';
import 'package:kentbag/screens/citizen/map_report_detail.dart';
import 'package:kentbag/screens/funeral/funeral_request_detail.dart';
import 'package:kentbag/screens/profile/profile_screen.dart';
import 'package:kentbag/widgets/report_status_chip.dart';

const _teal = AppBrand.primaryDark;

/// Vatandaşın oluşturduğu bildirimlerin durumu.
const _receivedStatus = 'Alındı';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  String _filter = 'Tümü';
  final _sampleSelections = <String>{};

  static const _filters = ['Tümü', 'Açık', 'İnceleniyor', 'Çözüldü'];

  static const _samples = [
    (
      icon: Icons.lightbulb_outline_rounded,
      title: 'Sokak lambası çalışmıyor',
      address: 'Atatürk Caddesi',
      date: '12 Ekim',
      status: 'İnceleniyor',
      group: 'İnceleniyor',
      category: 'Aydınlatma',
    ),
    (
      icon: Icons.pets_outlined,
      title: 'Yaralı hayvan bildirimi',
      address: 'Güven Mahallesi',
      date: '10 Ekim',
      status: 'Saha ekibine atandı',
      group: 'İnceleniyor',
      category: 'Sokak Hayvanı',
    ),
    (
      icon: Icons.cleaning_services_outlined,
      title: 'Konteyner temizliği',
      address: 'Cumhuriyet Mahallesi',
      date: '4 Ekim',
      status: 'Çözüldü',
      group: 'Çözüldü',
      category: 'Çöp & Temizlik',
    ),
  ];

  static const _categoryIcons = {
    'Yol & Kaldırım': Icons.construction_outlined,
    'Aydınlatma': Icons.lightbulb_outline_rounded,
    'Çöp & Temizlik': Icons.delete_outline_rounded,
    'Su & Kanal': Icons.water_drop_outlined,
    'Park & Bahçe': Icons.park_outlined,
    'Sokak Hayvanı': Icons.pets_outlined,
  };

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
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
                  Tab(text: 'Cenaze Talepleri'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            ValueListenableBuilder<List<InfrastructureRequest>>(
              valueListenable: infrastructureRequests,
              builder: (context, requests, _) {
                // Yeni bildirimler "Açık" durumundaki kayıtlarla listelenir.
                final own = _filter == 'Tümü' || _filter == 'Açık'
                    ? requests
                    : const <InfrastructureRequest>[];
                final samples = _samples
                    .where((item) => _filter == 'Tümü' || item.group == _filter)
                    .toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in _filters)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: _filter == filter,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _filter = filter),
                                selectedColor: _teal,
                                backgroundColor: AppBrand.card,
                                side: BorderSide(
                                  color: _filter == filter
                                      ? _teal
                                      : AppBrand.cardBorder,
                                ),
                                labelStyle: TextStyle(
                                  color: _filter == filter
                                      ? Colors.white
                                      : AppBrand.ink,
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
                    for (final request in own)
                      _RequestListItem(
                        icon:
                            _categoryIcons[request.category] ??
                            Icons.report_problem_outlined,
                        title: '${request.category} bildirimi',
                        subtitle:
                            '${request.address} · ${shortDate(request.createdAt)}',
                        status: _receivedStatus,
                        onTap: () => _push(
                          MapReportDetailScreen(
                            title: '${request.category} bildirimi',
                            address: request.address,
                            category: request.category,
                            status: _receivedStatus,
                            isResolved: false,
                            count: null,
                            selected: false,
                            onToggle: () {},
                            onDirections: () {},
                            isDraft: true,
                            note: request.note,
                            dateLabel: _date(request.createdAt),
                            previousReportTitle: request.previousReportTitle,
                          ),
                        ),
                      ),
                    for (final item in samples)
                      _RequestListItem(
                        icon: item.icon,
                        title: item.title,
                        subtitle: '${item.address} · ${item.date}',
                        status: item.status,
                        onTap: () => _openDetail(
                          item.title,
                          item.status,
                          item.address,
                          item.date,
                          item.category,
                        ),
                      ),
                    if (own.isEmpty && samples.isEmpty)
                      const _EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Bu durumda bildiriminiz yok',
                        message:
                            'Farklı bir durum seçebilir ya da yeni bir arıza '
                            'bildirebilirsiniz.',
                      ),
                  ],
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: funeralRequests,
              builder: (context, requests, _) {
                if (requests.isEmpty) {
                  return const Center(
                    child: SingleChildScrollView(
                      child: _EmptyState(
                        icon: Icons.volunteer_activism_outlined,
                        title: 'Henüz cenaze talebiniz yok',
                        message:
                            'Cenaze hizmetleri menüsünden talep '
                            'oluşturabilirsiniz.',
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return _RequestListItem(
                      icon: Icons.volunteer_activism_outlined,
                      title: 'Cenaze ve defin talebi',
                      subtitle:
                          'Talep No: ${request.id} · '
                          '${shortDate(request.createdAt)}',
                      status: 'Taslak (demo)',
                      onTap: () => _push(
                        FuneralRequestDetailScreen(
                          title: request.deceasedName,
                          code: request.id,
                          date: request.createdAt,
                          services: request.services,
                          status: 'Taslak (demo)',
                          location: request.locationAddress,
                          initialNote: request.notes,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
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
                          onTap: () =>
                              _push(const InfrastructureReportScreen()),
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

  void _openDetail(
    String title,
    String status,
    String address,
    String date,
    String category,
  ) {
    _push(
      MapReportDetailScreen(
        title: title,
        status: status,
        address: address,
        category: category,
        dateLabel: date,
        isResolved: status == 'Çözüldü',
        count: null,
        selected: _sampleSelections.contains(title),
        onToggle: () => setState(() {
          if (!_sampleSelections.add(title)) {
            _sampleSelections.remove(title);
          }
        }),
        onDirections: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yol tarifi henüz bağlantılı değil.')),
        ),
      ),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppBrand.softTint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 32, color: _teal),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppBrand.muted, height: 1.4),
        ),
      ],
    ),
  );
}
