import 'package:flutter/material.dart';

const _teal = Color(0xFF07575E);
const _ink = Color(0xFF062E30);
const _background = Color(0xFFECF8F4);
const _mint = Color(0xFFD8F2EA);

class _SampleLine {
  const _SampleLine(this.number, this.name, this.stops);
  final String number;
  final String name;
  final List<String> stops;
}

const _lines = [
  _SampleLine('101', 'Merkez – Üniversite', [
    'Merkez Meydanı', 'Belediye', 'Üniversite',
  ]),
  _SampleLine('102', 'Meydan – Hastane', [
    'Merkez Meydanı', 'Belediye', 'Şehir Hastanesi',
  ]),
];

String _searchKey(String value) => value
    .replaceAll('İ', 'i')
    .replaceAll('I', 'ı')
    .toLowerCase();

/// Örnek hat listesi; gerçek ulaşım servisi henüz bağlanmadı.
class TransportLinesScreen extends StatefulWidget {
  const TransportLinesScreen({super.key});

  @override
  State<TransportLinesScreen> createState() => _TransportLinesScreenState();
}

class _TransportLinesScreenState extends State<TransportLinesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matching = _lines.where((line) => _searchKey(
      '${line.number} ${line.name} ${line.stops.join(' ')}',
    ).contains(_searchKey(_query.trim()))).toList();
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(children: [
          const _Header(title: 'Hatlar'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Hat numarası veya güzergâh ara',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFCADBD7)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFCADBD7)),
                ),
              ),
            ),
          ),
          Expanded(
            child: matching.isEmpty
                ? const Center(child: Text('Eşleşen örnek hat bulunamadı.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                    itemCount: matching.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final line = matching[index];
                      return _LineCard(
                        line: line,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _TransportLineDetail(line: line),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 18, 8),
    child: Row(children: [
      IconButton(
        tooltip: 'Geri',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back_rounded, color: _ink),
      ),
      Expanded(child: Text(title, style: const TextStyle(
        color: _ink, fontSize: 23, fontWeight: FontWeight.w800,
      ))),
      const Text('ŞEHİR', style: TextStyle(
        color: _teal, fontSize: 19, fontWeight: FontWeight.w900,
      )),
    ]),
  );
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line, required this.onTap});
  final _SampleLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 1,
    borderRadius: BorderRadius.circular(17),
    shadowColor: const Color(0x220E5750),
    child: InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(13)),
            child: const Icon(Icons.directions_bus_rounded, color: _teal, size: 29),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${line.number} · ${line.name}', style: const TextStyle(
              color: _ink, fontSize: 17, fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 5),
            const _Pill('Örnek'),
          ])),
          const Icon(Icons.chevron_right_rounded, color: _ink),
        ]),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: const TextStyle(color: _teal, fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

class _TransportLineDetail extends StatefulWidget {
  const _TransportLineDetail({required this.line});
  final _SampleLine line;

  @override
  State<_TransportLineDetail> createState() => _TransportLineDetailState();
}

class _TransportLineDetailState extends State<_TransportLineDetail> {
  bool _returnTrip = false;
  bool _showTimes = false;

  @override
  Widget build(BuildContext context) {
    final stops = _returnTrip ? widget.line.stops.reversed.toList() : widget.line.stops;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(child: Column(children: [
        const _Header(title: 'Hat Detayı'),
        Expanded(child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.directions_bus_rounded, color: _teal),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text('${widget.line.number} · ${widget.line.name}',
                  style: const TextStyle(color: _ink, fontWeight: FontWeight.w800, fontSize: 18))),
              ]),
            ),
            const SizedBox(height: 12),
            _Segmented(
              first: 'Gidiş', second: 'Dönüş', secondSelected: _returnTrip,
              onChanged: (value) => setState(() => _returnTrip = value),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 240,
                child: LayoutBuilder(builder: (context, constraints) => Stack(fit: StackFit.expand, children: [
                  Image.asset('assets/images/transport_route_map.png', fit: BoxFit.cover),
                  Positioned.fill(child: CustomPaint(painter: _RoutePainter(reverse: _returnTrip))),
                  const Positioned(top: 12, left: 12, child: _Pill('Örnek gösterim')),
                  Positioned(left: constraints.maxWidth * .27, top: constraints.maxHeight * .50,
                    child: const _ExampleBus()),
                  Positioned(left: constraints.maxWidth * .61, top: constraints.maxHeight * .29,
                    child: const _ExampleBus()),
                  Positioned(left: 8, bottom: 12, child: _MapLabel(widget.line.stops.first)),
                  Positioned(right: 8, top: constraints.maxHeight * .30, child: _MapLabel(widget.line.stops.last)),
                ])),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(14)),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline_rounded, color: _teal, size: 23),
                SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Canlı takip için bağlantı gerekli', style: TextStyle(
                    color: _ink, fontWeight: FontWeight.w800, fontSize: 14,
                  )),
                  SizedBox(height: 2),
                  Text('Şu anda canlı veri alınamıyor.', style: TextStyle(color: Color(0xFF526061), fontSize: 13)),
                ])),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                _Segmented(
                  first: 'Duraklar', second: 'Sefer Saatleri', secondSelected: _showTimes,
                  onChanged: (value) => setState(() => _showTimes = value),
                ),
                const SizedBox(height: 10),
                if (_showTimes)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18, horizontal: 6),
                    child: Text('Sefer saatleri için ulaşım verisi bağlantısı gerekli.',
                      style: TextStyle(color: Color(0xFF526061))),
                  )
                else
                  for (var i = 0; i < stops.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                      child: Row(children: [
                        const Icon(Icons.radio_button_checked, color: _teal, size: 21),
                        const SizedBox(width: 15),
                        Expanded(child: Text('${i + 1}. ${stops[i]}',
                          style: const TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w700))),
                      ]),
                    ),
              ]),
            ),
          ],
        )),
      ])),
    );
  }
}

