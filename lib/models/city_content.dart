// P-3.5 – Şehir içeriği

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

/// Haberde ve durumda gösterilen bilgi satırı, ör. "Saat: 09.00 – 12.00".
typedef ContentDetail = ({String label, String value});

/// Durumda listelenen yer, ör. nöbetçi eczane. Haritadaki yeri ya da telefonu
/// yazılmamışsa [location] ve [phone] `null`'dır.
typedef ContentPlace = ({
  String name,
  String address,
  LatLng? location,
  String? phone,
});

/// Yerler ve [from] noktasına metre cinsinden kuş uçuşu uzaklıkları, yakından
/// uzağa. Yeri yazılmamış olanlar sona kalır; [from] bilinmiyorsa sıra değişmez.
List<({ContentPlace place, double? meters})> placesByDistance(
  List<ContentPlace> places,
  LatLng? from,
) {
  double? metersTo(LatLng? point) => from == null || point == null
      ? null
      : const Distance().distance(from, point);
  final result = [
    for (final place in places)
      (place: place, meters: metersTo(place.location)),
  ];
  if (from == null) return result;
  return result..sort(
    (a, b) =>
        (a.meters ?? double.infinity).compareTo(b.meters ?? double.infinity),
  );
}

/// Haber konuları. Kesinti ve yol çalışması gibi aksaklıklar haber değildir;
/// kısa süreli durumlar [CityStory] ile halkalarda bildirilir.
enum NewsCategory {
  project('Şehir Projesi'),
  event('Etkinlik'),
  transport('Ulaşım'),
  environment('Çevre');

  const NewsCategory(this.label);
  final String label;
}

/// `news` belgesi: şehrin olumlu gelişmeleri ve etkinlikleri, ör. açılan köprü,
/// yenilenen park, konser. Süresi dolmaz.
@immutable
class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.category,
    required this.publishedAt,
    this.summary = '',
    this.body = '',
    this.image,
    this.details = const [],
    this.sample = false,
  });

  final String id;
  final String title;
  final NewsCategory category;
  final DateTime publishedAt;

  /// Listede ve haberin başında gösterilen kısa açıklama.
  final String summary;

  /// Haber metni; paragraflar boş satırla ayrılır.
  final String body;

  /// Uygulamadaki hazır görselin adı; yoksa kategoriye özgü çizim gösterilir.
  final String? image;
  final List<ContentDetail> details;

  /// Kurgusal örnek içerik; ekranda böyle belirtilir.
  final bool sample;
}

/// Ana sayfadaki halkalar, gösterim sırasıyla. Yayında durumu olmayan halka
/// görünmez.
enum StoryChannel {
  outage('Su Kesintisi'),
  power('Elektrik Kesintisi'),
  pharmacy('Nöbetçi Eczane'),
  assembly('Toplanma'),
  roadwork('Yol Çalışması'),
  notices('Cenaze Duyuruları');

  const StoryChannel(this.label);
  final String label;
}

/// Bir halkanın içindeki tek durum. Kesintiler, yol çalışmaları ve acil toplanma
/// yerleri `city_stories` belgesidir; nöbetçi eczaneler [DutyRoster] çizelgesinden,
/// cenaze duyuruları vefat bildirimlerinden hazırlanır.
@immutable
class CityStory {
  const CityStory({
    required this.id,
    required this.channel,
    required this.headline,
    required this.publishedAt,
    this.description = '',
    this.details = const [],
    this.places = const [],
    this.expiresAt,
    this.noticeId,
    this.sample = false,
  });

  /// Bitişi ayrıca yazılmamış durum bu kadar yayında kalır.
  static const lifetime = Duration(days: 1);

  final String id;
  final StoryChannel channel;
  final String headline;
  final String description;
  final List<ContentDetail> details;
  final List<ContentPlace> places;
  final DateTime publishedAt;

  /// Bir günden farklı sürecekse durumun kalkacağı an.
  final DateTime? expiresAt;

  /// Cenaze duyurusunda vefat bildiriminin kimliği.
  final String? noticeId;
  final bool sample;

  bool isLive(DateTime now) =>
      !now.isBefore(publishedAt) &&
      now.isBefore(expiresAt ?? publishedAt.add(lifetime));
}

/// `pharmacies` belgesi: eczane ve olağan çalışma saatleri. Gece ve tatil
/// nöbetleri [DutyRoster] çizelgesindedir.
@immutable
class Pharmacy {
  const Pharmacy({
    required this.id,
    required this.place,
    required this.opensAt,
    required this.closesAt,
    required this.weekdays,
    this.sample = false,
  });

  final String id;
  final ContentPlace place;

  /// Açılış ve kapanış dakikası, ör. 09.00 için 540, 19.00 için 1140.
  final int opensAt;
  final int closesAt;

  /// Açık olduğu günler; 1 pazartesi, 7 pazar.
  final Set<int> weekdays;
  final bool sample;

  bool isOpen(DateTime now) {
    final minute = now.hour * 60 + now.minute;
    return weekdays.contains(now.weekday) &&
        minute >= opensAt &&
        minute < closesAt;
  }
}

/// `duty_pharmacies` belgesi: haftanın bir gününde nöbetçi olan eczaneler.
/// Çizelge her hafta kendiliğinden tekrarlanır.
@immutable
class DutyRoster {
  const DutyRoster({
    required this.weekday,
    required this.startsAt,
    required this.endsAt,
    required this.pharmacies,
    this.sample = false,
  });

  /// 1 pazartesi, 7 pazar.
  final int weekday;

  /// Mesainin bitip nöbetin başladığı dakika, ör. 19.00 için 1140.
  final int startsAt;

  /// Nöbetin ertesi sabah bittiği dakika, ör. 09.00 için 540.
  final int endsAt;
  final List<ContentPlace> pharmacies;
  final bool sample;

  /// [day] günü başlayan nöbetin başlangıcı ve bitişi.
  (DateTime, DateTime) shiftOn(DateTime day) => (
    DateTime(day.year, day.month, day.day, 0, startsAt),
    DateTime(day.year, day.month, day.day + 1, 0, endsAt),
  );
}

/// `help_articles` belgesi: Yardım ve Destek ekranındaki soru ve yanıtı.
@immutable
class HelpArticle {
  const HelpArticle({
    required this.id,
    required this.question,
    required this.answer,
  });

  final String id;
  final String question;
  final String answer;
}
