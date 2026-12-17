import 'package:flutter/material.dart';

import 'package:kentbag/providers/transit_card_store.dart';
import 'package:kentbag/widgets/transit_card_visual.dart';

const _teal = Color(0xFF07575E);
const _ink = Color(0xFF062E30);
const _mint = Color(0xFFD8F2EA);
const _background = Color(0xFFECF8F4);

/// Ulaşım kartı, gerçek servis bağlanana kadar oturumluk demo verisi kullanır.
class TransitCardScreen extends StatelessWidget {
  const TransitCardScreen({super.key});

  Future<void> _manageCard(BuildContext context) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Örnek kartı kaldır'),
        content: const Text('Demo kartı bu oturumdan kaldırmak ister misiniz?'),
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
                const Expanded(
                  child: Text(
                    'Ulaşım Kartım',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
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
            child: AnimatedBuilder(
              animation: TransitCardStore.instance,
              builder: (context, _) => TransitCardStore.instance.hasCard
                  ? _AddedCard(onManage: () => _manageCard(context))
                  : const _EmptyCard(),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/transit_card_empty.png',
              height: 190,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 25),
            const Text(
              'Henüz kart eklenmedi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Ulaşım kartınızı ekleyerek bilgilerinizi görüntüleyin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF526061),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => TransitCardStore.instance.addDemoCard(),
                icon: const Icon(Icons.add_card_rounded),
                label: const Text('Kart Ekle'),
                style: FilledButton.styleFrom(
                  backgroundColor: _teal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Demo için örnek kart eklenir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF526061), fontSize: 12),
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

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
    children: [
      TransitCardVisual(balanceLabel: TransitCardStore.instance.balanceLabel),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _ActionCard(
              icon: Icons.add_card_rounded,
              title: 'Bakiye Yükle',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Bakiye yüklemek için ulaşım kartı ve ödeme bağlantısı gerekli. Demo bakiyesi değişmez.',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionCard(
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
          color: _ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD4E2DE)),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.directions_bus_filled_outlined,
              color: Color(0xFF9EABAA),
              size: 36,
            ),
            SizedBox(height: 8),
            Text(
              'İşlem bilgisi henüz görüntülenemiyor.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF526061), fontSize: 14),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _mint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: _teal, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Kart ve bakiye örnektir. Gerçek bakiye ve işlemler için bağlantı gerekli.',
                style: TextStyle(color: _ink, fontSize: 13, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    elevation: 1,
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: _ink, size: 29),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
