// P-2.7 – Görsel yerleri

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

/// Görsel dosyası bulunmayan yerde görünen boş görsel kutusu. Bulunduğu alanı
/// doldurur; ekran okuyucuya okutulmaz.
class EmptyImageBox extends StatelessWidget {
  const EmptyImageBox({
    super.key,
    this.color = AppBrand.softTint,
    this.iconColor = AppBrand.muted,
    this.alignment = Alignment.center,
  });

  final Color color;
  final Color iconColor;

  /// Simgenin yeri; üstünde yazı olan görselde yazıya değmesin diye verilir.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: color,
      child: Align(
        alignment: alignment,
        child: Icon(Icons.image_outlined, size: 36, color: iconColor),
      ),
    ),
  );
}
