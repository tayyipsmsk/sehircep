// P-1.5 – Ortak yardımcılar

/// Tarih ve saatle ilgili kullanıcıya gösterilen Türkçe metinler.
library;

const _months = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const _weekdays = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

/// Günün saatine göre selamlama: Günaydın, İyi günler, İyi akşamlar,
/// İyi geceler.
String greetingFor(DateTime time) {
  final hour = time.hour;
  if (hour >= 5 && hour < 11) return 'Günaydın';
  if (hour >= 11 && hour < 17) return 'İyi günler';
  if (hour >= 17 && hour < 22) return 'İyi akşamlar';
  return 'İyi geceler';
}

/// Örnek: "18 Aralık Cuma".
String longDate(DateTime time) =>
    '${time.day} ${_months[time.month - 1]} ${_weekdays[time.weekday - 1]}';

/// Gün ve ay, ör. "18 Aralık".
String shortDate(DateTime time) => '${time.day} ${_months[time.month - 1]}';

/// Yılıyla birlikte, ör. "18 Aralık 2026".
String fullDate(DateTime time) => '${shortDate(time)} ${time.year}';

/// Saat, ör. "13.15".
String clockTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}.'
    '${time.minute.toString().padLeft(2, '0')}';

/// Gün ve saat, ör. "24 Aralık Perşembe, 13.15".
String dateAndTime(DateTime time) => '${longDate(time)}, ${clockTime(time)}';

/// Yakın günler adıyla, diğerleri tarihiyle: Bugün, Yarın, Dün, "2 Aralık".
String nearDay(DateTime time, DateTime now) {
  if (_sameDay(time, now)) return 'Bugün';
  // Gün sayısı değil takvim günü eklenir; yaz saati geçişinde kaymaz.
  if (_sameDay(time, DateTime(now.year, now.month, now.day + 1))) {
    return 'Yarın';
  }
  if (_sameDay(time, DateTime(now.year, now.month, now.day - 1))) return 'Dün';
  return shortDate(time);
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Bildirim listelerinde kullanılan grup adı: Bugün, Dün, Daha önce.
String dayGroupOf(DateTime time, DateTime now) {
  if (_sameDay(time, now)) return 'Bugün';
  if (_sameDay(time, now.subtract(const Duration(days: 1)))) return 'Dün';
  return 'Daha önce';
}

/// Örnek: "5 dk önce", "2 saat önce", "Dün 14.30", "3 gün önce", "2 Aralık".
String relativeTime(DateTime time, DateTime now) {
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Şimdi';
  if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
  if (_sameDay(time, now)) return '${diff.inHours} saat önce';
  if (_sameDay(time, now.subtract(const Duration(days: 1)))) {
    return 'Dün ${clockTime(time)}';
  }
  // Geçen 24 saatler değil takvim günleri sayılır; dünden önceki gün 2'dir.
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;
  if (days < 7) return '$days gün önce';
  return '${time.day} ${_months[time.month - 1]}';
}
