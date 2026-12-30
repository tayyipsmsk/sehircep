// P-7.5 – Kent Rehberi, Şehrimizi Keşfet, Tesisler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/city_place.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/place_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';

void openPlace(BuildContext context, CityPlace place) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => PlaceDetailScreen(place)));

/// Görülecek yerin ya da tesisin tanıtımı, haritadaki yeri ve yol tarifi.
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen(this.place, {super.key});

  final CityPlace place;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(place.type.label),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: place.image == null ? 120 : 200,
                  child: PlaceImage(place, iconSize: 54),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                place.name,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              PlaceDistrict(place),
              if (place.summary.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  place.summary,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 14.5,
                    height: 1.4,
                  ),
                ),
              ],
              if (place.details.isNotEmpty) ...[
                const SizedBox(height: 16),
                ContentDetailList(place.details, onCard: false),
              ],
              ContentParagraphs(place.body),
              const SizedBox(height: 18),
              MapPreview(point: place.location, height: 160),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => openDirections(context, place.location),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: AppBrand.primaryDark,
                ),
                icon: const Icon(Icons.directions_outlined, size: 20),
                label: const Text('Yol Tarifi Al'),
              ),
              if (place.sample) ...[
                const SizedBox(height: 14),
                const SampleNote(
                  'Örnek kayıttır; gitmeden önce çalışma saatlerini kontrol '
                  'edin.',
                ),
              ] else if (place.image != null) ...[
                const SizedBox(height: 14),
                const SampleNote('Görsel temsilîdir.'),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
