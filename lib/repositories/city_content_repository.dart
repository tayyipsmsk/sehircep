// P-7.1 – İçerik deposu

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:sehircep/core/app_failure.dart';
import 'package:sehircep/models/city_content.dart';
import 'package:sehircep/models/city_place.dart';
import 'package:sehircep/repositories/firestore_failures.dart';
import 'package:sehircep/repositories/firestore_values.dart';

export 'package:sehircep/core/app_failure.dart';
export 'package:sehircep/models/city_content.dart';
export 'package:sehircep/models/city_place.dart';

/// Belediyenin yayımladığı içerik: haberler (`news`), kısa süreli durumlar
/// (`city_stories`), eczaneler (`pharmacies`) ve nöbet çizelgesi
/// (`duty_pharmacies`), görülecek yerler ve tesisler (`city_places`) ve yardım
/// soruları (`help_articles`). Giriş yapmadan okunur, uygulamadan
/// değiştirilemez; içerik yenilenince ekran da yenilenir.
abstract class CityContentRepository {
  static CityContentRepository instance = FirestoreCityContentRepository();

  /// Son haberler, yeniden eskiye.
  Stream<List<NewsItem>> watchNews({int limit = 50});

  /// Son bir ayda paylaşılan kesintiler, yol çalışmaları ve acil toplanma
  /// yerleri, yeniden eskiye; süresi dolmuş olanlar da gelir ([CityStory.isLive]).
  Stream<List<CityStory>> watchStories();

  /// Şehirdeki eczaneler ve çalışma saatleri, belirlenen sırayla.
  Stream<List<Pharmacy>> watchPharmacies();

  /// Haftalık eczane nöbet çizelgesi.
  Stream<List<DutyRoster>> watchDutyRosters();

  /// Görülecek yerler ve belediye tesisleri, belirlenen sırayla.
  Stream<List<CityPlace>> watchPlaces();

  /// Sık sorulan sorular, belirlenen sırayla.
  Stream<List<HelpArticle>> watchHelpArticles();
}

class FirestoreCityContentRepository implements CityContentRepository {
  // Firebase yalnızca ihtiyaç anında çağrılır; testler bu sınıfa dokunmaz.
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Stream<List<NewsItem>> watchNews({int limit = 50}) => _watch(
    _db
        .collection('news')
        .orderBy('publishedAt', descending: true)
        .limit(limit),
    newsFrom,
  );

  @override
  Stream<List<CityStory>> watchStories() => _watch(
    _db
        .collection('city_stories')
        .where(
          'publishedAt',
          isGreaterThan: Timestamp.fromDate(
            DateTime.now().subtract(const Duration(days: 30)),
          ),
        )
        .orderBy('publishedAt', descending: true)
        .limit(50),
    _story,
  );

  @override
  Stream<List<Pharmacy>> watchPharmacies() =>
      _watch(_db.collection('pharmacies').orderBy('order'), pharmacyFrom);

  @override
  Stream<List<DutyRoster>> watchDutyRosters() =>
      _watch(_db.collection('duty_pharmacies').orderBy('weekday'), rosterFrom);

  @override
  Stream<List<CityPlace>> watchPlaces() =>
      _watch(_db.collection('city_places').orderBy('order'), placeFrom);

  @override
  Stream<List<HelpArticle>> watchHelpArticles() =>
      _watch(_db.collection('help_articles').orderBy('order'), _article);

