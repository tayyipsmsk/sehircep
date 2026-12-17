import 'package:flutter/material.dart';

import 'package:kentbag/screens/transport/transport_lines_screen.dart';
import 'package:kentbag/screens/transport/transport_stops_screen.dart';
import 'package:kentbag/screens/transport/transit_card_screen.dart';
import 'package:kentbag/core/auth_gate.dart';
import 'package:kentbag/providers/transit_card_store.dart';
import 'package:kentbag/widgets/transit_card_visual.dart';

const _teal = Color(0xFF07575E);
const _ink = Color(0xFF062E30);
const _background = Color(0xFFECF8F4);

/// Ulaşım modülünün giriş ekranı. Alt hizmetler daha sonra eklenecektir.
class TransportScreen extends StatelessWidget {
  const TransportScreen({
    super.key,
    required this.onMap,
    required this.onReport,
    required this.onRequests,
    required this.onProfile,
  });

  final VoidCallback onMap;
  final VoidCallback onReport;
  final VoidCallback onRequests;
  final VoidCallback onProfile;

  void _navigate(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Geri',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: _ink),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Ulaşım & Akıllı Durak',
                        maxLines: 1,
                        style: TextStyle(
                          color: _ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'ŞEHİR',
                    style: TextStyle(
                      color: _teal,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 150,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/transport_hero.png',
                            fit: BoxFit.cover,
                          ),
                          const Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(14, 20, 0, 0),
                              child: FractionallySizedBox(
                                widthFactor: .54,
                                child: Text(
                                  'Şehir içi ulaşım için ihtiyacınız olan her şey',
                                  style: TextStyle(
                                    color: _ink,
                                    fontSize: 20,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _TransportCard(
                    icon: Icons.route_rounded,
                    title: 'Hatlar',
                    subtitle: 'Hatları ve güzergâhları inceleyin',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TransportLinesScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TransportCard(
                    icon: Icons.directions_bus_outlined,
                    title: 'Duraklar',
                    subtitle: 'Durakları ve yaklaşan araçları görün',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TransportStopsScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedBuilder(
                    animation: TransitCardStore.instance,
                    builder: (context, _) {
                      final store = TransitCardStore.instance;
                      return _TransportCard(
                        icon: Icons.credit_card_rounded,
                        title: 'Ulaşım Kartım',
                        subtitle: 'Kart ve bakiye bilgilerinize erişin',
                        onTap: () => requireSignIn(
                          context,
                          reason: SignInReason.transitCard,
                          action: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const TransitCardScreen(),
                            ),
                          ),
                        ),
                        footer: store.hasCard
                            ? TransitCardVisual(
                                balanceLabel: store.balanceLabel,
                              )
                            : null,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Ana sayfa',
                onTap: () => Navigator.of(context).pop(),
              ),
              _NavItem(
                icon: Icons.map_outlined,
                label: 'Harita',
                onTap: () => _navigate(context, onMap),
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
                        onTap: () => _navigate(context, onReport),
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
                    const Text('Arıza Bildir', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              _NavItem(
                icon: Icons.format_list_bulleted_rounded,
                label: 'İşlemlerim',
                onTap: () => _navigate(context, onRequests),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                label: 'Profil',
                onTap: () => _navigate(context, onProfile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransportCard extends StatelessWidget {
  const _TransportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.footer,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    elevation: 2,
    shadowColor: const Color(0x240E5750),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8F2EA),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: _teal, size: 36),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF526061),
                          fontSize: 13,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, color: _ink),
              ],
            ),
            if (footer != null) ...[const SizedBox(height: 16), footer!],
          ],
        ),
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 25, color: const Color(0xFF465C5E)),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: const TextStyle(fontSize: 10)),
            ),
          ],
        ),
      ),
    ),
  );
}
