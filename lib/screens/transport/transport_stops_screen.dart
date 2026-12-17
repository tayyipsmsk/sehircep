import 'package:flutter/material.dart';

const _teal = Color(0xFF07575E);
const _ink = Color(0xFF062E30);
const _mint = Color(0xFFD8F2EA);
const _background = Color(0xFFECF8F4);

// Konumlar, duraklar ve hatlar yalnızca arayüzü göstermek için örnektir.
class _Stop {
  const _Stop(this.name, this.x, this.y);
  final String name;
  final double x;
  final double y;
}

const _stops = [
  _Stop('Merkez Meydanı', .18, .71),
  _Stop('Belediye', .47, .52),
  _Stop('Üniversite', .78, .27),
  _Stop('Şehir Hastanesi', .77, .70),
];

class _Line {
  const _Line(this.name, this.stops);
  final String name;
  final List<String> stops;
}

const _lines = [
  _Line('101 · Merkez – Üniversite', [
    'Merkez Meydanı',
    'Belediye',
    'Üniversite',
  ]),
  _Line('102 · Meydan – Hastane', [
    'Merkez Meydanı',
    'Belediye',
    'Şehir Hastanesi',
  ]),
];

String _searchKey(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

class TransportStopsScreen extends StatefulWidget {
  const TransportStopsScreen({super.key});

  @override
  State<TransportStopsScreen> createState() => _TransportStopsScreenState();
}

class _TransportStopsScreenState extends State<TransportStopsScreen> {
  final _search = TextEditingController();
  final _resultsKey = GlobalKey();
  String _query = '';
  _Stop? _boarding;
  _Stop? _destination;
  bool _selectDestination = false;
  bool _showResults = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(_Stop stop) {
    if ((_selectDestination && _boarding == stop) ||
        (!_selectDestination && _destination == stop)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biniş ve iniş durakları farklı olmalı.')),
      );
      return;
    }
    setState(() {
      if (_selectDestination) {
        _destination = stop;
      } else {
        _boarding = stop;
      }
      _showResults = false;
      _query = '';
      _search.clear();
    });
    FocusScope.of(context).unfocus();
  }

  List<_Line> get _matchingLines => _lines.where((line) {
    if (_boarding == null || !line.stops.contains(_boarding!.name)) {
      return false;
    }
    return _destination == null || line.stops.contains(_destination!.name);
  }).toList();

  void _showMatchingLines() {
    FocusScope.of(context).unfocus();
    setState(() => _showResults = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _resultsKey.currentContext == null) return;
      Scrollable.ensureVisible(
        _resultsKey.currentContext!,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = _stops
        .where((s) => _searchKey(s.name).contains(_searchKey(_query.trim())))
        .toList();
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Geri',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: _ink),
                  ),
                  const Expanded(
                    child: Text(
                      'Duraklar',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Text(
                    'ŞEHİR',
                    style: TextStyle(
                      color: _teal,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Durak ara',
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
                  if (_query.trim().isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: matches.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: Text('Eşleşen örnek durak bulunamadı.'),
                            )
                          : Column(
                              children: [
                                for (final stop in matches)
                                  ListTile(
                                    title: Text(stop.name),
                                    leading: const Icon(
                                      Icons.place_outlined,
                                      color: _teal,
                                    ),
                                    subtitle: Text(
                                      _selectDestination
                                          ? 'İniş durağı olarak seç'
                                          : 'Biniş durağı olarak seç',
                                    ),
                                    onTap: () => _select(stop),
                                  ),
                              ],
                            ),
                    ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 240,
                      child: LayoutBuilder(
                        builder: (context, constraints) => Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/transport_route_map.png',
                              fit: BoxFit.cover,
                            ),
                            if (_boarding != null &&
                                _destination != null &&
                                _matchingLines.isNotEmpty)
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _ExampleRoutePainter(
                                    _boarding!,
                                    _destination!,
                                  ),
                                ),
                              ),
                            const Positioned(
                              top: 10,
                              left: 10,
                              child: _Badge('Örnek harita'),
                            ),
                            for (final stop in _stops)
                              Positioned(
                                left: (constraints.maxWidth * stop.x - 47)
                                    .clamp(2.0, constraints.maxWidth - 96),
                                top: constraints.maxHeight * stop.y - 46,
                                child: Container(
                                  width: 94,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .92),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    stop.name,
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: _ink,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            for (final stop in _stops)
                              Positioned(
                                left: constraints.maxWidth * stop.x - 21,
                                top: constraints.maxHeight * stop.y - 21,
                                child: Tooltip(
                                  message: stop.name,
                                  child: Semantics(
                                    button: true,
                                    label: '${stop.name} durağını seç',
                                    child: InkWell(
                                      onTap: () => _select(stop),
                                      borderRadius: BorderRadius.circular(30),
                                      child: Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color:
                                              stop == _boarding ||
                                                  stop == _destination
                                              ? _teal
                                              : Colors.white,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: _teal,
                                            width: 2,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x30000000),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          stop == _destination
                                              ? Icons.flag_rounded
                                              : Icons.directions_bus_rounded,
                                          color:
                                              stop == _boarding ||
                                                  stop == _destination
                                              ? Colors.white
                                              : _teal,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectDestination
                        ? 'Haritadan veya aramadan iniş durağını seçin.'
                        : 'Haritadan veya aramadan biniş durağını seçin.',
                    style: const TextStyle(
                      color: Color(0xFF526061),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StopField(
                    title: 'Biniş durağı',
                    value: _boarding?.name ?? 'Haritadan seçin',
                    icon: Icons.directions_bus_rounded,
                    selected: !_selectDestination,
                    onTap: () => setState(() => _selectDestination = false),
                    onClear: _boarding == null
                        ? null
                        : () => setState(() {
                            _boarding = null;
                            _selectDestination = false;
                            _showResults = false;
                          }),
                  ),
                  const SizedBox(height: 10),
                  _StopField(
                    title: 'İniş durağı (isteğe bağlı)',
                    value: _destination?.name ?? 'Haritadan seçin',
                    icon: Icons.flag_rounded,
                    selected: _selectDestination,
                    onTap: () => setState(() => _selectDestination = true),
                    onClear: _destination == null
                        ? null
                        : () => setState(() {
                            _destination = null;
                            _showResults = false;
                          }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _mint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: _teal),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Yalnızca biniş durağını seçerek o duraktan geçen hatları görebilir, isterseniz iniş durağı da seçebilirsiniz.',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 13,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _boarding == null ? null : _showMatchingLines,
                      icon: const Icon(Icons.directions_bus_rounded),
                      label: const Text('Durağa Gelen Otobüsleri Gör'),
                    ),
                  ),
                  if (_showResults) ...[
                    const SizedBox(height: 16),
                    Container(
                      key: _resultsKey,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Uygun Hatlar',
                            style: TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F0F8),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Canlı veriler bağlantı bekliyor.',
                              style: TextStyle(color: _ink, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_matchingLines.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Bu duraklar arasında örnek hat bulunamadı.',
                              ),
                            )
                          else
                            for (final line in _matchingLines)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFD4E2DE),
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.directions_bus_rounded,
                                        color: _teal,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              line.name,
                                              style: const TextStyle(
                                                color: _ink,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              _destination == null
                                                  ? 'Örnek'
                                                  : 'Örnek · ${line.stops.indexOf(_boarding!.name) < line.stops.indexOf(_destination!.name) ? 'Gidiş' : 'Dönüş'}',
                                              style: const TextStyle(
                                                color: _teal,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Text(
                                        '-- dk',
                                        style: TextStyle(
                                          color: _teal,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yalnızca örnek duraklar arasındaki şematik bağlantıyı çizer.
class _ExampleRoutePainter extends CustomPainter {
  const _ExampleRoutePainter(this.start, this.end);
  final _Stop start;
  final _Stop end;
  @override
  void paint(Canvas canvas, Size size) {
    Offset point(_Stop stop) =>
        Offset(size.width * stop.x, size.height * stop.y);
    final path = Path()..moveTo(point(start).dx, point(start).dy);
    // Her iki örnek hat da Belediye üzerinden geçer.
    if (start != _stops[1] && end != _stops[1]) {
      final middle = point(_stops[1]);
      path.lineTo(middle.dx, middle.dy);
    }
    path.lineTo(point(end).dx, point(end).dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 9
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = _teal
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ExampleRoutePainter oldDelegate) =>
      start != oldDelegate.start || end != oldDelegate.end;
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: _mint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: _teal,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _StopField extends StatelessWidget {
  const _StopField({
    required this.title,
    required this.value,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.onClear,
  });
  final String title;
  final String value;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? _teal : const Color(0xFFD4E2DE)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _mint,
              child: Icon(icon, color: _teal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF526061),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              IconButton(
                tooltip: '$title temizle',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, color: _ink),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: _ink),
          ],
        ),
      ),
    ),
  );
}