  /// [read] konsoldan eksik girilmiş belge için `null` döner; o belge
  /// listelenmez, diğerleri gösterilir.
  Stream<List<T>> _watch<T>(
    Query<Map<String, dynamic>> query,
    T? Function(String id, Map<String, dynamic> data) read,
  ) => confirmedLists(
    guardStream(
      // Sunucunun "liste gerçekten boş" cevabı da ancak bu seçenekle gelir.
      query
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => (
              items: [
                for (final doc in snapshot.docs) ?read(doc.id, doc.data()),
              ],
              unsure: snapshot.docs.isEmpty && snapshot.metadata.isFromCache,
            ),
          ),
    ),
  );

  @visibleForTesting
  static NewsItem? newsFrom(String id, Map<String, dynamic> data) {
    final title = _text(data['title']);
    // Konusu haber bölümüne ait olmayan kayıt (ör. kesinti) listelenmez.
    final category = NewsCategory.values.asNameMap()[data['category']];
    if (title.isEmpty || category == null) return null;
    return NewsItem(
      id: id,
      title: title,
      category: category,
      publishedAt: dateOf(data['publishedAt']) ?? DateTime.now(),
      summary: _text(data['summary']),
      body: _text(data['body']),
      image: data['image'] as String?,
      details: _details(data['details']),
      sample: data['sample'] == true,
    );
  }

  static CityStory? _story(String id, Map<String, dynamic> data) {
    final channel = switch (data['channel']) {
      'outage' => StoryChannel.outage,
      'power' => StoryChannel.power,
      'roadwork' => StoryChannel.roadwork,
      'assembly' => StoryChannel.assembly,
      _ => null,
    };
    final headline = _text(data['headline']);
    final publishedAt = dateOf(data['publishedAt']);
    if (channel == null || headline.isEmpty || publishedAt == null) return null;
    return CityStory(
      id: id,
      channel: channel,
      headline: headline,
      description: _text(data['description']),
      details: _details(data['details']),
      places: _places(data['places']),
      publishedAt: publishedAt,
      expiresAt: dateOf(data['expiresAt']),
      sample: data['sample'] == true,
    );
  }

  @visibleForTesting
  static Pharmacy? pharmacyFrom(String id, Map<String, dynamic> data) =>
      switch ((_place(data), data)) {
        (
          final ContentPlace place,
          {
            'opensAt': final int opensAt,
            'closesAt': final int closesAt,
            'weekdays': final List<Object?> weekdays,
          },
        ) =>
          Pharmacy(
            id: id,
            place: place,
            opensAt: opensAt,
            closesAt: closesAt,
            weekdays: weekdays.whereType<int>().toSet(),
            sample: data['sample'] == true,
          ),
        _ => null,
      };

  @visibleForTesting
  static DutyRoster? rosterFrom(String id, Map<String, dynamic> data) =>
      switch (data) {
        {
          'weekday': final int weekday,
          'startsAt': final int startsAt,
          'endsAt': final int endsAt,
        } =>
          DutyRoster(
            weekday: weekday,
            startsAt: startsAt,
            endsAt: endsAt,
            pharmacies: _places(data['pharmacies']),
            sample: data['sample'] == true,
          ),
        _ => null,
      };

  @visibleForTesting
  static CityPlace? placeFrom(String id, Map<String, dynamic> data) {
    final name = _text(data['name']);
    final type = PlaceType.values.asNameMap()[data['type']];
    final location = data['location'];
    // Yeri ya da türü yazılmamış kayıt haritada gösterilemez.
    if (name.isEmpty || type == null || location is! GeoPoint) return null;
    return CityPlace(
      id: id,
      name: name,
      type: type,
      location: pointOf(location),
      district: _text(data['district']),
      summary: _text(data['summary']),
      body: _text(data['body']),
      image: data['image'] as String?,
      details: _details(data['details']),
      sample: data['sample'] == true,
    );
  }

  static HelpArticle? _article(String id, Map<String, dynamic> data) {
    final question = _text(data['question']);
    final answer = _text(data['answer']);
    if (question.isEmpty || answer.isEmpty) return null;
    return HelpArticle(id: id, question: question, answer: answer);
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static List<ContentDetail> _details(Object? value) => [
    for (final item in (value as List?) ?? const [])
      if (item case {'label': final String label, 'value': final String value})
        (label: label, value: value),
  ];

  static List<ContentPlace> _places(Object? value) => [
    for (final item in (value as List?) ?? const []) ?_place(item),
  ];

  static ContentPlace? _place(Object? value) => switch (value) {
    {'name': final String name, 'address': final String address} => (
      name: name,
      address: address,
      location: switch (value['location']) {
        final GeoPoint point => pointOf(point),
        _ => null,
      },
      phone: switch (_text(value['phone'])) {
        '' => null,
        final phone => phone,
      },
    ),
    _ => null,
  };
}

/// Telefondaki kayıttan gelen boş liste (`unsure`) "içerik yok" anlamına
/// gelmez: sunucunun cevabı beklenir, [patience] içinde gelmezse bağlantı
/// hatası verilir. Diğer listeler hemen iletilir.
@visibleForTesting
Stream<List<T>> confirmedLists<T>(
  Stream<({List<T> items, bool unsure})> events, {
  Duration patience = const Duration(seconds: 8),
}) => Stream.multi((controller) {
  Timer? timer;
  void stopWaiting() {
    timer?.cancel();
    timer = null;
  }

  final subscription = events.listen(
    (event) {
      if (event.unsure) {
        timer ??= Timer(
          patience,
          () => controller.addError(const AppFailure(offlineMessage)),
        );
        return;
      }
      stopWaiting();
      controller.add(event.items);
    },
    onError: (Object error) {
      stopWaiting();
      controller.addError(error);
    },
  );
  controller.onCancel = () {
    stopWaiting();
    return subscription.cancel();
  };
});
