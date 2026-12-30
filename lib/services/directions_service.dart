// P-1.6 – Cihaz ve internet servisleri

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

/// Yol tarifini telefonun harita uygulamasında açar.
abstract class DirectionsService {
  static DirectionsService instance = DeviceDirectionsService();

  /// Açılamazsa `false` döner.
  Future<bool> openTo(LatLng destination);

  /// Harita verisinin telif sayfası gibi web adresleri.
  Future<bool> openPage(Uri page);
}

class DeviceDirectionsService implements DirectionsService {
  @override
  Future<bool> openTo(LatLng destination) {
    final point = '${destination.latitude},${destination.longitude}';
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    return openPage(
      apple && !kIsWeb
          ? Uri.https('maps.apple.com', '/', {'daddr': point})
          : Uri.https('www.google.com', '/maps/dir/', {
              'api': '1',
              'destination': point,
            }),
    );
  }

  @override
  Future<bool> openPage(Uri page) async {
    try {
      return await launchUrl(page, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
