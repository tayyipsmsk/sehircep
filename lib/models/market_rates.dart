// P-3.5 – Şehir içeriği

import 'package:flutter/foundation.dart';

/// Döviz ve değerli maden fiyatları; tutarlar kuruştur.
@immutable
class MarketRates {
  const MarketRates({
    required this.date,
    required this.usd,
    required this.eur,
    required this.goldGram,
    required this.silverGram,
  });

  /// Fiyatların ait olduğu gün.
  final DateTime date;
  final int usd;
  final int eur;
  final int goldGram;
  final int silverGram;
}
