// P-3.1 – Kullanıcı, rol ve yetki

import 'package:flutter/foundation.dart';

/// Belediye birimi. Firestore'daki `departments` koleksiyonunda belge kimliği
/// [id], görünen adı [name] alanıdır; birimler [order] sırasıyla listelenir.
/// Her birimin tek bir saha ekibi vardır ve ekip birimin adını taşır.
@immutable
class Department {
  const Department({required this.id, required this.name, this.order = 0});

  final String id;
  final String name;
  final int order;
}

const _turkishLetters = {
  'İ': 'i',
  'I': 'i',
  'ı': 'i',
  'Ş': 's',
  'ş': 's',
  'Ğ': 'g',
  'ğ': 'g',
  'Ü': 'u',
  'ü': 'u',
  'Ö': 'o',
  'ö': 'o',
  'Ç': 'c',
  'ç': 'c',
};

/// Birim adından belge kimliği üretir: Türkçe harfler sadeleşir, "ve"
/// bağlacı atlanır. Örnek: "Su ve Kanalizasyon" → `su-kanalizasyon`.
String departmentSlug(String name) {
  final plain = name
      .split('')
      .map((char) => _turkishLetters[char] ?? char)
      .join()
      .toLowerCase();
  final words = plain
      .split(RegExp('[^a-z0-9]+'))
      .where((word) => word.isNotEmpty && word != 've');
  final slug = words.join('-');
  return slug.isEmpty ? 'birim' : slug;
}
