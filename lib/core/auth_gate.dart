// P-6.8 – Giriş ve yetki kapısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/navigation.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/citizen_registration_screen.dart';

/// Giriş ya da yetki gerektiren bir işlemi korur. Misafire neden giriş
/// istendiği anlatılır. [permission] verilmişse ve rolünde kapalıysa oturumu
/// açık kişiye işlemin kapalı olduğu söylenir; böylece doldurduğu form en
/// sonda reddedilmez. Diğer durumlarda [action] çalışır.
void requireSignIn(
  BuildContext context, {
  required String reason,
  required VoidCallback action,
  Permission? permission,
}) {
  final user = SessionStore.instance.user;
  if (user == null) {
    _showGate(
      context,
      icon: Icons.lock_person_outlined,
      title: 'Bu işlem için giriş yapın',
      reason: reason,
      buttons: (sheetContext) => [
        FilledButton(
          onPressed: () {
            Navigator.of(sheetContext).pop();
            returnToLogin(context);
          },
          style: _filledStyle,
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
    );
  } else if (permission != null && !user.can(permission)) {
    _showGate(
      context,
      icon: Icons.block_rounded,
      title: 'Bu işlem şu anda kapalı',
      reason: permission == Permission.supportReports
          ? 'Bildirimlere destek verme ve beğenme şu anda hesabınıza kapalı.'
          : 'Bildirim yapma ve bildirimlerinizi değiştirme şu anda hesabınıza '
                'kapalı. Önceki bildirimlerinizi İşlemlerim ekranında '
                'görebilirsiniz.',
      buttons: (sheetContext) => [
        FilledButton(
          onPressed: () => Navigator.of(sheetContext).pop(),
          style: _filledStyle,
          child: const Text('Tamam'),
        ),
      ],
    );
  } else {
    action();
  }
}

final _filledStyle = FilledButton.styleFrom(
  backgroundColor: AppBrand.primary,
  minimumSize: const Size.fromHeight(50),
);

void _showGate(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String reason,
  required List<Widget> Function(BuildContext sheetContext) buttons,
}) => showModalBottomSheet<void>(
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
            Icon(icon, size: 40, color: AppBrand.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
            ...buttons(sheetContext),
          ],
        ),
      ),
    ),
  ),
);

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
      'Vefat bildirimi yapmak için hesabınızla giriş yapmanız gerekir. Cenaze duyurularını ve mezar yeri aramasını giriş yapmadan kullanabilirsiniz.';
  static const transitCard =
      'Ulaşım kartınızı ve bakiyenizi görmek için hesabınızla giriş yapın. Hatları ve durakları giriş yapmadan kullanabilirsiniz.';
}
