# Proje Kurulumu – Yerleşim ve Ölçüler

Küme: [01-project-setup.md](../setup/01-project-setup.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir. Kodu yazarken prompt metniyle birlikte kullanılır:
davranışı prompt, görünümü bu döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur (`child`) |
| girintili satırlar | çocuklar (`children`) sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `x ise:` … `değilse:` | koşula göre gösterilen parça |
| `her … için:` | listedeki her öğe için yinelenen parça |
| `ipucu`, `örnek yazı`, `etiket` | `tooltip`, `hintText`, `labelText` |
| `_Ad(…):` | yalnızca o dosyada kullanılan yardımcı bileşen |

`onTap → …`, `onPressed → …` dokununca çalışan işlevi, `denetim(v) → …` alanın `validator` kuralını verir. Alt çizgiyle başlayan işlevler
(`_save` gibi) o ekrana özeldir; ne yaptıkları promptta anlatılır.

## P-1.4 · `lib/app.dart`

```text
SmartCityApp:
  MaterialApp(debugShowCheckedModeBanner false, title AppBrand.appName, localizationsDelegates GlobalMaterialLocalizations.delegates):
    locale: Locale('tr', 'TR')
    supportedLocales: 
      Locale('tr', 'TR')
    theme: ThemeData(useMaterial3 true, scaffoldBackgroundColor background):
      colorScheme: ColorScheme.fromSeed(seedColor primary)
      inputDecorationTheme: InputDecorationTheme(filled true, fillColor white, dolgu yatay 16 dikey 16, kenar _fieldBorder(fieldBorder), enabledBorder _fieldBorder(fieldBorder), focusedBorder _fieldBorder(primary, en 1.5))
    home: StartupScreen
```
