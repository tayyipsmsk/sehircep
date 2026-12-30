// P-15.4 – Duraklar

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';

/// Kaydırılabilir durak listesi. Seçilen durağı döner; vazgeçilirse `null`.
/// [selected] işaretlenir, [excluded] (öbür alanda seçili durak) listelenmez.
Future<TransitStop?> showStopListSheet(
  BuildContext context, {
  required String title,
  required TransitNetwork network,
  TransitStop? selected,
  TransitStop? excluded,
}) => showModalBottomSheet<TransitStop>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: AppBrand.card,
  builder: (_) => _StopListSheet(
    title: title,
    network: network,
    selected: selected,
    excluded: excluded,
  ),
);

class _StopListSheet extends StatefulWidget {
  const _StopListSheet({
    required this.title,
    required this.network,
    required this.selected,
    required this.excluded,
  });

  final String title;
  final TransitNetwork network;
  final TransitStop? selected;
  final TransitStop? excluded;

  @override
  State<_StopListSheet> createState() => _StopListSheetState();
}

class _StopListSheetState extends State<_StopListSheet> {
  final _scroll = ScrollController();
  String _query = '';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stops = [
      for (final stop in widget.network.stopsMatching(_query))
        if (stop != widget.excluded) stop,
    ];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return FractionallySizedBox(
      // Klavye açılınca liste için yer kalsın diye pencere büyür.
      heightFactor: keyboard > 0 ? 1 : .72,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
              child: Text(
                widget.title,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: transportSearchDecoration('Durak ara'),
              ),
            ),
            Expanded(
              child: stops.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Bu adla bir durak bulunamadı.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppBrand.muted),
                      ),
                    )
                  : Scrollbar(
                      controller: _scroll,
                      // Listenin kaydığı baştan görünsün.
                      thumbVisibility: true,
                      child: ListView.separated(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                        itemCount: stops.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: 60,
                          endIndent: 14,
                          color: AppBrand.cardBorder,
                        ),
                        itemBuilder: (context, index) => _StopTile(
                          stop: stops[index],
                          lines: widget.network.linesAt(stops[index]),
                          selected: stops[index] == widget.selected,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({
    required this.stop,
    required this.lines,
    required this.selected,
  });

  final TransitStop stop;
  final List<TransitLine> lines;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: selected,
    selectedColor: AppBrand.primaryDark,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    leading: const Icon(
      Icons.directions_bus_rounded,
      color: AppBrand.primaryDark,
    ),
    title: Text(
      stop.name,
      style: const TextStyle(
        color: AppBrand.ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: lines.isEmpty
        ? null
        : Text(
            '${lines.length > 1 ? 'Hatlar' : 'Hat'}: '
            '${[for (final line in lines) line.number].join(', ')}',
            style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
          ),
    trailing: selected
        ? const Icon(Icons.check_rounded, color: AppBrand.primaryDark)
        : null,
    onTap: () => Navigator.of(context).pop(stop),
  );
}
