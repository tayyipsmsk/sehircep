# Proje Kurulumu – Yerleşim ve Ölçüler

Küme: [01-project-setup.md](../setup/01-project-setup.md)

Bu dosya, kümedeki ekranların yerleşimini ve ölçülerini verir; promptla birlikte kullanılır: davranışı prompt, görünümü bu
döküm belirler. Ölçüler mantıksal piksel, renk adları `AppBrand` renkleridir. Kodu sen yazarsın.

| Yazım | Anlamı |
|---|---|
| `A > B` | B, A'nın tek çocuğudur |
| girintili satırlar | çocuklar, sırasıyla |
| `· 10` | 10 boşluk (sütunda yükseklik, satırda genişlik) |
| `Text('…', 14/w700 ink satır 1.3)` | yazı boyutu / kalınlık, renk, satır yüksekliği |
| `dolgu 20,4,20,14` | sol, üst, sağ, alt iç boşluk; `yatay`, `dikey`, `üst`, `alt` tek yönlüdür |
| `yarıçap 18 kenar 1px cardBorder` | köşe yarıçapı ve kenarlık |
| `mesaj varsa:` … `değilse:` | koşula göre gösterilen parça |
| `… içindeki her … için:` | listedeki her öğe için yinelenen parça |
| `(a ise 8, değilse 10)` | duruma göre değişen değer |
| `'{n} kayıt'` | süslü ayraç içi, o andaki değerle yazılır |
| `dokununca → …`, `basınca → …` | o işlev çalışır; ne yaptığı promptta anlatılır |
| `denetim (value) → …` | form alanının uyarı kuralı |
| `cardBorder %55` | rengin saydamlığı |

Promptta adı geçmeyen bileşen ve işlevler yalnızca o dosyada kullanılır; gizli (`_` ile başlayan) tanımlanır.

## P-1.4 · `lib/app.dart`

```text
SmartCityApp:
  MaterialApp(debugShowCheckedModeBanner false, başlık appName, localizationsDelegates GlobalMaterialLocalizations.delegates):
    locale: Locale('tr', 'TR')
    supportedLocales: 
      Locale('tr', 'TR')
    theme: ThemeData(useMaterial3 true, scaffoldBackgroundColor background):
      colorScheme: ColorScheme.fromSeed(seedColor primary)
      inputDecorationTheme: InputDecorationTheme(dolu true, dolgu rengi white, dolgu yatay 16 dikey 16, kenar fieldBorder(fieldBorder), enabledBorder fieldBorder(fieldBorder), focusedBorder fieldBorder(primary, en 1.5))
    home: StartupScreen
```
