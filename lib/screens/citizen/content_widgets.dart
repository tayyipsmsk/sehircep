// P-7.4 – Haberler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/widgets/empty_image_box.dart';

/// Haberlerin, ana sayfadaki durumların ve şehirdeki yerlerin ortak görselleri,
/// simgeleri ve bilgi listeleri.

const _images = <String, (String, Alignment)>{
  'park': ('assets/images/city_park.png', Alignment.center),
  'transport': ('assets/images/transport_hero.png', Alignment(.55, 0)),
  'water': ('assets/images/story_water.png', Alignment.center),
  'power': ('assets/images/story_power.png', Alignment.center),
  'roadwork': ('assets/images/story_roadwork.png', Alignment.center),
  'pharmacy': ('assets/images/story_pharmacy.png', Alignment.center),
  'assembly': ('assets/images/story_meeting.png', Alignment.center),
  'memorial': ('assets/images/story_memorial.png', Alignment.center),
  'bridge': ('assets/images/news_bridge.png', Alignment.center),
  'hospital': ('assets/images/news_hospital.png', Alignment.center),
  'concert': ('assets/images/news_concert.png', Alignment.center),
  'monument': ('assets/images/place_monument.png', Alignment.center),
  'castle': ('assets/images/place_castle.png', Alignment.center),
  'museum': ('assets/images/place_museum.png', Alignment.center),
  'streets': ('assets/images/place_streets.png', Alignment.center),
  'mosque': ('assets/images/place_mosque.png', Alignment.center),
  'swans': ('assets/images/place_swans.png', Alignment.center),
};

/// Halkaların simgesi ve durum ekranındaki görseli.
extension StoryChannelLook on StoryChannel {
  IconData get icon => switch (this) {
    StoryChannel.outage => Icons.water_drop_outlined,
    StoryChannel.power => Icons.bolt_outlined,
    StoryChannel.roadwork => Icons.construction_rounded,
    StoryChannel.pharmacy => Icons.medical_services_outlined,
    StoryChannel.assembly => Icons.groups_outlined,
    StoryChannel.notices => Icons.volunteer_activism_outlined,
  };

  /// [ContentImage] görselinin adı.
  String get image => switch (this) {
    StoryChannel.outage => 'water',
    StoryChannel.power => 'power',
    StoryChannel.roadwork => 'roadwork',
    StoryChannel.pharmacy => 'pharmacy',
    StoryChannel.assembly => 'assembly',
    StoryChannel.notices => 'memorial',
  };
}

extension NewsCategoryLook on NewsCategory {
  IconData get icon => switch (this) {
    NewsCategory.project => Icons.location_city_rounded,
    NewsCategory.event => Icons.celebration_rounded,
    NewsCategory.transport => Icons.directions_bus_rounded,
    NewsCategory.environment => Icons.park_rounded,
  };

  /// Görseli olmayan haberin çizim zemini.
  Color get color => switch (this) {
    NewsCategory.environment => const Color(0xFF9BB5A4),
    NewsCategory.event => const Color(0xFFB8A9A1),
    _ => const Color(0xFF92BBC4),
  };
}

/// Uygulamadaki hazır görsel. Adı yoksa ya da bilinmiyorsa [fallback], dosyası
/// yoksa boş görsel kutusu gösterilir.
class ContentImage extends StatelessWidget {
  const ContentImage(this.name, {super.key, required this.fallback});

  final String? name;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final image = _images[name];
    if (image == null) return fallback;
    final (asset, alignment) = image;
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: alignment,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const EmptyImageBox(),
    );
  }
}

/// Bilgi sayfalarının başındaki halka görseli.
class ChannelBanner extends StatelessWidget {
  const ChannelBanner(this.channel, {super.key});

  final StoryChannel channel;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 150,
      child: ContentImage(
        channel.image,
        fallback: ColoredBox(
          color: AppBrand.softTint,
          child: Icon(channel.icon, size: 54, color: AppBrand.primaryDark),
        ),
      ),
    ),
  );
}

