// P-20.1 – Test altyapısı

import 'package:sehircep/repositories/city_content_repository.dart';

import 'fake_reports.dart';

final testNews = [
  NewsItem(
    id: 'park',
    title: 'Göl kenarındaki yürüyüş yolu yenilendi',
    category: NewsCategory.environment,
    summary: 'Yeni ağaçlar ve aydınlatma eklendi.',
    body: 'Yol baştan sona yenilendi.\n\nBisiklet yolu da açıldı.',
    image: 'park',
    details: const [(label: 'Saat', value: 'Her gün açık')],
    publishedAt: DateTime(2026, 3, 24, 9),
    sample: true,
  ),
  NewsItem(
    id: 'kopru',
    title: 'Yeni köprü ulaşıma açılıyor',
    category: NewsCategory.project,
    summary: 'Köprüde çalışmalar tamamlandı.',
    image: 'bridge',
    publishedAt: DateTime(2026, 3, 23, 16),
  ),
  NewsItem(
    id: 'terminal',
    title: 'Yeni otobüs terminali hizmete açıldı',
    category: NewsCategory.transport,
    publishedAt: DateTime(2026, 3, 21, 14),
  ),
];

/// Halka denemelerinin saati: nöbetçi eczanelerin göründüğü bu akşam 20.00.
/// Cenaze programları gerçek güne göre hazırlandığı için gün de bugündür.
final testEvening = _today(20);

DateTime _today(int hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour);
}

final testOutage = CityStory(
  id: 'kesinti-1',
  channel: StoryChannel.outage,
  headline: 'Örnek Mahalle’de su kesintisi',
  details: const [(label: 'Sebep', value: 'Ana hat arızası')],
  publishedAt: _today(18),
  sample: true,
);

final testPowerCut = CityStory(
  id: 'elektrik-1',
  channel: StoryChannel.power,
  headline: 'Demo Mahallesi’nde elektrik kesintisi',
  publishedAt: _today(17),
  sample: true,
);

final testRoadwork = CityStory(
  id: 'yol-1',
  channel: StoryChannel.roadwork,
  headline: 'Örnek Cadde’de asfalt yenileniyor',
  publishedAt: _today(16),
  sample: true,
);

final testAssembly = CityStory(
  id: 'toplanma-1',
  channel: StoryChannel.assembly,
  headline: 'Örnek Park toplanma yeri açıldı',
  details: const [(label: 'Hizmet', value: 'Çadır ve su')],
  places: const [
    (
      name: 'Örnek Park',
      address: 'Örnek Mahalle, Örnek Sokak',
      location: LatLng(39.9372, 32.8497),
      phone: null,
    ),
    (
      name: 'Örnek Meydan',
      address: 'Merkez Mahallesi, Örnek Cadde',
      location: LatLng(39.9203, 32.8541),
      phone: null,
    ),
  ],
  publishedAt: _today(19),
  sample: true,
);

/// Her gün 19.00 – 09.00 nöbeti.
final testRosters = [
  for (var weekday = 1; weekday <= 7; weekday++)
    DutyRoster(
      weekday: weekday,
      startsAt: 19 * 60,
      endsAt: 9 * 60,
      pharmacies: const [
        (
          name: 'Örnek Eczanesi',
          address: 'Örnek Mahalle · Örnek Sokak No: 1',
          location: LatLng(39.9203, 32.8541),
          phone: '0312 000 00 01',
        ),
        (
          name: 'Demo Eczanesi',
          address: 'Demo Mahallesi · Demo Caddesi No: 2',
          location: LatLng(39.9216, 32.8262),
          phone: '0312 000 00 02',
        ),
        (
          name: 'Şehir Örnek Eczanesi',
          address: 'Merkez Örnek · No: 3',
          location: LatLng(39.9455, 32.8541),
          phone: '0312 000 00 03',
        ),
      ],
      sample: true,
    ),
];

/// Gündüz açık eczaneler; pazar günü yalnızca ilki açıktır.
final testPharmacies = [
  for (final (index, place) in [
    ...testRosters.first.pharmacies,
    (
      name: 'Çınar Örnek Eczanesi',
      address: 'Çınar Mahallesi · No: 4',
      location: const LatLng(39.951, 32.8541),
      phone: null,
    ),
  ].indexed)
    Pharmacy(
      id: 'eczane-$index',
      place: place,
      opensAt: 9 * 60,
      closesAt: 19 * 60,
      weekdays: {1, 2, 3, 4, 5, 6, if (index == 0) 7},
      sample: true,
    ),
];

