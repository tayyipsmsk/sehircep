import 'package:flutter/material.dart';

import 'package:kentbag/providers/funeral_requests_store.dart';
import 'package:kentbag/providers/infrastructure_requests_store.dart';
import 'package:kentbag/screens/citizen/citizen_home.dart';
import 'package:kentbag/screens/citizen/citizen_map.dart';
import 'package:kentbag/screens/citizen/infrastructure_report.dart';
import 'package:kentbag/screens/citizen/map_report_detail.dart';
import 'package:kentbag/screens/funeral/funeral_request_detail.dart';
import 'package:kentbag/screens/profile/profile_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  String _filter = 'Tümü';
  final _sampleSelections = <String>{};

  static const _samples = [
    (
      icon: Icons.lightbulb_outline_rounded,
      title: 'Sokak lambası çalışmıyor',
      address: 'Atatürk Caddesi',
      date: '12 Ekim',
      status: 'İnceleniyor',
      color: Color(0xFFAE6A00),
      group: 'İnceleniyor',
      category: 'Aydınlatma',
    ),
    (
      icon: Icons.pets_outlined,
      title: 'Yaralı hayvan bildirimi',
      address: 'Güven Mahallesi',
      date: '10 Ekim',
      status: 'Saha ekibine atandı',
      color: Color(0xFFAE6A00),
      group: 'İnceleniyor',
      category: 'Sokak Hayvanı',
    ),
    (
      icon: Icons.cleaning_services_outlined,
      title: 'Konteyner temizliği',
      address: 'Cumhuriyet Mahallesi',
      date: '4 Ekim',
      status: 'Çözüldü',
      color: Color(0xFF137C5E),
      group: 'Çözüldü',
      category: 'Çöp & Temizlik',
    ),
  ];

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF07575E);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'İşlemlerim',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              height: 48,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE7EDED),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(14),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF263D3E),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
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
                final showDrafts = _filter == 'Tümü';
                final samples = _samples
                    .where((item) => _filter == 'Tümü' || item.group == _filter)
                    .toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in [
                            'Tümü',
                            'Açık',
                            'İnceleniyor',
                            'Çözüldü',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: _filter == filter,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _filter = filter),
                                selectedColor: teal,
                                backgroundColor: const Color(0xFFF0F4F3),
                                side: BorderSide(
                                  color: _filter == filter
                                      ? teal
                                      : const Color(0xFFD8E2E1),
                                ),
                                labelStyle: TextStyle(
                                  color: _filter == filter
                                      ? Colors.white
                                      : const Color(0xFF304446),
                                  fontSize: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (showDrafts)
                      for (final request in requests)
                        _RequestListItem(
                          icon: Icons.report_problem_outlined,
                          title: '${request.category} bildirimi',
                          subtitle: '${request.address} · Örnek',
                          date: _date(request.createdAt),
                          status: 'Taslak (demo)',
                          color: teal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MapReportDetailScreen(
                                title: '${request.category} bildirimi',
                                address: '${request.address} (örnek)',
                                category: request.category,
                                status: 'Taslak (demo)',
                                isResolved: false,
                                count: null,
                                selected: false,
                                onToggle: () {},
                                onDirections: () {},
                                isDraft: true,
                                note: request.note,
                                dateLabel: _date(request.createdAt),
                                previousReportTitle:
                                    request.previousReportTitle,
                              ),
                            ),
                          ),
                        ),
                    for (final item in samples)
                      _RequestListItem(
                        icon: item.icon,
                        title: item.title,
                        subtitle: item.address,
                        date: item.date,
                        status: item.status,
                        color: item.color,
                        onTap: () => _openDetail(
                          context,
                          item.title,
                          item.status,
                          item.address,
                          item.date,
                          item.category,
                        ),
                      ),
                    if (samples.isEmpty && (!showDrafts || requests.isEmpty))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'Bu durumda bildirim bulunmuyor.',
                          textAlign: TextAlign.center,
                        ),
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
                    child: Text('Henüz cenaze talebiniz bulunmuyor.'),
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
                      subtitle: 'Talep No: ${request.id}',
                      date: _date(request.createdAt),
                      status: 'Taslak (demo)',
                      color: teal,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FuneralRequestDetailScreen(
                            title: request.deceasedName,
                            code: request.id,
                            date: request.createdAt,
                            services: request.services,
                            status: 'Taslak (demo)',
                            location: request.locationAddress,
                            initialNote: request.notes,
                          ),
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
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CitizenMapScreen(),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: teal,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const InfrastructureReportScreen(),
                            ),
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
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(
                        name: 'Ayşe Yılmaz',
                        roleLabel: 'Vatandaş hesabı',
                        initials: 'A',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDetail(
    BuildContext context,
    String title,
    String status,
    String address,
    String date,
    String category,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapReportDetailScreen(
          title: title,
          status: status,
          address: address,
          category: category,
          dateLabel: '$date (örnek)',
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
          color: selected ? const Color(0xFF07575E) : Colors.transparent,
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
    required this.date,
    required this.status,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String date;
  final String status;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE3EAE9)),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F0EE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: const Color(0xFF07575E), size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF627576),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Color(0xFF627576),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            date,
                            style: const TextStyle(
                              color: Color(0xFF627576),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF718788)),
            ],
          ),
        ),
      ),
    ),
  );
}
