# Yetkilendirme – Yerleşim ve Ölçüler

Küme: [06-authorization.md](../security/06-authorization.md)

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

## P-6.8 · `lib/core/auth_gate.dart`

```text
_filledStyle = zemin primary, en az boy 50
_showGate alt penceresi (showDragHandle true, isScrollControlled true, zemin white):
  SafeArea > SingleChildScrollView(dolgu EdgeInsets.zero) > Padding(dolgu 24,0,24,20) > Column(mainAxisSize min, çapraz stretch):
    Icon(icon, 40, renk primary)
    · 12
    Text(title, textAlign center, 19/w800 ink)
    · 8
    Text(reason, textAlign center, 14 muted satır 1.4)
    · 20
    …buttons(sheetContext)
```