/// Bilgi sayfalarındaki kartın başlığı ve açıklaması.
class ContentHeading extends StatelessWidget {
  const ContentHeading(this.title, {super.key, this.description = ''});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: AppBrand.ink,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      if (description.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            color: AppBrand.muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    ],
  );
}

/// Haberin görseli; yoksa kategorisinin çizimi.
class NewsImage extends StatelessWidget {
  const NewsImage(this.news, {super.key, this.iconSize = 54});

  final NewsItem news;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final color = news.category.color;
    return ContentImage(
      news.image,
      fallback: ColoredBox(
        color: color,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _CityIllustrationPainter(color)),
            Align(
              alignment: const Alignment(.62, -.2),
              child: Icon(
                news.category.icon,
                size: iconSize,
                color: Colors.white.withValues(alpha: .8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityIllustrationPainter extends CustomPainter {
  _CityIllustrationPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .28);
    canvas.drawCircle(Offset(size.width * .18, size.height * .27), 24, paint);
    paint.color = const Color(0xFF6B8F88).withValues(alpha: .65);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .70, size.width, size.height * .3),
      paint,
    );
    paint.color = const Color(0xFF456D70).withValues(alpha: .52);
    for (var i = 0; i < 7; i++) {
      final height = 20.0 + (i % 3) * 12;
      canvas.drawRect(
        Rect.fromLTWH(
          i * size.width / 7,
          size.height * .70 - height,
          size.width / 10,
          height,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CityIllustrationPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Haberin konusu, yerin türü gibi kısa etiket.
class ContentTag extends StatelessWidget {
  const ContentTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: AppBrand.primaryDark,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Boş satırla ayrılmış paragraflardan oluşan metin.
class ContentParagraphs extends StatelessWidget {
  const ContentParagraphs(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final paragraph in text.split('\n\n'))
        if (paragraph.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              paragraph.trim(),
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 14.5,
                height: 1.5,
              ),
            ),
          ),
    ],
  );
}

/// Bilgi satırları; her satır kendi simgesiyle.
class ContentDetailList extends StatelessWidget {
  const ContentDetailList(this.items, {super.key, this.onCard = true});

  final List<ContentDetail> items;

  /// Beyaz kartın içindeyse zemini koyulaşır; tek başına duruyorsa kendisi
  /// karttır.
  final bool onCard;

  static IconData _iconFor(String label) => switch (label) {
    'Mahalle' => Icons.location_on_outlined,
    'Saat' => Icons.schedule_rounded,
    'Tarih' => Icons.event_outlined,
    'Alan' => Icons.park_outlined,
    'Adres' || 'Yer' || 'Defin Yeri' => Icons.place_outlined,
    'Cenaze Namazı' => Icons.mosque_outlined,
    'Taziye' => Icons.home_outlined,
    'Trafik' => Icons.traffic_outlined,
    'Alternatif Yol' => Icons.alt_route_rounded,
    'Ücret' => Icons.confirmation_number_outlined,
    'Öne Çıkanlar' => Icons.star_outline_rounded,
    'Hizmetler' => Icons.checklist_rounded,
    _ => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: onCard ? AppBrand.background : AppBrand.card,
      borderRadius: BorderRadius.circular(onCard ? 14 : 18),
      border: onCard ? null : Border.all(color: AppBrand.cardBorder),
    ),
    child: Column(
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0)
            const Divider(height: 1, indent: 48, color: Color(0xFFDCE7E5)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(_iconFor(item.label), size: 20, color: AppBrand.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.value,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

/// Yer listesi (ör. nöbetçi eczaneler); dar ekranda okunması zor tablo yerine
/// kartlar.
class ContentPlaceList extends StatelessWidget {
  const ContentPlaceList(this.places, {super.key, required this.pharmacy});

  final List<ContentPlace> places;
  final bool pharmacy;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, place) in places.indexed)
        Container(
          margin: EdgeInsets.only(top: index == 0 ? 0 : 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppBrand.background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  pharmacy
                      ? Icons.local_pharmacy_outlined
                      : Icons.place_outlined,
                  size: 20,
                  color: AppBrand.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      place.address,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
