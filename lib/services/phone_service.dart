// P-1.6 – Cihaz ve internet servisleri

import 'package:url_launcher/url_launcher.dart';

/// Telefonun arama ekranını numara yazılı olarak açar; aramayı kişi başlatır.
abstract class PhoneService {
  static PhoneService instance = DevicePhoneService();

  /// Açılamazsa (telefon özelliği olmayan cihaz) `false` döner.
  Future<bool> dial(String number);
}

class DevicePhoneService implements PhoneService {
  @override
  Future<bool> dial(String number) async {
    final digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
    try {
      return await launchUrl(Uri(scheme: 'tel', path: digits));
    } on Exception {
      return false;
    }
  }
}
