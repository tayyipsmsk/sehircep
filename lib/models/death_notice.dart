// P-3.3 – Cenaze

import 'package:flutter/foundation.dart';

import 'package:sehircep/models/funeral_plan.dart';

export 'package:sehircep/models/funeral_plan.dart';

/// Vefat bildiriminin, bildiren kişiye gösterilen aşaması.
enum NoticeStage {
  planPending('Program Bekleniyor'),
  announced('Duyuru Yayında'),
  graveSaved('Mezar Yeri Kayıtlı');

  const NoticeStage(this.label);
  final String label;
}

/// Vatandaşın "Vefat Bildir" formunda girdiği bilgiler.
@immutable
class DeathNoticeDraft {
  const DeathNoticeDraft({required this.name, this.plan, this.condolence = ''});

  /// Vefat edenin adı soyadı.
  final String name;

  /// Cenaze programı; henüz belli değilse `null`.
  final FuneralPlan? plan;

  /// Taziyelerin kabul edileceği adres; isteğe bağlıdır.
  final String condolence;
}

/// `death_notices` belgesi: vatandaşın vefat bildirimi, aynı zamanda herkese
/// açık cenaze duyurusu. Bu yüzden bildirenin adı ve telefonu burada bulunmaz.
@immutable
class DeathNotice extends DeathNoticeDraft {
  const DeathNotice({
    required this.id,
    required this.ownerId,
    required super.name,
    required this.createdAt,
    super.plan,
    super.condolence,
    this.graveLocation,
  });

  final String id;

  /// Vefatı bildiren vatandaş; programı ve mezar yerini yalnızca o ekler.
  final String ownerId;
  final DateTime createdAt;

  /// Mezarın haritada işaretlenen yeri; kaydedilene kadar `null`.
  final LatLng? graveLocation;

  NoticeStage get stage => graveLocation != null
      ? NoticeStage.graveSaved
      : plan != null
      ? NoticeStage.announced
      : NoticeStage.planPending;

  /// Program belliyse ve cenaze günü geldiyse mezar yeri kaydedilebilir.
  bool canSaveGrave(DateTime now) => plan?.dayReached(now) ?? false;
}

/// Bugünkü ve yaklaşan törenler yakından uzağa, ardından programı beklenen
/// duyurular.
List<DeathNotice> currentNotices(List<DeathNotice> all, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final coming = [
    for (final notice in all)
      if (notice.plan case final plan? when !plan.at.isBefore(today))
        (plan.at, notice),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [
    for (final (_, notice) in coming) notice,
    for (final notice in all)
      if (notice.plan == null) notice,
  ];
}
