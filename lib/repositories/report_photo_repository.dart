// P-9.2 – Bildirim ve fotoğraf depoları

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:sehircep/models/report.dart';
import 'package:sehircep/repositories/firestore_failures.dart';

/// Bildirim fotoğrafları. Ücretsiz planda Firebase Storage olmadığından
/// küçültülmüş fotoğraflar `report_photos` koleksiyonunda, bildirimden ayrı
/// belgelerde durur; böylece harita ve listeler fotoğrafları indirmez.
/// Storage'a geçilirse yalnızca bu sınıf değişir.
abstract class ReportPhotoRepository {
  static ReportPhotoRepository instance = FirestoreReportPhotoRepository();

  /// Fotoğrafın JPEG verisi; yoksa `null`.
  Future<Uint8List?> fetch(String reportId, ReportPhotoKind kind);
}

class FirestoreReportPhotoRepository implements ReportPhotoRepository {
  /// Son açılan bildirim fotoğrafları; ayrıntı ekranına dönünce yeniden
  /// indirilmez. Çalışma fotoğrafı değişebildiği için burada tutulmaz.
  static final _recent = <String, Uint8List>{};
  static const _recentLimit = 12;

  static String _idOf(String reportId, ReportPhotoKind kind) =>
      '${reportId}_${kind.name}';

  static DocumentReference<Map<String, dynamic>> _ref(
    String reportId,
    ReportPhotoKind kind,
  ) => FirebaseFirestore.instance
      .collection('report_photos')
      .doc(_idOf(reportId, kind));

  @override
  Future<Uint8List?> fetch(String reportId, ReportPhotoKind kind) async {
    final id = _idOf(reportId, kind);
    final cached = _recent[id];
    if (cached != null) return cached;
    return guardFirestore(() async {
      final data = (await _ref(reportId, kind).get()).data()?['data'];
      if (data is! Blob) return null;
      if (kind == ReportPhotoKind.after) return data.bytes;
      if (_recent.length >= _recentLimit) _recent.remove(_recent.keys.first);
      return _recent[id] = data.bytes;
    }, fallback: 'Fotoğraf yüklenemedi.');
  }

  /// Fotoğrafı bildirimle aynı işlemde yazar; biri kaydedilmezse diğeri de
  /// kaydedilmez.
  static void write(
    Transaction transaction, {
    required String reportId,
    required ReportPhotoKind kind,
    required Uint8List bytes,
    required String uploadedBy,
  }) => transaction.set(_ref(reportId, kind), {
    'reportId': reportId,
    'kind': kind.name,
    'contentType': 'image/jpeg',
    'data': Blob(bytes),
    'uploadedBy': uploadedBy,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
