import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// İsimle mezar yeri arama. Giriş yapmadan kullanılabilir.
class GraveSearchScreen extends StatefulWidget {
  const GraveSearchScreen({super.key});

  @override
  State<GraveSearchScreen> createState() => _GraveSearchScreenState();
}

class _GraveSearchScreenState extends State<GraveSearchScreen> {
  static const _allCemeteries = 'Tümü';
  static const _cemeteries = [
    _allCemeteries,
    'Merkez Mezarlığı',
    'Şehir Mezarlığı',
  ];

  // Mezarlık kayıtları Cenaze Hizmetleri biriminden gelene kadar örnekler.
  static const _records = [
    _Grave(
      name: 'Örnek kayıt 1',
      cemetery: 'Merkez Mezarlığı',
      block: '12',
      parcel: '48',
      row: '3',
      burialDate: '14.03.2019',
    ),
    _Grave(
      name: 'Örnek kayıt 2',
      cemetery: 'Şehir Mezarlığı',
      block: '4',
      parcel: '17',
      row: '9',
      burialDate: '02.11.2021',
    ),
    _Grave(
      name: 'Örnek kayıt 3',
      cemetery: 'Merkez Mezarlığı',
      block: '7',
      parcel: '21',
      row: '1',
      burialDate: '27.06.2016',
    ),
    _Grave(
      name: 'Örnek kayıt 4',
      cemetery: 'Şehir Mezarlığı',
      block: '9',
      parcel: '5',
      row: '12',
      burialDate: '08.01.2024',
    ),
  ];

  String _query = '';
  String _cemetery = _allCemeteries;

  /// Türkçe harfleri sadeleştirir; "Ornek" ve "örnek" aynı sonucu verir.
  static String _normalize(String text) {
    const from = 'İIıÖöÜüŞşÇçĞğ';
    const to = 'iiioouussccgg';
    final buffer = StringBuffer();
    for (final char in text.split('')) {
      final index = from.indexOf(char);
      buffer.write(index == -1 ? char.toLowerCase() : to[index]);
    }
    return buffer.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_query);
    final searching = query.length >= 2;
    final results = searching
        ? _records
              .where(
                (grave) =>
                    (_cemetery == _allCemeteries ||
                        grave.cemetery == _cemetery) &&
                    _normalize(grave.name).contains(query),
              )
              .toList()
        : const <_Grave>[];
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Mezar Yeri Bul',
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
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: 'Ad soyad ile arayın',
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
                  runSpacing: 8,
                  children: [
                    for (final cemetery in _cemeteries)
                      AppChoiceChip(
                        label: cemetery,
                        selected: _cemetery == cemetery,
                        onSelected: () => setState(() => _cemetery = cemetery),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const SampleNote('Örnek kayıtları görmek için “örnek” yazın.'),
                const SizedBox(height: 8),
                if (!searching)
                  const EmptyStateView(
                    icon: Icons.travel_explore,
                    title: 'Aradığınız kişinin adını yazın',
                    message:
                        'Ad ve soyadın ilk harflerini yazmanız yeterli. '
                        'Mezarlık seçerek sonuçları daraltabilirsiniz.',
                  )
                else if (results.isEmpty)
                  EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Kayıt bulunamadı',
                    message:
                        'Yazımı kontrol edin ya da bilgi almak için Cenaze '
                        'Hizmetleri Hattı’nı arayın.',
                    action: TextButton.icon(
                      onPressed: () => callFuneralHotline(context),
                      icon: const Icon(Icons.call_outlined, size: 18),
                      label: const Text('Hattı Ara'),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 10),
                    child: Text(
                      '${results.length} kayıt bulundu',
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (final grave in results) _GraveCard(grave),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class _Grave {
  const _Grave({
    required this.name,
    required this.cemetery,
    required this.block,
    required this.parcel,
    required this.row,
    required this.burialDate,
  });

  final String name;
  final String cemetery;
  final String block;
  final String parcel;
  final String row;
  final String burialDate;
}

class _GraveCard extends StatelessWidget {
  const _GraveCard(this.grave);

  final _Grave grave;

  @override
  Widget build(BuildContext context) => AppPanel(
    margin: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          grave.name,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Defin tarihi: ${grave.burialDate}',
          style: const TextStyle(color: AppBrand.muted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: funeralTeal,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                grave.cemetery,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _PlotValue(label: 'Ada', value: grave.block),
            const SizedBox(width: 8),
            _PlotValue(label: 'Parsel', value: grave.parcel),
            const SizedBox(width: 8),
            _PlotValue(label: 'Sıra', value: grave.row),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => showFuneralLater(context, 'Yol tarifi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: funeralTeal,
              side: const BorderSide(color: AppBrand.cardBorder),
              minimumSize: const Size(0, 44),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.directions_outlined, size: 18),
            label: const Text('Yol Tarifi'),
          ),
        ),
      ],
    ),
  );
}

class _PlotValue extends StatelessWidget {
  const _PlotValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppBrand.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: AppBrand.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );
}
