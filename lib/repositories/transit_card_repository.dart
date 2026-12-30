// P-15.1 – Depolar

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:sehircep/models/transit_card.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/transit_card.dart';

/// Ulaşım kartı (`transit_cards`) ve kart hareketleri (`card_transactions`).
/// Yalnızca kartı ekleyen vatandaş görür. Kart sistemi deneme amaçlıdır:
/// bakiye yüklemede gerçek ödeme alınmaz, banka bilgisi istenmez.
abstract class TransitCardRepository {
  static TransitCardRepository instance = FirestoreTransitCardRepository();

  /// Vatandaşın hesabındaki kart; eklenmemişse `null`.
  Stream<TransitCard?> watchCard(String ownerId);

  /// Karttaki son hareketler, yeniden eskiye.
  Stream<List<CardTransaction>> watchTransactions(TransitCard card);

  /// Kartı hesaba ekler. Daha önce kaldırılan kart bakiyesi ve
  /// hareketleriyle geri gelir; yeni kartın bakiyesi sıfırdır.
  Future<void> addCard(String number, {required String ownerId});

  /// Kartı hesaptan kaldırır; bakiyesi kartta kalır.
  Future<void> removeCard(String id);

  /// [amount] kuruş yükler ve hareketi kaydeder.
  Future<void> topUp(String id, int amount);
}

class FirestoreTransitCardRepository implements TransitCardRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _cards =>
      _db.collection('transit_cards');
  CollectionReference<Map<String, dynamic>> get _transactions =>
      _db.collection('card_transactions');

  /// Ekranda gösterilen son hareket sayısı.
  static const _limit = 20;
  static const _missing = 'Kart hesabınızda bulunamadı.';

  @override
  Stream<TransitCard?> watchCard(String ownerId) => guardStream(
    _cards
        .where('ownerId', isEqualTo: ownerId)
        .where('active', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          final doc = snapshot.docs.firstOrNull;
          return doc == null ? null : _card(doc.id, doc.data());
        }),
  );

  @override
  Stream<List<CardTransaction>> watchTransactions(TransitCard card) =>
      guardStream(
        _transactions
            .where('ownerId', isEqualTo: card.ownerId)
            .where('cardId', isEqualTo: card.id)
            .orderBy('createdAt', descending: true)
            .limit(_limit)
            .snapshots()
            .map(
              (snapshot) => [
                for (final doc in snapshot.docs)
                  _transaction(doc.id, doc.data()),
              ],
            ),
      );

  @override
  Future<void> addCard(String number, {required String ownerId}) =>
      runWrite((transaction) async {
        // Kimlik kişiyi ve numarayı içerir: aynı kart iki kez eklenemez.
        final ref = _cards.doc('${ownerId}_$number');
        if ((await transaction.get(ref)).exists) {
          transaction.update(ref, {
            'active': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return null;
        }
        transaction.set(ref, {
          'ownerId': ownerId,
          'number': number,
          'balance': 0,
          'active': true,
          'lastTransactionId': null,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return null;
      });

  @override
  Future<void> removeCard(String id) => runWrite((transaction) async {
    transaction.update(_cards.doc(id), {
      'active': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return null;
  });

  @override
  Future<void> topUp(String id, int amount) => runWrite((transaction) async {
    final ref = _cards.doc(id);
    final data = (await transaction.get(ref)).data();
    if (data == null || data['active'] != true) return _missing;
    final card = _card(id, data);
    if (card.topUpProblem(amount) case final problem?) return problem;
    // Bakiye ile hareketi birlikte yazılır; biri olmadan diğeri kaydedilmez.
    final record = _transactions.doc();
    transaction
      ..update(ref, {
        'balance': card.balance + amount,
        'lastTransactionId': record.id,
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..set(record, {
        'cardId': id,
        'ownerId': card.ownerId,
        'type': CardTransactionType.topUp.name,
        'amount': amount,
        'line': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    return null;
  });

  static TransitCard _card(String id, Map<String, dynamic> data) => TransitCard(
    id: id,
    ownerId: (data['ownerId'] as String?) ?? '',
    number: (data['number'] as String?) ?? '',
    balance: (data['balance'] as int?) ?? 0,
  );

  static CardTransaction _transaction(String id, Map<String, dynamic> data) =>
      CardTransaction(
        id: id,
        type: data['type'] == CardTransactionType.topUp.name
            ? CardTransactionType.topUp
            : CardTransactionType.ride,
        amount: (data['amount'] as int?) ?? 0,
        line: (data['line'] as String?) ?? '',
        createdAt: dateOf(data['createdAt']) ?? DateTime.now(),
      );
}
