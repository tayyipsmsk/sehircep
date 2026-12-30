// P-20.1 – Test altyapısı

import 'package:sehircep/repositories/transit_card_repository.dart';
import 'package:sehircep/repositories/transit_repository.dart';

import 'fake_reports.dart';

const meydan = TransitStop(
  id: 'meydan',
  name: 'Merkez Meydanı',
  location: LatLng(39.920, 32.850),
);
const belediye = TransitStop(
  id: 'belediye',
  name: 'Belediye',
  location: LatLng(39.930, 32.860),
);
const universite = TransitStop(
  id: 'universite',
  name: 'Üniversite',
  location: LatLng(39.935, 32.875),
);
const hastane = TransitStop(
  id: 'hastane',
  name: 'Şehir Hastanesi',
  location: LatLng(39.920, 32.880),
);

/// 06.30–23.00 arası her 15 dakikada bir.
const line101 = TransitLine(
  id: '101',
  number: '101',
  name: 'Merkez – Üniversite',
  route: [
    (stop: meydan, minutes: 0),
    (stop: belediye, minutes: 5),
    (stop: universite, minutes: 12),
  ],
  firstDeparture: 390,
  lastDeparture: 1380,
  headwayMinutes: 15,
);

/// 06.45–22.45 arası her 20 dakikada bir.
const line102 = TransitLine(
  id: '102',
  number: '102',
  name: 'Meydan – Hastane',
  route: [
    (stop: meydan, minutes: 0),
    (stop: belediye, minutes: 6),
    (stop: hastane, minutes: 14),
  ],
  firstDeparture: 405,
  lastDeparture: 1365,
  headwayMinutes: 20,
);

const testNetwork = TransitNetwork(
  stops: [belediye, meydan, universite, hastane],
  lines: [line101, line102],
);

/// `transit_stops` ve `transit_lines` koleksiyonlarının bellekteki karşılığı.
class FakeTransitRepository implements TransitRepository {
  TransitNetwork network = testNetwork;

  /// Doluyken okuma bu hatayı verir.
  AppFailure? failure;

  void reset() {
    network = testNetwork;
    failure = null;
  }

  @override
  Future<TransitNetwork> fetchNetwork() async {
    if (failure case final problem?) throw problem;
    return network;
  }
}

/// `transit_cards` ve `card_transactions` koleksiyonlarının bellekteki
/// karşılığı.
class FakeTransitCardRepository implements TransitCardRepository {
  final _live = LiveSource();
  final _cards = <String, TransitCard>{};
  final _active = <String>{};
  final _transactions = <String, List<CardTransaction>>{};

  /// Bir sonraki yazma işleminde bu hatayı fırlatır.
  AppFailure? failNext;

  /// Doluyken canlı izlemeler bu hatayı verir.
  AppFailure? streamFailure;

  void reset() {
    _cards.clear();
    _active.clear();
    _transactions.clear();
    failNext = null;
    streamFailure = null;
  }

  void _maybeFail() {
    final failure = failNext;
    failNext = null;
    if (failure != null) throw failure;
  }

  TransitCard? cardOf(String ownerId) => _cards.values
      .where((card) => card.ownerId == ownerId && _active.contains(card.id))
      .firstOrNull;

  /// Hazır kart ve bir biniş kaydı.
  void seed(String ownerId, {int balance = 12500}) {
    final id = '${ownerId}_5406121234';
    _cards[id] = TransitCard(
      id: id,
      ownerId: ownerId,
      number: '5406121234',
      balance: balance,
    );
    _active.add(id);
    _transactions[id] = [
      CardTransaction(
        id: 'binis',
        type: CardTransactionType.ride,
        amount: 1750,
        line: '101 · Merkez – Üniversite',
        createdAt: DateTime.now(),
      ),
    ];
    _live.changed();
  }

  @override
  Stream<TransitCard?> watchCard(String ownerId) =>
      _live.watch(() => cardOf(ownerId), failure: () => streamFailure);

  @override
  Stream<List<CardTransaction>> watchTransactions(TransitCard card) => _live
      .watch(() => [...?_transactions[card.id]], failure: () => streamFailure);

  @override
  Future<void> addCard(String number, {required String ownerId}) async {
    _maybeFail();
    final id = '${ownerId}_$number';
    _cards.putIfAbsent(
      id,
      () => TransitCard(id: id, ownerId: ownerId, number: number, balance: 0),
    );
    _active.add(id);
    _live.changed();
  }

  @override
  Future<void> removeCard(String id) async {
    _maybeFail();
    _active.remove(id);
    _live.changed();
  }

  @override
  Future<void> topUp(String id, int amount) async {
    _maybeFail();
    final card = _cards[id]!;
    if (card.topUpProblem(amount) case final problem?) {
      throw AppFailure(problem);
    }
    _cards[id] = TransitCard(
      id: id,
      ownerId: card.ownerId,
      number: card.number,
      balance: card.balance + amount,
    );
    (_transactions[id] ??= []).insert(
      0,
      CardTransaction(
        id: 'yukleme-$amount',
        type: CardTransactionType.topUp,
        amount: amount,
        createdAt: DateTime.now(),
      ),
    );
    _live.changed();
  }
}
