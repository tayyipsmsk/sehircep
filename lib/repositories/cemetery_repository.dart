// P-14.1 – Depolar

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/models/cemetery.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/cemetery.dart';

/// Mezarlıklar (`cemeteries`) ve mezar kayıtları (`graves`); herkese açıktır.
/// Yeni mezar kaydını, vefatı bildiren yakını [DeathNoticeRepository] ile ekler.
abstract class CemeteryRepository {
  static CemeteryRepository instance = FirestoreCemeteryRepository();

  /// Aramanın başlaması için gereken en az harf sayısı.
  static const minQueryLength = 2;

  /// Bir aramada getirilen en fazla kayıt.
  static const resultLimit = 50;

  /// Mezarlıklar, ada göre.
  Future<List<Cemetery>> fetchCemeteries();

  /// Adında [query] sözcükleriyle başlayan sözcükler geçen kayıtlar, ada
  /// göre. Türkçe harf ve büyük/küçük harf farkı aranmaz.
  Future<List<Grave>> searchGraves(String query, {String? cemeteryId});
}

/// Aramadaki sözcükler: sadeleştirilmiş ve en az iki harfli.
List<String> graveSearchWords(String query) => [
  for (final word in searchKey(query).split(RegExp(r'\s+')))
    if (word.length >= CemeteryRepository.minQueryLength) word,
];

/// Aranan her sözcük, addaki bir sözcüğün başında geçiyor mu?
bool graveNameMatches(String name, List<String> words) {
  final parts = searchKey(name).split(RegExp(r'\s+'));
  return words.every((word) => parts.any((part) => part.startsWith(word)));
}

class FirestoreCemeteryRepository implements CemeteryRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<List<Cemetery>> fetchCemeteries() => guardFirestore(() async {
    final snapshot = await _db.collection('cemeteries').orderBy('name').get();
    return [
      for (final doc in snapshot.docs)
        Cemetery(
          id: doc.id,
          name: (doc.data()['name'] as String?) ?? doc.id,
          address: (doc.data()['address'] as String?) ?? '',
          location: pointOf(doc.data()['location']),
        ),
    ];
  }, fallback: loadFailed);

  @override
  Future<List<Grave>> searchGraves(String query, {String? cemeteryId}) async {
    final words = graveSearchWords(query);
    if (words.isEmpty) return const [];
    // Firestore tek sorguda bir sözcük arayabilir: sonucu en çok daraltan en
    // uzun sözcük sorulur, diğerleri gelen kayıtlarda aranır.
    final longest = words.reduce((a, b) => b.length > a.length ? b : a);
    final key = longest.length > longestSearchPrefix
        ? longest.substring(0, longestSearchPrefix)
        : longest;
    return guardFirestore(() async {
      Query<Map<String, dynamic>> request = _db.collection('graves');
      if (cemeteryId != null) {
        request = request.where('cemeteryId', isEqualTo: cemeteryId);
      }
      final snapshot = await request
          .where('searchKeys', arrayContains: key)
          .limit(CemeteryRepository.resultLimit)
          .get();
      return [for (final doc in snapshot.docs) _grave(doc.id, doc.data())]
          .where((grave) => graveNameMatches(grave.name, words))
          .toList()
        ..sort((a, b) => searchKey(a.name).compareTo(searchKey(b.name)));
    }, fallback: loadFailed);
  }

  static Grave _grave(String id, Map<String, dynamic> data) => Grave(
    id: id,
    name: (data['name'] as String?) ?? '',
    cemeteryId: (data['cemeteryId'] as String?) ?? '',
    cemetery: (data['cemetery'] as String?) ?? '',
    burialDate: dateOf(data['burialDate']) ?? DateTime(1970),
    location: pointOf(data['location']),
  );
}
