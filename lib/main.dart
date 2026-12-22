import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/app.dart';
import 'package:sehircep/firebase_options.dart';

/// `--dart-define=USE_FIREBASE_EMULATOR=true` ile derlenirse uygulama canlı
/// proje yerine bilgisayardaki Firebase öykünücüsüne bağlanır (geliştirme).
const _useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

Future<void> main() async {
  // Firebase, ilk ekran açılmadan önce bir kez başlatılır. Bağlantı bilgileri
  // flutterfire configure ile üretilen firebase_options.dart dosyasındadır.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulator) {
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8085);
    // Web'de saklanan oturum, sayfa yenilenince öykünücü bağlantısından önce
    // açılıp isteklerin canlı projeye gitmesine yol açıyor. Geliştirmede
    // oturum yalnızca sayfa açıkken tutulur.
    if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.NONE);
  }
  runApp(const SmartCityApp());
}
