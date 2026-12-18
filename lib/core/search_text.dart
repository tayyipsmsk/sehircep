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
