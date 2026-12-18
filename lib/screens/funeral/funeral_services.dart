import 'package:flutter/material.dart';

import 'package:kentbag/core/auth_gate.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/models/funeral_request.dart';
import 'package:kentbag/providers/session_store.dart';
import 'package:kentbag/screens/funeral/funeral_notices_screen.dart';
import 'package:kentbag/screens/funeral/funeral_request_form.dart';
import 'package:kentbag/screens/funeral/funeral_widgets.dart';
import 'package:kentbag/screens/funeral/grave_search_screen.dart';

export 'package:kentbag/models/funeral_request.dart';

/// Cenaze hizmetlerinin giriş ekranı: talep, vefat ilanları ve mezar yeri.
class FuneralServicesScreen extends StatelessWidget {
  const FuneralServicesScreen({
    super.key,
    required this.onSubmit,
    this.showAnnouncements = false,
  });

  final ValueChanged<FuneralRequest> onSubmit;

  /// `true` ise doğrudan vefat ilanları açılır.
  final bool showAnnouncements;

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    if (showAnnouncements) return const FuneralNoticesScreen();
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Cenaze Hizmetleri',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: SessionStore.instance,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  const Text(
                    'Cenaze nakli, defin ve taziye işlemlerinde belediye '
                    'ekipleri ailelere destek olur.',
                    style: TextStyle(color: AppBrand.muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  const FuneralHotlineCard(),
                  const SizedBox(height: 24),
                  const Text(
                    'Hizmetler',
                    style: TextStyle(
                      color: AppBrand.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ServiceCard(
                    icon: Icons.volunteer_activism_outlined,
                    title: 'Cenaze ve Defin Talebi',
                    subtitle:
                        'Nakil aracı, defin işlemi ve taziye çadırı için '
                        'başvurun.',
                    badge: SessionStore.instance.isGuest
                        ? 'Giriş gerekir'
                        : null,
                    onTap: () => requireSignIn(
                      context,
                      reason: SignInReason.funeral,
                      action: () => _push(
                        context,
                        FuneralRequestFormScreen(onSubmit: onSubmit),
                      ),
                    ),
                  ),
                  _ServiceCard(
                    icon: Icons.feed_outlined,
                    title: 'Vefat İlanları',
                    subtitle:
                        'Cenaze namazı vakitleri, defin yerleri ve taziye '
                        'adresleri.',
                    onTap: () => _push(context, const FuneralNoticesScreen()),
                  ),
                  _ServiceCard(
                    icon: Icons.travel_explore,
                    title: 'Mezar Yeri Bul',
                    subtitle:
                        'Yakınınızın mezar yerini bulun, yol tarifi alın.',
                    onTap: () => _push(context, const GraveSearchScreen()),
                  ),
                  const SizedBox(height: 12),
                  const _HowItWorks(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              FuneralTintedIcon(icon, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: funeralTeal,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                color: funeralTeal,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

/// Talebin birim ve ekip arasında nasıl ilerlediğini kısaca anlatır.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const _steps = [
    'Talebinizi oluşturun ya da Cenaze Hizmetleri Hattı’nı arayın.',
    'Birim talebi değerlendirir, nakil ve defin ekibini yönlendirir.',
    'Süreci İşlemlerim ekranından adım adım takip edin.',
  ];

  @override
  Widget build(BuildContext context) => FuneralPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Süreç nasıl işler?',
          style: TextStyle(
            color: AppBrand.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: AppBrand.softTint,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: funeralTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _steps[i],
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
