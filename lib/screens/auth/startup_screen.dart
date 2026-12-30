// P-6.5 – Açılış ekranı

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';

/// Uygulamanın açılış ekranı. Telefonun açılışta ortada gösterdiği logo sola
/// kayar, yanında uygulamanın adı ve sloganı belirir. Önceki oturum varsa
/// kullanıcı doğrudan kendi ekranına, yoksa giriş ekranına geçer. Bağlantı
/// sorununda tekrar deneme ve giriş ekranına dönme seçenekleri sunar.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen>
    with SingleTickerProviderStateMixin {
  /// Logonun kayması ve düzenin okunacak kadar ekranda kalması.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  Widget? _destination;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() => _error = null);
    _restore();
  }

  Future<void> _restore() async {
    // Oturum, logo belirirken arka planda açılır; bekleme üst üste binmez.
    final intro = _intro.forward();
    try {
      final AppUser? user = await SessionStore.instance.restoreSession();
      await intro;
      if (!mounted) return;
      setState(
        () => _destination = user == null
            ? const LoginScreen()
            : homeForUser(user),
      );
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = _destination;
    if (destination != null) return destination;
    final error = _error;
    // Logo, telefonun açılış ekranındakiyle aynı yerde (tam ortada) başlasın
    // diye üstte ve altta eşit boşluk bırakılır.
    return Scaffold(
      body: Column(
        children: [
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _BrandReveal(progress: _intro),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 32, 32, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: error == null
                      ? _OpeningSession(intro: _intro)
                      : _StartupError(
                          message: error,
                          onRetry: _retry,
                          onLogin: () => setState(
                            () => _destination = const LoginScreen(),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Solda logo, sağda uygulamanın adı ve sloganı.
class _BrandReveal extends StatelessWidget {
  const _BrandReveal({required this.progress});

  final Animation<double> progress;

  /// Android ve iOS açılış ekranlarındaki logonun boyu; geçişte sıçramasın
  /// diye ikisi aynı tutulur.
  static const _logoSize = 144.0;

  @override
  Widget build(BuildContext context) {
    final slide = progress.drive(
      CurveTween(curve: const Interval(.1, .45, curve: Curves.easeInOutCubic)),
    );
    final fade = progress.drive(
      CurveTween(curve: const Interval(.25, .55, curve: Curves.easeOut)),
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SmartCityLogo(size: _logoSize),
          // Yazının yeri açıldıkça ortadaki logo kendiliğinden sola kayar.
          SizeTransition(
            sizeFactor: slide,
            axis: Axis.horizontal,
            alignment: Alignment.centerLeft,
            child: FadeTransition(
              opacity: fade,
              child: const Padding(
                padding: EdgeInsets.only(left: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppBrand.appName,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: SmartCityLogo.ink,
                        fontSize: 36,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.4,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      AppBrand.tagline,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(color: Color(0xFF51647A), fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Oturum, logo yerleştikten sonra hâlâ açılıyorsa görünen bekleme bilgisi.
class _OpeningSession extends StatelessWidget {
  const _OpeningSession({required this.intro});

  final Animation<double> intro;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: intro,
    builder: (context, child) =>
        intro.isCompleted ? child! : const SizedBox.shrink(),
    child: const Column(
      children: [
        SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppBrand.primary,
          ),
        ),
        SizedBox(height: 14),
        Text(
          'Oturumunuz açılıyor…',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppBrand.muted, fontSize: 14),
        ),
      ],
    ),
  );
}

class _StartupError extends StatelessWidget {
  const _StartupError({
    required this.message,
    required this.onRetry,
    required this.onLogin,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.cloud_off_rounded, size: 36, color: AppBrand.muted),
      const SizedBox(height: 10),
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppBrand.ink, fontSize: 15, height: 1.4),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: onRetry,
        style: FilledButton.styleFrom(
          backgroundColor: AppBrand.primary,
          minimumSize: const Size.fromHeight(50),
        ),
        child: const Text('Tekrar dene'),
      ),
      const SizedBox(height: 8),
      TextButton(onPressed: onLogin, child: const Text('Giriş ekranına git')),
    ],
  );
}
