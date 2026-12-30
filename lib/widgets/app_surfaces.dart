// P-2.3 – Ortak yüzeyler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

/// Hizmet ekranlarında ortak kullanılan kart, satır ve etiketler.

/// Hizmet ekranlarının sade üst çubuğu: zeminle aynı renk, sola hizalı başlık.
PreferredSizeWidget screenAppBar(
  String title, {
  List<Widget> actions = const [],
}) => AppBar(
  backgroundColor: AppBrand.background,
  surfaceTintColor: Colors.transparent,
  centerTitle: false,
  title: Text(
    title,
    style: const TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
  ),
  actions: actions,
);

/// Beyaz, ince kenarlı içerik kartı.
class AppPanel extends StatelessWidget {
  const AppPanel({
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
class TintedIcon extends StatelessWidget {
  const TintedIcon(this.icon, {super.key, this.size = 44});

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
    child: Icon(icon, color: AppBrand.primaryDark, size: size * .52),
  );
}

/// İkon, etiket ve değerden oluşan bilgi satırı.
class InfoRow extends StatelessWidget {
  const InfoRow({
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
        Icon(icon, size: 19, color: AppBrand.primaryDark),
        const SizedBox(width: 10),
        SizedBox(
          // Telefonun yazı boyutuyla genişler; etiket değere değmez.
          width: MediaQuery.textScalerOf(context).scale(labelWidth),
          child: Text(
            label,
            style: const TextStyle(color: AppBrand.muted, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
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

/// Ekranlardaki "örnek veri" bilgisini gösteren küçük not.
class SampleNote extends StatelessWidget {
  const SampleNote(this.text, {super.key});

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
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  /// Seçili değilken simgenin rengi.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    avatar: icon == null
        ? null
        : Icon(
            icon,
            size: 18,
            color: selected ? Colors.white : iconColor ?? AppBrand.primaryDark,
          ),
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => onSelected(),
    selectedColor: AppBrand.primaryDark,
    backgroundColor: AppBrand.card,
    side: BorderSide(
      color: selected ? AppBrand.primaryDark : AppBrand.cardBorder,
    ),
    labelStyle: TextStyle(
      color: selected ? Colors.white : AppBrand.ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
    shape: const StadiumBorder(),
  );
}

/// Modül giriş ekranlarındaki hizmet kartı. [badge] verilirse kilit
/// ikonuyla (ör. "Giriş gerekir"), [footer] verilirse kartın altında gösterilir.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.status,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

  /// Açıklamanın altındaki durum etiketi.
  final Widget? status;
  final Widget? footer;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TintedIcon(icon, size: 48),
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
                        if (status != null) ...[
                          const SizedBox(height: 8),
                          status!,
                        ],
                        if (badge != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: AppBrand.primaryDark,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  badge!,
                                  style: const TextStyle(
                                    color: AppBrand.primaryDark,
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
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppBrand.muted,
                  ),
                ],
              ),
              if (footer != null) ...[const SizedBox(height: 14), footer!],
            ],
          ),
        ),
      ),
    ),
  );
}
