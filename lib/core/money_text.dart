/// Kuruş cinsinden tutarın ekrandaki yazımı: 125000 → "1.250,00 ₺". Tutarlar
/// yuvarlama hatası olmasın diye her yerde tam sayı kuruş olarak tutulur.
String liraText(int kurus) {
  final lira = (kurus.abs() ~/ 100).toString();
  final grouped = lira.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  final rest = (kurus.abs() % 100).toString().padLeft(2, '0');
  return '${kurus < 0 ? '−' : ''}$grouped,$rest ₺';
}
