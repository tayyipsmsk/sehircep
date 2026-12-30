// P-7.5 – Kent Rehberi, Şehrimizi Keşfet, Tesisler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_place.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';

/// Şehirdeki yerlerin ortak simgeleri, renkleri ve görseli.

extension PlaceGroupLook on PlaceGroup {
  IconData get icon => switch (this) {
    PlaceGroup.sight => Icons.photo_camera_rounded,
    PlaceGroup.facility => Icons.apartment_rounded,
  };

  /// Haritadaki iğnenin rengi.
  Color get color => switch (this) {
    PlaceGroup.sight => const Color(0xFFB4552D),
    PlaceGroup.facility => AppBrand.primary,
  };
}

extension PlaceTypeLook on PlaceType {
  IconData get icon => switch (this) {
    PlaceType.historic => Icons.account_balance_rounded,
    PlaceType.museum => Icons.museum_rounded,
    PlaceType.park => Icons.park_rounded,
    PlaceType.library => Icons.local_library_rounded,
    PlaceType.sports => Icons.sports_basketball_rounded,
    PlaceType.culture => Icons.theater_comedy_rounded,
    PlaceType.youth => Icons.diversity_3_rounded,
  };
}

/// Yerin görseli; yoksa türünün simgesi.
class PlaceImage extends StatelessWidget {
  const PlaceImage(this.place, {super.key, this.iconSize = 30});

  final CityPlace place;
  final double iconSize;

  @override
  Widget build(BuildContext context) => ContentImage(
    place.image,
    fallback: ColoredBox(
      color: AppBrand.softTint,
      child: Icon(place.type.icon, size: iconSize, color: AppBrand.primaryDark),
    ),
  );
}

/// Yerin mahallesi ve ilçesi; yazılmamışsa yer kaplamaz.
class PlaceDistrict extends StatelessWidget {
  const PlaceDistrict(this.place, {super.key});

  final CityPlace place;

  @override
  Widget build(BuildContext context) => place.district.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppBrand.muted,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  place.district,
                  style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
                ),
              ),
            ],
          ),
        );
}
