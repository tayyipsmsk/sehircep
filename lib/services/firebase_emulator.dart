// P-1.3 – Firebase ve platform ayarları

import 'package:flutter/foundation.dart';

/// `--dart-define=USE_FIREBASE_EMULATOR=true` ile derlenirse uygulama canlı
/// proje yerine bilgisayardaki Firebase öykünücüsüne bağlanır (geliştirme).
const useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

const authEmulatorPort = 9099;
const firestoreEmulatorPort = 8085;

/// Öykünücünün adresi. Android öykünücüsü bilgisayara 10.0.2.2 ile ulaşır.
String get firebaseEmulatorHost =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? '10.0.2.2'
    : 'localhost';
