import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/app.dart';
import 'package:sehircep/firebase_options.dart';

Future<void> main() async {
  // Firebase, ilk ekran açılmadan önce bir kez başlatılır. Bağlantı bilgileri
  // flutterfire configure ile üretilen firebase_options.dart dosyasındadır.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartCityApp());
}
