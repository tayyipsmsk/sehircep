# Eczaneler – Yerleşim ve Ölçüler

Küme: [16-pharmacies.md](../modules/16-pharmacies.md)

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

## P-16.1 · `lib/screens/citizen/pharmacies_screen.dart`

```text
pharmaciesTitle = 'Eczaneler'
PharmaciesScreen:
  Scaffold(zemin background):
    appBar: screenAppBar(pharmaciesTitle):
      actions: 
        IconButton(ipucu _searching ? 'Aramayı kapat' : 'Eczane ara', icon _searching ? close_rounded : search_rounded primaryDark, onPressed → _toggleSearch)
        · 8
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > Column:
      _searching ise:
        _buildSearch()
      Expanded > ListenableBuilder:
        NowBuilder:
          ListView(dolgu 20,4,20,24, children _content(now))
  _buildSearch():
    Padding(dolgu 20,0,20,8) > TextField(autofocus true, onChanged(value) → setState(() => _query = value)):
      decoration: InputDecoration(örnek yazı 'Eczane adı, mahalle veya sokak ara', hintStyle 14 muted, isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
        prefixIcon: Icon(search_rounded, renk muted)
  _content(now):
    channel = StoryChannel.pharmacy
    duty = _status.storiesOf(channel, now)
    duty?.firstOrNull case final shift? ise:
      _list(title shift.headline, description shift.description, places shift.places, sample shift.sample)
    open =
      her final pharmacy in _pharmacies.value ?? <Pharmacy>[] için:
        pharmacy.isOpen(now) ise:
          pharmacy
    open.isNotEmpty ise:
      _list(title 'Açık eczaneler', description _openHours(open, now), sample open.any((pharmacy) => pharmacy.sample), note duty == null ? yok : _status.emptyText(channel, now)):
        places: 
          her final pharmacy in open için:
            pharmacy.place
    pharmaciesError = _pharmacies.value == null ? _pharmacies.error : yok
    _status.errorOf(channel) ?? pharmaciesError case final message? ise:
      ErrorRetryView(message message, onRetry → _status.retryFailed(); if (pharmaciesError != null) _pharmacies.retry();)
    duty == null || _pharmacies.value == null ise:
      LoadingView
    EmptyStateView(icon channel.icon, title 'Şu an açık eczane yok', message _status.emptyText(channel, now))
  _list(title, description, places, sample, note):
    !_searching ise:
      ChannelBanner(StoryChannel.pharmacy)
      · 12
    AppPanel(anahtar 'eczaneler') > Column(çapraz start):
      ContentHeading(title, description description)
      · 10
      NearbyPlaceList(places, query _query)
    note != null ise:
      · 14
      SampleNote(note)
    sample ise:
      · 14
      SampleNote('Örnek bilgidir; gerçek adres ve kurum değildir.')
```
