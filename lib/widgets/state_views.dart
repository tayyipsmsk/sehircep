// P-2.4 – Ekran durumları

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Sunucudan veri okunan ekranların ortak yükleniyor ve hata görünümleri.

/// Ortada dönen gösterge ve açıklama.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Yükleniyor…'});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppBrand.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppBrand.muted, fontSize: 14),
        ),
      ],
    ),
  );
}

/// Veri okunamadığında açıklama ve "Tekrar dene" düğmesi.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Bilgiler yüklenemedi',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: Icons.cloud_off_rounded,
    title: title,
    message: message,
    action: FilledButton.tonalIcon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh_rounded, size: 19),
      label: const Text('Tekrar dene'),
    ),
  );
}

/// İçeriğin üstünde duran dar hata şeridi; içerik görünmeye devam eder.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    decoration: BoxDecoration(
      color: const Color(0xFFFBEAE9),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_rounded, size: 19, color: Color(0xFFB3261E)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              color: AppBrand.ink,
              fontSize: 12.5,
              height: 1.3,
            ),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Tekrar dene')),
      ],
    ),
  );
}
