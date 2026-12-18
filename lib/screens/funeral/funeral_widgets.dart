import 'package:flutter/material.dart';

import 'package:kentbag/core/theme/app_brand.dart';

/// Cenaze ekranlarında ortak kullanılan parçalar.
const funeralTeal = AppBrand.primaryDark;

/// Hat numarası il ayarlarıyla birlikte eklenecek; o zamana kadar bilgi verir.
void callFuneralHotline(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        content: Text('Cenaze Hizmetleri Hattı numarası henüz eklenmedi.'),
      ),
    );
}

/// Konum bağlantısı gelene kadar yol tarifi ve paylaşım için bilgi verir.
void showFuneralLater(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what henüz bağlantılı değil.')));
}

/// Ekranların üst kısmında duran öne çıkarılmış hat kartı.
class FuneralHotlineCard extends StatelessWidget {
  const FuneralHotlineCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
    decoration: BoxDecoration(
      color: funeralTeal,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.phone_in_talk_outlined,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cenaze Hizmetleri Hattı',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Nakil ve defin işlemleri için hemen arayın.',
                style: TextStyle(
                  color: Color(0xDDFFFFFF),
                  fontSize: 12.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: () => callFuneralHotline(context),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: funeralTeal,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          icon: const Icon(Icons.call, size: 18),
          label: const Text(
            'Ara',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
}

/// Beyaz, ince kenarlı içerik kartı.
class FuneralPanel extends StatelessWidget {
  const FuneralPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: child,
  );
}

/// Açık zemin üzerinde turkuaz ikon kutusu.
class FuneralTintedIcon extends StatelessWidget {
  const FuneralTintedIcon(this.icon, {super.key, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(icon, color: funeralTeal, size: size * .52),
  );
}

/// İkon, etiket ve değerden oluşan bilgi satırı.
class FuneralInfoRow extends StatelessWidget {
  const FuneralInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.labelWidth = 104,
  });

  final IconData icon;
  final String label;
  final String value;
  final double labelWidth;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: funeralTeal),
        const SizedBox(width: 10),
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: const TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Ekranlardaki "örnek veri" bilgisini gösteren küçük rozet.
class FuneralSampleBadge extends StatelessWidget {
  const FuneralSampleBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.info_outline_rounded, size: 15, color: AppBrand.muted),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(color: AppBrand.muted, fontSize: 12),
        ),
      ),
    ],
  );
}

/// Seçilebilir, yuvarlak kenarlı filtre etiketi.
class FuneralChoiceChip extends StatelessWidget {
  const FuneralChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    avatar: icon == null
        ? null
        : Icon(icon, size: 18, color: selected ? Colors.white : funeralTeal),
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => onSelected(),
    selectedColor: funeralTeal,
    backgroundColor: AppBrand.card,
    side: BorderSide(color: selected ? funeralTeal : AppBrand.cardBorder),
    labelStyle: TextStyle(
      color: selected ? Colors.white : AppBrand.ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
    shape: const StadiumBorder(),
  );
}
