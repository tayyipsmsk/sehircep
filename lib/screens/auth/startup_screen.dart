import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/app_user.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/auth/login_screen.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/smart_city_logo.dart';

/// Uygulamanın açılış ekranı. Önceki oturum varsa kullanıcıyı doğrudan kendi
/// ekranına alır; yoksa giriş ekranını gösterir. Bağlantı sorununda tekrar
/// deneme ve giriş ekranına dönme seçenekleri sunar.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  Widget? _destination;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  void _retry() {
    setState(() => _error = null);
    _restore();
  }

  Future<void> _restore() async {
    try {
      final AppUser? user = await SessionStore.instance.restoreSession();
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
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SmartCityLogo(size: 84)),
                  const SizedBox(height: 10),
                  const Text(
                    AppBrand.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppBrand.primaryDark,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .3,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (error == null) ...[
                    const Center(
                      child: SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppBrand.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Oturumunuz açılıyor…',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppBrand.muted, fontSize: 14),
                    ),
                  ] else ...[
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 36,
                      color: AppBrand.muted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _retry,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppBrand.primary,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Tekrar dene'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () =>
                          setState(() => _destination = const LoginScreen()),
                      child: const Text('Giriş ekranına git'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
