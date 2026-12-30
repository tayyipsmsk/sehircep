// P-16.1 – Eczaneler ekranı

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/city_status.dart';
import 'package:sehircep/providers/live_data.dart';
import 'package:sehircep/repositories/city_content_repository.dart';
import 'package:sehircep/screens/citizen/content_widgets.dart';
import 'package:sehircep/screens/citizen/nearby_place_list.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/now_builder.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Menüdeki bölümün ve sayfanın adı.
const pharmaciesTitle = 'Eczaneler';

/// O anda hizmet veren eczaneler: gündüz açık olanlar, mesai bitince
/// nöbetçiler. Kullanıcıya uzaklığına göre sıralanır; ada ve adrese göre
/// aranır.
class PharmaciesScreen extends StatefulWidget {
  const PharmaciesScreen({super.key});

  @override
  State<PharmaciesScreen> createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends State<PharmaciesScreen> {
  final _status = CityStatus();
  final _pharmacies = LiveData(CityContentRepository.instance.watchPharmacies);
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _status.dispose();
    _pharmacies.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
    _searching = !_searching;
    _query = '';
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(
      pharmaciesTitle,
      actions: [
        IconButton(
          tooltip: _searching ? 'Aramayı kapat' : 'Eczane ara',
          onPressed: _toggleSearch,
          icon: Icon(
            _searching ? Icons.close_rounded : Icons.search_rounded,
            color: AppBrand.primaryDark,
          ),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              if (_searching) _buildSearch(),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([_status, _pharmacies]),
                  builder: (context, _) => NowBuilder(
                    builder: (context, now) => ListView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: _content(now),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildSearch() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
    child: TextField(
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: 'Eczane adı, mahalle veya sokak ara',
        hintStyle: const TextStyle(fontSize: 14, color: AppBrand.muted),
        prefixIcon: const Icon(Icons.search_rounded, color: AppBrand.muted),
        isDense: true,
        filled: true,
        fillColor: AppBrand.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppBrand.cardBorder),
        ),
      ),
    ),
  );

  List<Widget> _content(DateTime now) {
    const channel = StoryChannel.pharmacy;
    final duty = _status.storiesOf(channel, now);
    if (duty?.firstOrNull case final shift?) {
      return _list(
        title: shift.headline,
        description: shift.description,
        places: shift.places,
        sample: shift.sample,
      );
    }
    final open = [
      for (final pharmacy in _pharmacies.value ?? const <Pharmacy>[])
        if (pharmacy.isOpen(now)) pharmacy,
    ];
    if (open.isNotEmpty) {
      return _list(
        title: 'Açık eczaneler',
        description: _openHours(open, now),
        places: [for (final pharmacy in open) pharmacy.place],
        sample: open.any((pharmacy) => pharmacy.sample),
        note: duty == null ? null : _status.emptyText(channel, now),
      );
    }
    final pharmaciesError = _pharmacies.value == null
        ? _pharmacies.error
        : null;
    if (_status.errorOf(channel) ?? pharmaciesError case final message?) {
      return [
        ErrorRetryView(
          message: message,
          onRetry: () {
            _status.retryFailed();
            if (pharmaciesError != null) _pharmacies.retry();
          },
        ),
      ];
    }
    if (duty == null || _pharmacies.value == null) return const [LoadingView()];
    return [
      EmptyStateView(
        icon: channel.icon,
        title: 'Şu an açık eczane yok',
        message: _status.emptyText(channel, now),
      ),
    ];
  }

  /// Hepsinin çalışma saati aynıysa saatler de yazılır.
  static String _openHours(List<Pharmacy> open, DateTime now) {
    final hours = {
      for (final pharmacy in open) (pharmacy.opensAt, pharmacy.closesAt),
    };
    if (hours.length > 1) return longDate(now);
    final (opensAt, closesAt) = hours.single;
    String clock(int minute) => clockTime(DateTime(2000, 1, 1, 0, minute));
    return '${longDate(now)} ${clock(opensAt)} – ${clock(closesAt)}';
  }

  List<Widget> _list({
    required String title,
    required String description,
    required List<ContentPlace> places,
    required bool sample,
    String? note,
  }) => [
    // Ararken sonuçlara yer açılır.
    if (!_searching) ...[
      const ChannelBanner(StoryChannel.pharmacy),
      const SizedBox(height: 12),
    ],
    AppPanel(
      key: const ValueKey('eczaneler'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ContentHeading(title, description: description),
          const SizedBox(height: 10),
          NearbyPlaceList(places, query: _query),
        ],
      ),
    ),
    if (note != null) ...[const SizedBox(height: 14), SampleNote(note)],
    if (sample) ...[
      const SizedBox(height: 14),
      const SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.'),
    ],
  ];
}
