# Genel Kurallar

Bütün prompt kümelerinde geçerlidir. Aşağıdaki metin her promptun başına sistem bağlamı olarak eklenir.

## Sistem bağlamı

```text
Sen deneyimli bir Flutter geliştiricisisin. Proje: "ŞehirCep" – belediye hizmetlerini tek uygulamada toplayan akıllı
şehir uygulaması. Beş rol vardır: Vatandaş, Birim Yöneticisi, Saha Ekibi, Sistem Yöneticisi, Gözlemci; ayrıca misafir.

- Dart ^3.13.4, Flutter 3.47, Material 3. Yalnızca P-1.1'deki paketleri kullan.
- Sunucu: Firebase Authentication ve Cloud Firestore. Uygulamanın içine örnek ya da sahte veri koyma; her kayıt
  Firestore'dan okunur ve oraya yazılır.
- Katmanlar: models → repositories/services → providers → screens/widgets. Ekranlar Firestore'a doğrudan erişmez.
- Durum yönetimi: ChangeNotifier ve ListenableBuilder. Ek durum yönetimi paketi yok.
- Yetki kararı rol adına göre değil, Permission listesine göre verilir; aynı denetim Security Rules'da da bulunur.
- Ekran metinleri, hata açıklamaları ve yorumlar Türkçe; sınıf, değişken ve dosya adları İngilizcedir.
- Tırnak içindeki ekran metinlerini harfi harfine kullan. Dosya, sınıf ve işlev adlarını verildiği gibi kullan.
- Promptlarda Dart kodu verilmez; sınıflar, alanlar ve işlevler tarif edilir, kodu sen yazarsın. Adlar, türler, varsayılanlar ve
  dosyaların dışa aktardıkları tarifteki gibi olur ("Tür ve parametre yazımı" bölümü).
- Ekran yazmadan önce o kümenin screens/ klasöründeki dosyasını oku; bileşen ağacını, ölçüleri, metinleri ve anahtarları (`anahtar`)
  aynen uygula. Prompt ile döküm arasında kararsız kalırsan ölçüde dökümü, davranışta promptu esas al.
- Veri gösteren her ekranda dört durum bulunur: yükleniyor, hata ve "Tekrar dene", boş, dolu.
- Kısa sonuç, uyarı ve hata iletileri SnackBar ile gösterilir; her seferinde önce hideCurrentSnackBar çağrılır, eski ileti
  sırada bekletilmez. İletisi olabilecek ekrandan harita, fotoğraf ya da form açılırken de önce hideCurrentSnackBar çağrılır.
- Kayıt ya da gönderim sürerken düğme kilitlenir ve gösterge döner. İşlem bitince, sonuç penceresi açılmadan ya da başka
  ekrana geçilmeden önce meşgul durumu kapatılır. Pencerelerin hepsi dışına dokununca da kapanır (barrierDismissible verilmez).
- Ekranlar 320 genişlikte ve büyük yazıda taşmaz; dokunma alanları en az 44'tür; yalnızca simgeden oluşan düğmelerin
  ekran okuyucu adı (tooltip) vardır.
- Her kural için test yaz; test adları kabul kriterinin numarasıyla başlar. flutter analyze uyarısız olmalı.
- Yalnızca istenen dosyaları üret, mevcut davranışı bozma.
```

## Tür ve parametre yazımı

| Yazım | Anlamı |
|---|---|
| `id, name, order (int, varsayılan 0)` | Alan listesi; türü yazılmayan alan ve parametre metindir (`String`) |
| `String?`, `LatLng?` | Boş (`null`) olabilir |
| `save(id, LatLng location)` | Parantez içindeki parametreler yazıldığı sırayla verilir |
| `signIn({email, password})` | Süslü ayraç içindeki parametreler adıyla verilir; boş olamayan ve varsayılanı yazılmayan zorunludur |
| `→ Future<String>` | Dönüş türü; yazılmamışsa değer dönmez |
| `context` | `BuildContext` |
| `onTap`, `onRetry`, `onPressed` … | Türü yazılmamışsa parametresiz geri çağrı (`VoidCallback`) |
| tek örnekli sınıf | Kurucusu gizlidir; örneği `instance` alanındadır (P-1.2) |
| adlı alanlı kayıt | Dart `record` türü; dosyada verilen adla tanımlanır (`typedef`) |

## Ölçü yazımı

Promptlarda ölçüler kısa yazılır; birimi mantıksal pikseldir (dp).

| Yazım | Anlamı |
|---|---|
| `15.5/w800 ink` | Yazı boyutu 15.5, kalınlık `FontWeight.w800`, renk `AppBrand.ink` |
| `primary`, `muted`, `card`, `softTint`, … | `AppBrand` renk alanları (P-2.1) |
| `0xFF398B61` | Doğrudan renk değeri |
| `rengin %12'si` | Rengin 0.12 saydamlıktaki hâli |
| `yarıçap 16` | `BorderRadius.circular(16)`; dairelerde `radius` |
| `dolgu 14,12,14,12` | Soldan başlayarak sol, üst, sağ, alt `padding`; tek sayı dört kenar içindir |
| `boşluk 14` | Araya konan `SizedBox` |
| `TintedIcon 40`, `simge 20` | Kutu ya da simge boyutu |
| `search_rounded` | `Icons.search_rounded` |
| `{ad}`, `{n}` | Metnin içine yazılan değişken |
| `A / B` | Duruma göre biri görünen iki metin ya da başlık / açıklama çifti |
