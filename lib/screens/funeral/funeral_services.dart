// P-14.2 – Cenaze Hizmetleri ekranı ve ortak bileşenler

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/auth_gate.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/funeral/death_notice_form.dart';
import 'package:sehircep/screens/funeral/death_notices_screen.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/screens/funeral/grave_search_screen.dart';
import 'package:sehircep/screens/funeral/notice_card.dart';
import 'package:sehircep/screens/funeral/own_notices.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Cenaze hizmetlerinin giriş ekranı: vefat bildirimi, cenaze duyuruları ve
/// mezar yeri. Nakil aracı, çadır ve sandalye yalnızca telefonla istenir.
class FuneralServicesScreen extends StatelessWidget {
  const FuneralServicesScreen({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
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
                  const FuneralHotlineCard(),
                  const SizedBox(height: 14),
                  const Text(
                    'Vefatı eşe dosta duyurun; cenaze namazı, defin ve mezar '
                    'yeri bilgilerine buradan ulaşın.',
                    style: TextStyle(color: AppBrand.muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  ServiceCard(
                    icon: Icons.volunteer_activism_outlined,
                    title: 'Vefat Bildir',
                    subtitle:
                        'Yakınınızın cenaze duyurusunu ve cenaze programını '
                        'yayımlayın.',
                    badge: SessionStore.instance.isGuest
                        ? 'Giriş gerekir'
                        : null,
                    onTap: () => requireSignIn(
                      context,
                      reason: SignInReason.funeral,
                      permission: Permission.createRequests,
                      action: () =>
                          _push(context, const DeathNoticeFormScreen()),
                    ),
                  ),
                  ServiceCard(
                    icon: Icons.feed_outlined,
                    title: noticesTitle,
                    subtitle:
                        'Cenaze namazı vakitleri, defin yerleri ve taziye '
                        'adresleri.',
                    onTap: () => _push(context, const DeathNoticesScreen()),
                  ),
                  ServiceCard(
                    icon: Icons.travel_explore,
                    title: 'Mezar Yeri Bul',
                    subtitle:
                        'Yakınınızın mezar yerini bulun, yol tarifi alın.',
                    onTap: () => _push(context, const GraveSearchScreen()),
                  ),
                  const SizedBox(height: 14),
                  if (SessionStore.instance.user?.id case final userId?)
                    OwnNotices(
                      key: ValueKey(userId),
                      ownerId: userId,
                      placeholder: const _HowItWorks(),
                    )
                  else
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

/// Vefat bildiriminin nasıl ilerlediğini kısaca anlatır.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const _steps = [
    'Vefatı bildirin; duyuru, yakınlarınız görsün diye hemen yayımlanır.',
    'Namazın saati ve yeri henüz belli değilse, belli olunca bu ekrandan '
        'duyurunuzu açıp eklersiniz.',
    'Cenaze günü ya da sonrasında aynı duyurudan mezar yerini haritada '
        'işaretlersiniz; Mezar Yeri Bul ekranında görünür.',
  ];

  @override
  Widget build(BuildContext context) => AppPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vefat bildirimi nasıl ilerler?',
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
