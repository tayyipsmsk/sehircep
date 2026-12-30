// P-2.5 – Canlı veri ve zaman

import 'dart:async';

import 'package:flutter/material.dart';

/// Ekran açık kaldıkça saati izler; bekleme süreleri eskimez, otobüsler
/// ilerler, süresi dolan durum kalkar.
class NowBuilder extends StatefulWidget {
  const NowBuilder({
    super.key,
    this.every = const Duration(seconds: 15),
    required this.builder,
  });

  /// Hareket eden otobüslerin yenilenme sıklığı.
  static const live = Duration(seconds: 1);

  /// Testler günün belli bir saatini denesin diye değiştirilir.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Zamana bağlı ekranların kullandığı saat.
  static DateTime now() => clock();

  final Duration every;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<NowBuilder> createState() => _NowBuilderState();
}

class _NowBuilderState extends State<NowBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.every, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, NowBuilder.now());
}
