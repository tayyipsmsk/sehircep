import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Belediyenin yayımladığı vefat ilanları. Giriş yapmadan görülebilir.
class FuneralNoticesScreen extends StatefulWidget {
  const FuneralNoticesScreen({super.key});

  @override
  State<FuneralNoticesScreen> createState() => _FuneralNoticesScreenState();
}

class _FuneralNoticesScreenState extends State<FuneralNoticesScreen> {
  static const _filters = ['Bugün', 'Dün', 'Son 7 gün'];

  // Gerçek ilanlar Cenaze Hizmetleri biriminden gelene kadar örnek kayıtlar.
  static const _samples = [
    _Notice(
      name: 'Örnek ilan 1',
      district: 'Merkez Mahallesi',
      day: 'Bugün',
      prayer: 'İkindi namazı · Merkez Camii',
      cemetery: 'Merkez Mezarlığı',
      condolence: 'Merkez Mah. Örnek Sok. No: 5',
    ),
    _Notice(
      name: 'Örnek ilan 2',
      district: 'Cumhuriyet Mahallesi',
      day: 'Bugün',
      prayer: 'Öğle namazı · Cumhuriyet Camii',
      cemetery: 'Şehir Mezarlığı',
    ),
    _Notice(
      name: 'Örnek ilan 3',
      district: 'Güven Mahallesi',
      day: 'Dün',
      prayer: 'Öğle namazı · Mahalle Camii',
      cemetery: 'Şehir Mezarlığı',
      condolence: 'Güven Mah. Lale Sok. No: 12',
    ),
  ];

  String _filter = _filters.first;
  String _query = '';

  List<_Notice> get _visible {
    final query = _query.trim().toLowerCase();
    return _samples
        .where(
          (notice) =>
              (_filter == 'Son 7 gün' || notice.day == _filter) &&
              (query.isEmpty ||
                  '${notice.name} ${notice.district}'.toLowerCase().contains(
                    query,
                  )),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final notices = _visible;
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Vefat İlanları',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'İsim veya mahalle ara',
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                    filled: true,
                    fillColor: AppBrand.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppBrand.cardBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final filter in _filters)
                      AppChoiceChip(
                        label: filter,
                        selected: _filter == filter,
                        onSelected: () => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const SampleNote('Örnek ilanlar gösterilmektedir.'),
                const SizedBox(height: 12),
                if (notices.isEmpty)
                  const EmptyStateView(
                    icon: Icons.feed_outlined,
                    title: 'İlan bulunamadı',
                    message:
                        'Seçtiğiniz tarihte veya aramanıza uygun vefat ilanı '
                        'yok.',
                  )
                else
                  for (final notice in notices) _NoticeCard(notice),
                const SizedBox(height: 8),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: AppBrand.muted,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'İlanlar, ailenin onayıyla Cenaze Hizmetleri birimi '
                        'tarafından yayımlanır.',
                        style: TextStyle(color: AppBrand.muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class _Notice {
  const _Notice({
    required this.name,
    required this.district,
    required this.day,
    required this.prayer,
    required this.cemetery,
    this.condolence,
  });

  final String name;
  final String district;
  final String day;
  final String prayer;
  final String cemetery;
  final String? condolence;
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.notice);

  final _Notice notice;

  @override
  Widget build(BuildContext context) => AppPanel(
    margin: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice.name,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notice.district,
                    style: const TextStyle(color: AppBrand.muted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AppBrand.softTint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                notice.day,
                style: const TextStyle(
                  color: funeralTeal,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 24, color: AppBrand.cardBorder),
        InfoRow(
          icon: Icons.mosque_outlined,
          label: 'Cenaze namazı',
          value: notice.prayer,
        ),
        InfoRow(
          icon: Icons.landscape_outlined,
          label: 'Defin yeri',
          value: notice.cemetery,
        ),
        if (notice.condolence != null)
          InfoRow(
            icon: Icons.home_outlined,
            label: 'Taziye',
            value: notice.condolence!,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showFuneralLater(context, 'Yol tarifi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: funeralTeal,
                  side: const BorderSide(color: AppBrand.cardBorder),
                  minimumSize: const Size(0, 44),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.directions_outlined, size: 18),
                label: const FittedBox(child: Text('Yol Tarifi')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showFuneralLater(context, 'Paylaşım'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: funeralTeal,
                  side: const BorderSide(color: AppBrand.cardBorder),
                  minimumSize: const Size(0, 44),
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const FittedBox(child: Text('Paylaş')),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
