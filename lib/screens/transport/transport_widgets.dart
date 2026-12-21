import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

/// Ulaşım ekranlarında ortak kullanılan parçalar.

/// Ulaşım ekranlarının üst çubuğu.
PreferredSizeWidget transportAppBar(String title) => AppBar(
  backgroundColor: AppBrand.background,
  surfaceTintColor: Colors.transparent,
  centerTitle: false,
  title: Text(
    title,
    style: const TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
  ),
);

/// Arama kutusunun görünümü.
InputDecoration transportSearchDecoration(String hint) => InputDecoration(
  hintText: hint,
  prefixIcon: const Icon(Icons.search_rounded),
  isDense: true,
  filled: true,
  fillColor: AppBrand.card,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppBrand.cardBorder),
  ),
);

/// Hat numarasını gösteren turkuaz kutu, ör. "101".
class TransportLineBadge extends StatelessWidget {
  const TransportLineBadge(this.number, {super.key, this.size = 48});

  final String number;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppBrand.primaryDark,
      borderRadius: BorderRadius.circular(size * .28),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * .36,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

/// İki seçenekli düğme grubu (Gidiş / Dönüş, Duraklar / Sefer Saatleri).
class TransportSegmented extends StatelessWidget {
  const TransportSegmented({
    super.key,
    required this.first,
    required this.second,
    required this.secondSelected,
    required this.onChanged,
  });

  final String first;
  final String second;
  final bool secondSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Row(
      children: [
        _segment(first, !secondSelected, () => onChanged(false)),
        _segment(second, secondSelected, () => onChanged(true)),
      ],
    ),
  );

  Widget _segment(String text, bool selected, VoidCallback onTap) => Expanded(
    child: Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppBrand.primaryDark : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : AppBrand.ink,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Küçük bilgi etiketi, ör. "3 durak" veya "Her 15 dk".
class TransportInfoChip extends StatelessWidget {
  const TransportInfoChip({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppBrand.primaryDark),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppBrand.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
