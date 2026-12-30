// P-15.3 – Hatlar, hat ayrıntısı ve yoldaki otobüsler

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/transit.dart';
import 'package:sehircep/screens/transport/transport_line_detail.dart';
import 'package:sehircep/screens/transport/transport_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Hat listesi; numara, güzergâh veya durak adıyla aranır.
class TransportLinesScreen extends StatefulWidget {
  const TransportLinesScreen({super.key});

  @override
  State<TransportLinesScreen> createState() => _TransportLinesScreenState();
}

class _TransportLinesScreenState extends State<TransportLinesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: transportAppBar('Hatlar'),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: TransitNetworkView(
            builder: (context, network) =>
                _lineList(network.linesMatching(_query)),
          ),
        ),
      ),
    ),
  );

  Widget _lineList(List<TransitLine> matching) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
    children: [
      TextField(
        onChanged: (value) => setState(() => _query = value),
        decoration: transportSearchDecoration(
          'Hat numarası, güzergâh veya durak',
        ),
      ),
      const SizedBox(height: 10),
      const SampleNote('Örnek hatlar ve sefer saatleri gösterilmektedir.'),
      const SizedBox(height: 12),
      if (matching.isEmpty)
        const EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'Hat bulunamadı',
          message:
              'Hat numarasını ya da durak adını kontrol edip yeniden deneyin.',
        )
      else
        for (final line in matching)
          _LineCard(
            line: line,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TransportLineDetailScreen(line: line),
              ),
            ),
          ),
    ],
  );
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line, required this.onTap});

  final TransitLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: AppBrand.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppBrand.cardBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              TransportLineBadge(line.number),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${line.route.first.stop.name} → ${line.route.last.stop.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        TransportInfoChip(
                          icon: Icons.place_outlined,
                          text: '${line.route.length} durak',
                        ),
                        TransportInfoChip(
                          icon: Icons.schedule_rounded,
                          text: 'Her ${line.headwayMinutes} dk',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
            ],
          ),
        ),
      ),
    ),
  );
}
