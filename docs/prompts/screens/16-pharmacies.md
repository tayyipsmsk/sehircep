# Eczaneler – Yerleşim ve Ölçüler

Küme: [16-pharmacies.md](../modules/16-pharmacies.md)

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

## P-16.1 · `lib/screens/citizen/pharmacies_screen.dart`

```text
pharmaciesTitle = 'Eczaneler'
PharmaciesScreen:
  Scaffold(zemin background):
    üst çubuk: screenAppBar(pharmaciesTitle):
      düğmeler: 
        IconButton(ipucu (searching ise 'Aramayı kapat', değilse 'Eczane ara'), simge (searching ise close_rounded, değilse search_rounded) primaryDark, basınca → toggleSearch)
        · 8
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > Column:
      searching ise:
        buildSearch
      Expanded > ListenableBuilder:
        NowBuilder:
          ListView(dolgu 20,4,20,24, children content(now))
  buildSearch:
    Padding(dolgu 20,0,20,8) > TextField(autofocus true, değişince (value) → query: value):
      süs: InputDecoration(örnek yazı 'Eczane adı, mahalle veya sokak ara', hintStyle 14 muted, isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
        ön simge: Icon(search_rounded, renk muted)
  content(now):
    channel = pharmacy
    duty = status.storiesOf(channel, now)
    duty.firstOrNull var (shift) ise:
      list(başlık shift.headline, description shift.description, places shift.places, sample shift.sample)
    open:
      pharmacies verisi, yoksa boş liste içindeki her pharmacy için:
        pharmacy.isOpen(now) ise:
          pharmacy
    open doluysa:
      list(başlık 'Açık eczaneler', description openHours(open, now), sample open içinde sample olan var, note (duty yoksa yok, değilse status.emptyText(channel, now))):
        places: 
          open içindeki her pharmacy için:
            pharmacy.place
    pharmaciesError = pharmacies verisi yoksa pharmacies hatası, değilse yok
    status.errorOf(channel), yoksa pharmaciesError var (message) ise:
      ErrorRetryView(ileti message, onRetry → status.retryFailed; pharmaciesError varsa pharmacies.retry)
    duty yok ya da pharmacies verisi yoksa:
      LoadingView
    EmptyStateView(simge channel.icon, başlık 'Şu an açık eczane yok', ileti status.emptyText(channel, now))
  list(title, description, places, sample, note):
    searching değilse:
      ChannelBanner(pharmacy)
      · 12
    AppPanel(anahtar 'eczaneler') > Column(çapraz start):
      ContentHeading(title, description)
      · 10
      NearbyPlaceList(places, query)
    note varsa:
      · 14
      SampleNote(note)
    sample ise:
      · 14
      SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.')
```