class _ExampleBus extends StatelessWidget {
  const _ExampleBus();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
    child: const Icon(Icons.directions_bus_filled_rounded, color: _teal, size: 20),
  );
}

class _MapLabel extends StatelessWidget {
  const _MapLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 112),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(7)),
    child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: _ink, fontSize: 11, fontWeight: FontWeight.w700)),
  );
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.first, required this.second, required this.secondSelected, required this.onChanged});
  final String first;
  final String second;
  final bool secondSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: const Color(0xFFF1F7F5), borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFD4E2DE))),
    child: Row(children: [
      _segment(first, !secondSelected, () => onChanged(false)),
      _segment(second, secondSelected, () => onChanged(true)),
    ]),
  );

  Widget _segment(String text, bool selected, VoidCallback onTap) => Expanded(
    child: Material(
      color: selected ? _teal : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
          child: Text(text, textAlign: TextAlign.center, style: TextStyle(
            color: selected ? Colors.white : _ink, fontWeight: FontWeight.w700, fontSize: 14,
          )),
        ),
      ),
    ),
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.reverse});
  final bool reverse;

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(size.width * .11, size.height * .76),
      Offset(size.width * .29, size.height * .67),
      Offset(size.width * .45, size.height * .55),
      Offset(size.width * .64, size.height * .47),
      Offset(size.width * .85, size.height * .28),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) { path.lineTo(point.dx, point.dy); }
    canvas.drawPath(path, Paint()..color = _teal..strokeWidth = 5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    for (final point in points) {
      canvas.drawCircle(point, 6, Paint()..color = _teal);
      canvas.drawCircle(point, 3, Paint()..color = Colors.white);
    }
    final end = reverse ? points.first : points.last;
    final textPainter = TextPainter(text: const TextSpan(text: '➤', style: TextStyle(color: _teal, fontSize: 20)), textDirection: TextDirection.ltr)..layout();
    textPainter.paint(canvas, end.translate(-10, -26));
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => reverse != oldDelegate.reverse;
}
