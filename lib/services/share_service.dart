// P-1.6 – Cihaz ve internet servisleri

import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Metni telefondaki uygulamalarla (mesaj, e-posta vb.) paylaşır.
abstract class ShareService {
  static ShareService instance = DeviceShareService();

  /// Paylaşım penceresi açılamazsa metin panoya kopyalanır ve `false` döner.
  /// [origin], iPad'de pencerenin açılacağı düğmenin yeridir.
  Future<bool> shareText(String text, {String? subject, Rect? origin});
}

class DeviceShareService implements ShareService {
  @override
  Future<bool> shareText(String text, {String? subject, Rect? origin}) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: subject,
          sharePositionOrigin: origin,
          mailToFallbackEnabled: false,
        ),
      );
      if (result.status != ShareResultStatus.unavailable) return true;
    } on Exception {
      // Bilgisayar tarayıcılarının bir kısmında paylaşım penceresi yoktur.
    }
    await Clipboard.setData(ClipboardData(text: text));
    return false;
  }
}