const testPlaces = [
  CityPlace(
    id: 'kale',
    name: 'Örnek Kalesi',
    type: PlaceType.historic,
    location: LatLng(39.941, 32.865),
    district: 'Kale Mahallesi, Merkez',
    summary: 'Şehre tepeden bakan surlar.',
    body: 'Kale eski dönemlerden kalmadır.\n\nSurlardan şehir görünür.',
    image: 'castle',
    details: [(label: 'Ücret', value: 'Ücretsiz')],
  ),
  CityPlace(
    id: 'park',
    name: 'Kuğulu Örnek Parkı',
    type: PlaceType.park,
    location: LatLng(39.902, 32.860),
    district: 'Göl Mahallesi, Merkez',
    image: 'swans',
  ),
  CityPlace(
    id: 'kutuphane',
    name: 'Örnek Halk Kütüphanesi',
    type: PlaceType.library,
    location: LatLng(39.919, 32.850),
    district: 'Okul Mahallesi, Merkez',
    details: [(label: 'Saat', value: 'Her gün 09.00 – 23.00')],
    sample: true,
  ),
  CityPlace(
    id: 'salon',
    name: 'Örnek Spor Salonu',
    type: PlaceType.sports,
    location: LatLng(39.934, 32.848),
    sample: true,
  ),
];

const testArticles = [
  HelpArticle(
    id: 'ariza',
    question: 'Nasıl arıza bildirimi oluştururum?',
    answer: 'Arıza Bildir düğmesine dokunun.',
  ),
  HelpArticle(
    id: 'kart',
    question: 'Ulaşım kartımı nasıl eklerim?',
    answer: 'Ulaşım Kartım’a dokunup kart numarasını yazın.',
  ),
  HelpArticle(
    id: 'tercih',
    question: 'Bildirim tercihlerimi nasıl değiştiririm?',
    answer: 'Profil ekranındaki Bildirim Tercihleri bölümünü açın.',
  ),
];

/// `news`, `city_stories`, `pharmacies`, `duty_pharmacies`, `city_places` ve
/// `help_articles` koleksiyonlarının bellekteki karşılığı.
class FakeCityContentRepository implements CityContentRepository {
  final _live = LiveSource();
  final news = <NewsItem>[];
  final stories = <CityStory>[];
  final pharmacies = <Pharmacy>[];
  final rosters = <DutyRoster>[];
  final places = <CityPlace>[];
  final articles = <HelpArticle>[];

  /// Doluyken canlı izlemeler bu hatayı verir (bağlantı sorunu denemeleri).
  AppFailure? streamFailure;

  void reset() {
    streamFailure = null;
    news
      ..clear()
      ..addAll(testNews);
    // Acil durum yoktur; toplanma halkası boştur.
    stories
      ..clear()
      ..add(testOutage);
    pharmacies
      ..clear()
      ..addAll(testPharmacies);
    rosters
      ..clear()
      ..addAll(testRosters);
    places
      ..clear()
      ..addAll(testPlaces);
    articles
      ..clear()
      ..addAll(testArticles);
  }

  /// İçerik konsoldan değiştirilmiş gibi açık ekranları yeniler.
  void changed() => _live.changed();

  Stream<List<T>> _watch<T>(Iterable<T> Function() read) =>
      _live.watch(() => read().toList(), failure: () => streamFailure);

  @override
  Stream<List<NewsItem>> watchNews({int limit = 50}) =>
      _watch(() => news.take(limit));

  @override
  Stream<List<CityStory>> watchStories() => _watch(() => stories);

  @override
  Stream<List<Pharmacy>> watchPharmacies() => _watch(() => pharmacies);

  @override
  Stream<List<DutyRoster>> watchDutyRosters() => _watch(() => rosters);

  @override
  Stream<List<CityPlace>> watchPlaces() => _watch(() => places);

  @override
  Stream<List<HelpArticle>> watchHelpArticles() => _watch(() => articles);
}
