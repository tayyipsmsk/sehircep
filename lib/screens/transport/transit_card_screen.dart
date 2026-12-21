import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/transit_card_store.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/transit_card_visual.dart';

/// Ulaşım kartı; gerçek kart servisi bağlanana kadar örnek veri kullanır.
class TransitCardScreen extends StatelessWidget {
  const TransitCardScreen({super.key});

  Future<void> _manageCard(BuildContext context) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kartı kaldır'),
        content: const Text(
          'Kart hesabınızdan kaldırılacak. İstediğiniz zaman yeniden '
          'ekleyebilirsiniz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kartı Kaldır'),
          ),
        ],
      ),
    );
    if (remove == true) TransitCardStore.instance.removeCard();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: transportAppBar('Ulaşım Kartım'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListenableBuilder(
            listenable: TransitCardStore.instance,
            builder: (context, _) => TransitCardStore.instance.hasCard
                ? _AddedCard(onManage: () => _manageCard(context))
                : const _EmptyCard(),
          ),
        ),
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/transit_card_empty.png',
              height: 180,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const Text(
              'Henüz kart eklenmedi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppBrand.ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Ulaşım kartınızı ekleyerek bakiyenizi ve son işlemlerinizi '
              'görüntüleyin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppBrand.muted,
                fontSize: 14.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => TransitCardStore.instance.addDemoCard(),
                icon: const Icon(Icons.add_card_rounded),
                label: const Text(
                  'Kart Ekle',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppBrand.primaryDark,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Şimdilik örnek bir kart eklenir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppBrand.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AddedCard extends StatelessWidget {
  const _AddedCard({required this.onManage});

  final VoidCallback onManage;

  /// Örnek son işlemler: (başlık, ayrıntı, zaman, tutar, yükleme mi).
  static const _transactions = [
    ('Biniş', '101 · Merkez – Üniversite', 'Bugün 08.12', '−17,50 ₺', false),
    ('Biniş', '102 · Meydan – Hastane', 'Dün 17.40', '−17,50 ₺', false),
    ('Bakiye yükleme', 'Mobil uygulama', '2 gün önce', '+100,00 ₺', true),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
    children: [
      TransitCardVisual(balanceLabel: TransitCardStore.instance.balanceLabel),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.add_card_rounded,
              title: 'Bakiye Yükle',
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Bakiye yükleme, ödeme altyapısı bağlandığında '
                        'kullanılabilecek.',
                      ),
                    ),
                  );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionButton(
              icon: Icons.settings_outlined,
              title: 'Kartı Yönet',
              onTap: onManage,
            ),
          ),
        ],
      ),
      const SizedBox(height: 22),
      const Text(
        'Son İşlemler',
        style: TextStyle(
          color: AppBrand.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      AppPanel(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
        child: Column(
          children: [
            for (var i = 0; i < _transactions.length; i++)
              _TransactionRow(
                title: _transactions[i].$1,
                detail: _transactions[i].$2,
                time: _transactions[i].$3,
                amount: _transactions[i].$4,
                topUp: _transactions[i].$5,
                divider: i > 0,
              ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const SampleNote('Kart, bakiye ve işlemler örnektir.'),
    ],
  );
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.title,
    required this.detail,
    required this.time,
    required this.amount,
    required this.topUp,
    required this.divider,
  });

  final String title;
  final String detail;
  final String time;
  final String amount;
  final bool topUp;
  final bool divider;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: divider
          ? const Border(top: BorderSide(color: AppBrand.cardBorder))
          : null,
    ),
    child: Row(
      children: [
        TintedIcon(
          topUp
              ? Icons.account_balance_wallet_outlined
              : Icons.directions_bus_outlined,
          size: 38,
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
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppBrand.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: TextStyle(
                color: topUp ? const Color(0xFF398B61) : AppBrand.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              time,
              style: const TextStyle(color: AppBrand.muted, fontSize: 11.5),
            ),
          ],
        ),
      ],
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppBrand.primaryDark, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
