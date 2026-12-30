// P-1.5 – Ortak yardımcılar

/// Kullanıcıya gösterilecek işlem hatası (giriş, kayıt, veri okuma/yazma).
/// [message] doğrudan ekranda gösterilecek Türkçe metindir.
class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;

  @override
  String toString() => message;
}
