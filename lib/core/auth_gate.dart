import 'package:flutter/material.dart';

import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';

/// Giriş gerektiren bir işlemi korur. Oturum açıksa [action] çalışır;
/// misafirse işlemin neden giriş istediğini anlatan pencere açılır.
void requireSignIn(
  BuildContext context, {
  required String reason,
  required VoidCallback action,
}) {
  if (!SessionStore.instance.isGuest) {
    action();
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.lock_person_outlined,
                size: 40,
                color: AppBrand.primary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Bu işlem için giriş yapın',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppBrand.ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  returnToLogin(context);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppBrand.primary,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Giriş yap'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CitizenRegistrationScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppBrand.primary,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Hesap oluştur'),
              ),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: TextButton.styleFrom(foregroundColor: AppBrand.muted),
                child: const Text('Şimdi değil'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Sık kullanılan giriş gerekçeleri; ekranlar arasında aynı dil korunur.
abstract final class SignInReason {
  static const report =
      'Arıza bildirimi oluşturmak ve sürecini takip etmek için hesabınızla giriş yapmanız gerekir.';
  static const requests =
      'Bildirim ve taleplerinizi görmek için hesabınızla giriş yapın.';
  static const profile =
      'Profil ve hesap ayarlarınız için giriş yapmanız gerekir.';
  static const notifications =
      'Size özel bildirimleri görmek için hesabınızla giriş yapın.';
  static const support =
      'Bir bildirime destek vermek için hesabınızla giriş yapın. Böylece her kişi yalnızca bir kez destek verebilir.';
  static const funeral =
      'Cenaze hizmeti talebi oluşturmak için hesabınızla giriş yapmanız gerekir. Vefat ilanlarını ve mezar yeri aramasını giriş yapmadan kullanabilirsiniz.';
  static const transitCard =
      'Ulaşım kartınızı ve bakiyenizi görmek için hesabınızla giriş yapın. Hatları ve durakları giriş yapmadan kullanabilirsiniz.';
}
