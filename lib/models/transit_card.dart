// P-3.4 – Ulaşım

import 'package:flutter/foundation.dart';

/// `transit_cards` belgesi: vatandaşın hesabına eklediği ulaşım kartı.
/// Tutarlar kuruştur.
@immutable
class TransitCard {
  const TransitCard({
    required this.id,
    required this.ownerId,
    required this.number,
    required this.balance,
  });

  /// Kartın üzerindeki numaranın uzunluğu. Yanlışlıkla banka kartı numarası
  /// (16 hane) girilemesin diye ondan kısadır.
  static const numberLength = 10;

  /// Kartta bulunabilecek en yüksek bakiye.
  static const maxBalance = 500000;

  /// Bir seferde yüklenebilen en düşük ve en yüksek tutar.
  static const minTopUp = 1000;
  static const maxTopUp = 100000;

  final String id;
  final String ownerId;
  final String number;
  final int balance;

  /// Ekranda numaranın yalnızca sonu görünür: "•••• 1234".
  String get maskedNumber =>
      '•••• ${number.length > 4 ? number.substring(number.length - 4) : number}';

  /// [amount] yüklenemiyorsa nedeni; yüklenebiliyorsa `null`.
  String? topUpProblem(int amount) {
    if (amount < minTopUp || amount > maxTopUp) {
      return 'Bir seferde 10 ₺ ile 1.000 ₺ arasında yükleyebilirsiniz.';
    }
    if (balance + amount > maxBalance) {
      return 'Kart bakiyesi en fazla 5.000 ₺ olabilir.';
    }
    return null;
  }
}

enum CardTransactionType { topUp, ride }

/// `card_transactions` belgesi: karttaki bir yükleme ya da biniş.
@immutable
class CardTransaction {
  const CardTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
    this.line = '',
  });

  final String id;
  final CardTransactionType type;

  /// Her zaman artıdır; bakiyeye etkisini [type] belirler.
  final int amount;

  /// Binişte hattın adı, ör. "101 · Ulus – Bahçelievler".
  final String line;
  final DateTime createdAt;
}
