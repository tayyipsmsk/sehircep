// P-15.2 – Ulaşım girişi ve ortak bileşenler

import 'package:flutter/material.dart';

import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/screens/transport/transit_card_screen.dart';
import 'package:sehircep/screens/transport/transport_lines_screen.dart';
import 'package:sehircep/screens/transport/transport_stops_screen.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_image_box.dart';

/// Ulaşım modülünün giriş ekranı: hatlar, duraklar ve ulaşım kartı.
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

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: transportAppBar('Ulaşım & Akıllı Durak'),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: SessionStore.instance,
              builder: (context, _) {
                final userId = SessionStore.instance.user?.id;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    const _Hero(),
                    const SizedBox(height: 22),
                    const Text(
                      'Hizmetler',
                      style: TextStyle(
                        color: AppBrand.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ServiceCard(
                      icon: Icons.route_rounded,
                      title: 'Hatlar',
                      subtitle:
                          'Güzergâhları, durakları ve sefer saatlerini '
                          'inceleyin.',
                      onTap: () => _push(context, const TransportLinesScreen()),
                    ),
                    ServiceCard(
                      icon: Icons.directions_bus_outlined,
                      title: 'Duraklar',
                      subtitle:
                          'Durağınızı seçin, gelen otobüsleri ve varış '
                          'sürelerini görün.',
                      onTap: () => _push(context, const TransportStopsScreen()),
                    ),
                    _CardService(key: ValueKey(userId), ownerId: userId),
                  ],
                );
              },
            ),
          ),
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
                      color: AppBrand.primaryDark,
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

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 140,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/transport_hero.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const EmptyImageBox(alignment: Alignment(.6, 0)),
          ),
          const Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 18, 0, 0),
              child: FractionallySizedBox(
                widthFactor: .55,
                child: Text(
                  'Şehir içi ulaşım için ihtiyacınız olan her şey',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 19,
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
  );
}

/// Ulaşım Kartım hizmeti; kart eklenmişse altında bakiyesi görünür.
class _CardService extends StatefulWidget {
  const _CardService({super.key, required this.ownerId});

  /// Misafirde `null`.
  final String? ownerId;

  @override
  State<_CardService> createState() => _CardServiceState();
}

class _CardServiceState extends State<_CardService> {
  LiveData<TransitCard?>? _card;

  @override
  void initState() {
    super.initState();
    if (widget.ownerId case final ownerId?) {
      _card = LiveData(() => TransitCardRepository.instance.watchCard(ownerId));
    }
  }

  @override
  void dispose() {
    _card?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_card]),
    builder: (context, _) {
      final card = _card?.value;
      return ServiceCard(
        icon: Icons.credit_card_rounded,
        title: 'Ulaşım Kartım',
        subtitle:
            'Kartınızı ekleyin, bakiye yükleyin ve son işlemlerinizi görün.',
        badge: widget.ownerId == null ? 'Giriş gerekir' : null,
        // Yüklenirken ya da hata olduğunda özet görünmez; ayrıntı ekranı
        // durumu kendisi anlatır.
        footer: card == null ? null : _CardSummary(card: card),
        onTap: () => requireSignIn(
          context,
          reason: SignInReason.transitCard,
          action: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TransitCardScreen(ownerId: widget.ownerId!),
            ),
          ),
        ),
      );
    },
  );
}

/// Kart eklenmişse hizmet kartının altında görünen kısa bakiye özeti.
class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.card});

  final TransitCard card;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.directions_bus_filled_rounded,
          color: AppBrand.primaryDark,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Kart ${card.maskedNumber}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Bakiye',
              style: TextStyle(color: AppBrand.muted, fontSize: 11),
            ),
            Text(
              liraText(card.balance),
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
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
            Icon(icon, size: 25, color: AppBrand.muted),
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
