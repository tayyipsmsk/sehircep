// P-6.4 – Oturum

import 'package:flutter/material.dart';

import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/login_screen.dart';

/// Oturumu kapatıp tüm ekran yığınını temizleyerek giriş ekranına döner.
void returnToLogin(BuildContext context) {
  SessionStore.instance.signOut();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}
