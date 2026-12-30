// P-15.2 – Ulaşım girişi ve ortak bileşenler

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/repositories/transit_repository.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Ulaşım ekranlarında ortak kullanılan parçalar.

/// Ulaşım ekranlarının üst çubuğu.
PreferredSizeWidget transportAppBar(String title) => AppBar(
  backgroundColor: AppBrand.background,
  surfaceTintColor: Colors.transparent,
  centerTitle: false,
  title: Text(
    title,
    style: const TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
  ),
);

/// Ulaşım ekranlarındaki ana düğmenin görünümü.
final transportButtonStyle = FilledButton.styleFrom(
  backgroundColor: AppBrand.primaryDark,
  padding: const EdgeInsets.symmetric(vertical: 15),
  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

/// Durakları ve hatları yükler; yüklenirken, hata olduğunda ve kayıt yokken
/// ortak görünümleri gösterir.
class TransitNetworkView extends StatefulWidget {
  const TransitNetworkView({super.key, required this.builder});

  final Widget Function(BuildContext context, TransitNetwork network) builder;

  @override
  State<TransitNetworkView> createState() => _TransitNetworkViewState();
}

class _TransitNetworkViewState extends State<TransitNetworkView> {
  late Future<TransitNetwork> _network;

  @override
  void initState() {
    super.initState();
    _network = TransitRepository.instance.fetchNetwork();
  }

  void _retry() => setState(() {
    _network = TransitRepository.instance.fetchNetwork();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _network,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: LoadingView());
      }
      if (snapshot.error case final error?) {
        return Center(
          child: SingleChildScrollView(
            child: ErrorRetryView(
              message: error is AppFailure
                  ? error.message
                  : 'Lütfen tekrar deneyin.',
              onRetry: _retry,
            ),
          ),
        );
      }
      final network = snapshot.requireData;
      if (network.stops.isEmpty || network.lines.isEmpty) {
        return const Center(
          child: EmptyStateView(
            icon: Icons.directions_bus_outlined,
            title: 'Henüz hat bilgisi yok',
            message: 'Hatlar ve duraklar eklendiğinde burada görünür.',
          ),
        );
      }
      return widget.builder(context, network);
    },
  );
}

/// Otobüsün gelişine kalan süre: "Şimdi", "6 dk"; bir saat ve sonrası için
/// saat, ör. "18.40".
String waitLabel(DateTime time, DateTime now) {
  final minute = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  final minutes = time.difference(minute).inMinutes;
  if (minutes < 1) return 'Şimdi';
  return minutes < 60 ? '$minutes dk' : clockTime(time);
}

/// [waitLabel] altındaki açıklama: sonraki otobüsün saati; ilk otobüs bir
/// saatten uzaksa günü.
String waitDetail(List<DateTime> times, DateTime now) {
  if (times.first.difference(now).inMinutes >= 60) {
    return nearDay(times.first, now);
  }
  return times.length < 2 ? '' : 'sonraki ${clockTime(times[1])}';
}

/// Otobüsün gelişine kalan süre ve altında sonraki sefer.
class WaitTime extends StatelessWidget {
  const WaitTime({super.key, required this.times, required this.now});

  final List<DateTime> times;
  final DateTime now;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        waitLabel(times.first, now),
        style: const TextStyle(
          color: AppBrand.primaryDark,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        waitDetail(times, now),
        style: const TextStyle(color: AppBrand.muted, fontSize: 11.5),
      ),
    ],
  );
}

/// Arama kutusunun görünümü.
InputDecoration transportSearchDecoration(String hint) => InputDecoration(
  hintText: hint,
  prefixIcon: const Icon(Icons.search_rounded),
  isDense: true,
  filled: true,
  fillColor: AppBrand.card,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: AppBrand.cardBorder),
  ),
);

/// Hat numarasını gösteren turkuaz kutu, ör. "101".
class TransportLineBadge extends StatelessWidget {
  const TransportLineBadge(this.number, {super.key, this.size = 48});

  final String number;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppBrand.primaryDark,
      borderRadius: BorderRadius.circular(size * .28),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          number,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * .36,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}

/// İki seçenekli düğme grubu (Gidiş / Dönüş, Duraklar / Sefer Saatleri).
class TransportSegmented extends StatelessWidget {
  const TransportSegmented({
    super.key,
    required this.first,
    required this.second,
    required this.secondSelected,
    required this.onChanged,
  });

  final String first;
  final String second;
  final bool secondSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Row(
      children: [
        _segment(first, !secondSelected, () => onChanged(false)),
        _segment(second, secondSelected, () => onChanged(true)),
      ],
    ),
  );

  Widget _segment(String text, bool selected, VoidCallback onTap) => Expanded(
    child: Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppBrand.primaryDark : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : AppBrand.ink,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Küçük bilgi etiketi, ör. "3 durak" veya "Her 15 dk".
class TransportInfoChip extends StatelessWidget {
  const TransportInfoChip({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppBrand.primaryDark),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppBrand.primaryDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
