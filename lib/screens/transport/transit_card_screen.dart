// P-15.5 – Ulaşım Kartım

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/money_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/screens/transport/transit_card_sheets.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_image_box.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';
import 'package:sehircep/widgets/transit_card_visual.dart';

/// Vatandaşın ulaşım kartı: ekleme, bakiye yükleme, hareketler ve kaldırma.
class TransitCardScreen extends StatefulWidget {
  const TransitCardScreen({super.key, required this.ownerId});

  final String ownerId;

  @override
  State<TransitCardScreen> createState() => _TransitCardScreenState();
}

class _TransitCardScreenState extends State<TransitCardScreen> {
  late final _card = LiveData(
    () => TransitCardRepository.instance.watchCard(widget.ownerId),
  );

  @override
  void dispose() {
    _card.dispose();
    super.dispose();
  }

  void _message(String? message) {
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addCard() async =>
      _message(await showAddCardSheet(context, widget.ownerId));

  Future<void> _topUp(TransitCard card) async =>
      _message(await showTopUpSheet(context, card));

  Future<void> _removeCard(TransitCard card) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kartı kaldır'),
        content: Text(
          '${card.maskedNumber} numaralı kart hesabınızdan kaldırılacak. '
          'Bakiyesi kartta kalır; aynı numarayla yeniden eklerseniz geri '
          'gelir.',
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
    if (remove != true) return;
    try {
      await TransitCardRepository.instance.removeCard(card.id);
      _message('Kart hesabınızdan kaldırıldı.');
    } on AppFailure catch (failure) {
      _message(failure.message);
    }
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
            listenable: _card,
            builder: (context, _) {
              if (_card.error case final message?) {
                return SingleChildScrollView(
                  child: ErrorRetryView(message: message, onRetry: _card.retry),
                );
              }
              if (_card.loading) return const LoadingView();
              final card = _card.value;
              if (card == null) return _EmptyCard(onAdd: _addCard);
              return _AddedCard(
                key: ValueKey(card.id),
                card: card,
                onTopUp: () => _topUp(card),
                onRemove: () => _removeCard(card),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.onAdd});

  final VoidCallback onAdd;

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
              errorBuilder: (_, _, _) => ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: const SizedBox(
                  width: 270,
                  height: 180,
                  child: EmptyImageBox(),
                ),
              ),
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
                style: transportButtonStyle,
                onPressed: onAdd,
                icon: const Icon(Icons.add_card_rounded),
                label: const Text('Kart Ekle'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kart sistemi deneme amaçlıdır; yeni kartın bakiyesi sıfırdır.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppBrand.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AddedCard extends StatefulWidget {
  const _AddedCard({
    super.key,
    required this.card,
    required this.onTopUp,
    required this.onRemove,
  });

  final TransitCard card;
  final VoidCallback onTopUp;
  final VoidCallback onRemove;

  @override
  State<_AddedCard> createState() => _AddedCardState();
}

class _AddedCardState extends State<_AddedCard> {
  late final _transactions = LiveData(
    () => TransitCardRepository.instance.watchTransactions(widget.card),
  );

  @override
  void dispose() {
    _transactions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
    children: [
      TransitCardVisual(
        number: widget.card.maskedNumber,
        balanceLabel: liraText(widget.card.balance),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: _ActionButton(
              icon: Icons.add_card_rounded,
              title: 'Bakiye Yükle',
              onTap: widget.onTopUp,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionButton(
              icon: Icons.credit_card_off_outlined,
              title: 'Kartı Kaldır',
              onTap: widget.onRemove,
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
      ListenableBuilder(
        listenable: _transactions,
        builder: (_, _) => _history(),
      ),
      const SizedBox(height: 10),
      const SampleNote(
        'Kart sistemi deneme amaçlıdır; yüklemelerde gerçek ödeme alınmaz.',
      ),
    ],
  );

  Widget _history() {
    if (_transactions.error case final message?) {
      return ErrorBanner(message: message, onRetry: _transactions.retry);
    }
    final transactions = _transactions.value;
    if (transactions == null) {
      return const LoadingView(message: 'İşlemler yükleniyor…');
    }
    if (transactions.isEmpty) {
      return const AppPanel(
        padding: EdgeInsets.zero,
        child: EmptyStateView(
          icon: Icons.receipt_long_outlined,
          title: 'Henüz işlem yok',
          message: 'Bakiye yüklediğinizde işlemleriniz burada listelenir.',
        ),
      );
    }
    final now = DateTime.now();
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      child: Column(
        children: [
          for (final (i, item) in transactions.indexed)
            _TransactionRow(transaction: item, now: now, divider: i > 0),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.now,
    required this.divider,
  });

  final CardTransaction transaction;
  final DateTime now;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final topUp = transaction.type == CardTransactionType.topUp;
    return Container(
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
                  topUp ? 'Bakiye yükleme' : 'Biniş',
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  topUp ? 'Mobil uygulama' : transaction.line,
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
                '${topUp ? '+' : '−'}${liraText(transaction.amount)}',
                style: TextStyle(
                  color: topUp ? const Color(0xFF398B61) : AppBrand.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                relativeTime(transaction.createdAt, now),
                style: const TextStyle(color: AppBrand.muted, fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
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
