import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';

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
