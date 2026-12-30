// P-1.5 – Ortak yardımcılar

/// Türkçe harf ve büyük/küçük harf farkını yok sayan arama anahtarı;
/// "ŞEHİR" ile "sehir" aynı sonucu verir.
String searchKey(String text) {
  const from = 'İIıÖöÜüŞşÇçĞğ';
  const to = 'iiioouussccgg';
  final buffer = StringBuffer();
  for (final char in text.split('')) {
    final index = from.indexOf(char);
    buffer.write(index == -1 ? char.toLowerCase() : to[index]);
  }
  return buffer.toString().trim();
}

/// `graves` belgelerindeki `searchKeys` alanının en uzun öneki
/// (`tool/firebase/city_data.mjs` ile aynı).
const longestSearchPrefix = 15;

/// Addaki her sözcüğün iki harften başlayan önekleri: "meh" yazınca "Mehmet"
/// bulunur.
List<String> searchPrefixes(String name) => {
  for (final word in searchKey(name).split(RegExp(r'\s+')))
    for (var end = 2; end <= word.length && end <= longestSearchPrefix; end++)
      word.substring(0, end),
}.toList();
