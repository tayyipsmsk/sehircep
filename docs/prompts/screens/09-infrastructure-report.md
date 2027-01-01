# Arıza Bildirimi – Yerleşim ve Ölçüler

Küme: [09-infrastructure-report.md](../modules/09-infrastructure-report.md)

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

## P-9.1 · `lib/widgets/photo_source_sheet.dart`

```text
removeColor = 0xFFB3261E
pickPhotoWithSheet alt penceresi (tutamaç true, zemin card):
  SafeArea > Column(ana boyut min):
    [service.hasCamera ise camera, gallery, onRemove varsa remove] içindeki her choice için:
      ListTile(dokununca → kapanır (sonuç choice)):
        solda: Icon(choice.icon, renk (choice = remove ise removeColor, değilse primaryDark))
        başlık: Text(choice.label, w700 (choice = remove ise removeColor, değilse ink))
    · 8
```

## P-9.3 · `lib/screens/citizen/location_picker_screen.dart`

```text
LocationPickerScreen(initial, title (varsayılan 'Konumu Seçin'), hint (varsayılan 'İğneyi sorunun olduğu yere getirin.'), action (varsayılan 'Bu Konumu Kullan'), zoom (varsayılan 17), showAddress (varsayılan true), check):
  Scaffold(zemin background, appBar screenAppBar(title)):
    gövde: Column:
      Expanded > Stack:
        Positioned.fill > CityMap(center point, zoom, onMoved → moved)
        Center > IgnorePointer > Padding(dolgu alt 44) > SizedBox(en 48, boy 44) > MapPin(renk 0xFFC44843, boyut 42)
        Positioned(sağ 12, alt 12) > MapRoundButton(simge my_location_rounded, ipucu 'Konumuma git', meşgul locating, basınca → goToUser)
      SafeArea(üst false) > Padding(dolgu 20,14,20,12) > Column(çapraz stretch):
        Row:
          TintedIcon(location_on_outlined, boyut 40)
          · 12
          Expanded > Text((problem, yoksa searching ise 'Adres aranıyor…', değilse (address, yoksa hint)), w700 (problem yoksa ink, değilse 0xFFB3261E) satır 1.3)
        · 14
        FilledButton(stil zemin primaryDark, en az boy 52, biçim StadiumBorder, basınca → confirm) > Text(action)
```

## P-9.4 · `lib/screens/citizen/infrastructure_report.dart`

```text
teal = primaryDark
similarDistanceMeters = 150.0
InfrastructureReportScreen(previous):
  continueDespiteSimilar penceresi:
    SimilarReportDialog(report, own, canSupport)
  send penceresi:
    ReportSentDialog
  PopScope(canPop step = 0, onPopInvokedWithResult (didPop, result) → didPop değil ve step > 0 ise step: isFollowUp ise 0, değilse step - 1) > Scaffold(zemin background):
    üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      solda: IconButton(ipucu 'Geri', simge arrow_back_rounded, basınca → goBack)
      başlık: Text('Arıza Bildir', w800 ink)
      düğmeler: 
        Container(dış boşluk sağ 16, dolgu yatay 11 dikey 6, renk softTint, yarıçap 20) > Text((isFollowUp ise 'Adım {step = 0 ise 1, değilse 2} / 2', değilse 'Adım {step + 1} / 3'), 12/w700 teal)
    gövde: SafeArea(alt false) > Center > ConstrainedBox(sınır maxWidth 560) > ListView(dolgu 20,8,20,20):
      ProgressIndicator(step, isFollowUp)
      · 22
      step = 0 ise:
        buildPhotoStep
      step = 1 ise:
        buildCategoryStep
      step = 2 ise:
        buildSummaryStep
    alt çubuk: SafeArea > Padding(dolgu 20,8,20,12) > SizedBox(boy 54) > FilledButton(stil zemin teal, biçim StadiumBorder, yazı 16/w700, basınca → saved ya da busy ise yok, değilse continue):
      busy ise:
        Row(ana boyut min):
          SizedBox.square(dimension 18) > CircularProgressIndicator(çizgi kalınlığı 2.4)
          · 10
          Flexible > Text((step = 2 ise 'Gönderiliyor…', değilse 'Benzer kayıt aranıyor…'), en çok satır 1, taşma ellipsis)
      değilse:
        Text((step = 2 ise 'Bildirimi Gönder', değilse 'Devam Et'))
  heading(title, subtitle):
    Column(çapraz start):
      Text(title, 21/w800 ink)
      · 4
      Text(subtitle, muted satır 1.35)
  buildPhotoStep:
    Column(çapraz stretch):
      previous varsa:
        Panel > Row:
          TintedIcon(history_rounded)
          · 12
          Expanded > Column(çapraz start):
            Text('Önceki çözülmüş bildirim', 12/w800 teal)
            · 2
            Text(previous.title, w700 ink)
            Text(previous.address, 12.5 muted)
        · 18
      heading('Fotoğraf ve Konum', 'Sorunun fotoğrafını ekleyin ve konumu kontrol edin.')
      · 16
      PhotoPicker(photo, meşgul photoBusy, onCamera → PhotoService.hasCamera ise addPhoto(camera), değilse yok, onGallery → addPhoto(gallery), onReplace → addPhoto)
      · 12
      LocationPanel(point, locating, failure locationFailure, address addressController, onRetry → locate, onChoose → chooseOnMap)
      · 12
      TextField(en az satır 2, en çok satır 4, en çok harf 250, etiket 'Not (isteğe bağlı)', örnek yazı 'Sorunu kısaca anlatın', yardım 'Bildirimler haritada herkese açıktır; ad, telefon gibi kişisel bilgi yazmayın.', helperMaxLines 2, alignLabelWithHint true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder)
  buildCategoryStep:
    Column(çapraz start):
      heading('Sorun Kategorisini Seçin', 'Bildiriminiz seçtiğiniz kategoriye göre ilgili birime iletilir.')
      · 16
      buildCategories
  buildCategories:
    categoriesError var (message) ise:
      ErrorRetryView(ileti message, onRetry → loadCategories)
    categories yoksa:
      Center > LoadingView(ileti 'Kategoriler yükleniyor…')
    GridView.builder(shrinkWrap true, itemCount categories sayısı):
      physics: NeverScrollableScrollPhysics
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount 2, mainAxisSpacing 12, crossAxisSpacing 12, mainAxisExtent 136)
      her öğe:
        category = categories (index. sıradaki)
        CategoryTile(yazı category.name, simge reportCategoryIcon(category.id), example category.description, seçili aynı category.id, dokununca → category: category)
  buildSummaryStep:
    Column(çapraz stretch):
      heading('Bildirimi Onaylayın', 'Göndermeden önce bilgileri kontrol edin.')
      · 16
      Panel(dolgu 12) > Column(çapraz stretch):
        ClipRRect(yarıçap 16) > Image.memory(photo, boy 170, en sonsuz, sığdırma cover)
        · 6
        InfoRow(simge category_outlined, yazı 'Kategori', değer categoryName)
        InfoRow(simge location_on_outlined, yazı 'Konum', değer address)
        previous varsa:
          InfoRow(simge history_rounded, yazı 'Önceki bildirim', değer previous.title)
        InfoRow(simge notes_rounded, yazı 'Not', değer (noteController yazısı (kırpılmış) boşsa 'Not eklenmedi', değilse noteController yazısı (kırpılmış)))
      · 14
      Row(çapraz start):
        Icon(info_outline_rounded, 18, renk muted)
        · 8
        Expanded > Text('Bildiriminiz ilgili birime iletilir ve adınız gösterilmeden haritada yer alır. Durumunu İşlemlerim ekranından takip edebilirsiniz.', 12.5 muted)
SimilarReportDialog(report, own, canSupport):
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24):
    simge: Container(dolgu 12, renk 0xFFFBF0DA, biçim circle) > Icon(campaign_outlined, renk 0xFFB07A00, 30)
    başlık: Text('Yakınınızda benzer bildirim var', yazı hizası center, 19/w800 ink)
    içerik: SingleChildScrollView > Column(ana boyut min):
      Text((own ise 'Bu sorunu daha önce bildirmiş olabilirsiniz. Durumunu İşlemlerim ekranından takip edebilirsiniz.', değilse (canSupport ise 'Aynı sorun daha önce bildirilmiş olabilir. Mevcut bildirimi desteklemek çözümü hızlandırır.', değilse 'Aynı sorun daha önce bildirilmiş olabilir. Durumunu haritadan takip edebilirsiniz.')), yazı hizası center, muted satır 1.35)
      · 16
      Container(dolgu 12, renk background, yarıçap 16) > Row:
        TintedIcon(reportCategoryIcon(report.categoryId))
        · 12
        Expanded > Column(çapraz start):
          Text(report.title, w700 ink)
          Text(report.address, 12 muted)
          · 6
          Row:
            ReportStatusChip(report.statusLabel(own))
            · 8
            Flexible > Text('{report.supportCount} kişi destekliyor', 11.5 muted)
      · 18
      SizedBox(en sonsuz, boy 48) > FilledButton(stil zemin teal, biçim StadiumBorder, basınca → kapanır (sonuç support)) > Text((canSupport ise 'Mevcut Bildirimi Destekle', değilse 'Vazgeç'))
      · 4
      TextButton(basınca → kapanır (sonuç createNew)) > Text('Yine de Yeni Bildirim Oluştur')
ReportSentDialog:
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24, actionsAlignment center, actionsOverflowDirection VerticalDirection.up):
    simge: Container(dolgu 12, renk reportStatusColor('Çözüldü') %14, biçim circle) > Icon(check_rounded, renk reportStatusColor('Çözüldü'), 32)
    başlık: Text('Bildiriminiz alındı', yazı hizası center, 20/w800 ink)
    içerik: Text('Bildiriminiz ilgili birime iletildi. Durumunu İşlemlerim ekranından takip edebilirsiniz.', yazı hizası center, muted satır 1.35)
    düğmeler: 
      TextButton(basınca → kapanır (sonuç false)) > Text('Tamam')
      FilledButton(stil zemin teal, basınca → kapanır (sonuç true)) > Text('İşlemlerime Git')
ProgressIndicator(step, isFollowUp (varsayılan false)):
  labels = isFollowUp ise ['Fotoğraf & Konum', 'Onay'], değilse ['Fotoğraf & Konum', 'Kategori', 'Onay']
  activeStep = isFollowUp ve step = 2 ise 1, değilse step
  Column:
    Row:
      i, 0 ile labels sayısı arasında (labels sayısı hariç), her değer için:
        i > 0 ise:
          Expanded > Container(boy 3, dış boşluk yatay 6, renk (i ≤ activeStep ise teal, değilse cardBorder), yarıçap 2)
        CircleAvatar(yarıçap 12, zemin (i ≤ activeStep ise teal, değilse cardBorder)):
          i < activeStep ise:
            Icon(check, renk white, 15)
          değilse:
            Text('{i + 1}', 12/w800 (i = activeStep ise white, değilse muted))
    · 8
    Row(çapraz start):
      i, 0 ile labels sayısı arasında (labels sayısı hariç), her değer için:
        Expanded > Text(labels (i. sıradaki), yazı hizası (i = 0 ise left, değilse (i < labels sayısı - 1 ise center, değilse right)), 11.5/(i = activeStep ise w800, değilse w500) (i ≤ activeStep ise ink, değilse muted))
PhotoPicker(photo, busy, onCamera, onGallery, onReplace):
  photo varsa:
    Stack:
      ClipRRect(yarıçap 20) > Image.memory(photo, boy 210, en sonsuz, sığdırma cover, semanticLabel 'Eklediğiniz fotoğraf')
      Positioned(sol 12, üst 12) > Container(dolgu yatay 10 dikey 5, renk reportStatusColor('Çözüldü'), yarıçap 20) > Row(ana boyut min):
        Icon(check_rounded, renk white, 15)
        · 4
        Text('Fotoğraf eklendi', 12/w700 white)
      Positioned(sağ 12, alt 12) > FilledButton.tonalIcon(simge refresh_rounded 18, yazı (busy ise 'Hazırlanıyor…', değilse 'Değiştir'), basınca → busy ise yok, değilse onReplace)
  Container(sınır minHeight 210, dolgu 14, renk card, yarıçap 20, kenar 1.5px cardBorder) > Column(ana center):
    Container(dolgu 14, renk softTint, biçim circle) > Icon(photo_camera_outlined, renk teal, 30)
    · 10
    Text('Sorunun fotoğrafını ekleyin', w800 ink)
    · 2
    Text('Sorun net görünecek şekilde çekin.', 12.5 muted)
    · 14
    busy ise:
      SizedBox(boy 44) > Row(ana center):
        SizedBox.square(dimension 18) > CircularProgressIndicator(çizgi kalınlığı 2.4)
        · 10
        Text('Fotoğraf hazırlanıyor…', 13 muted)
    değilse:
      Row:
        onCamera varsa:
          Expanded > FilledButton.icon(stil zemin teal, en az 0×44, dolgu yatay 8, simge photo_camera_rounded 18, basınca → onCamera):
            yazı: FittedBox > Text('Fotoğraf Çek')
          · 10
        Expanded > FilledButton.tonalIcon(stil en az 0×44, dolgu yatay 8, simge photo_library_outlined 18, basınca → onGallery):
          yazı: FittedBox > Text('Galeriden Seç')
LocationPanel(point, locating, failure, address, onRetry, onChoose):
  Panel(dolgu 12) > Column(çapraz stretch):
    Row:
      TintedIcon(location_on_outlined)
      · 12
      Expanded > Text((point varsa 'Sorunun yeri', değilse (locating ise 'Konumunuz alınıyor…', değilse 'Konum seçilmedi')), w700 ink)
      point varsa:
        TextButton(basınca → onChoose) > Text('Düzelt')
      değilse:
        locating ise:
          Padding(dolgu sağ 10) > SizedBox.square(dimension 18) > CircularProgressIndicator(çizgi kalınlığı 2.4)
    point varsa:
      · 10
      MapPreview(point, boy 130)
      · 10
      TextField(anahtar 'report-address', en az satır 1, en çok satır 2, en çok harf 160, textCapitalization words, etiket 'Adres', örnek yazı 'Mahalle, sokak ya da yakındaki bir yer', counterText '', isDense true, dolgu rengi background, kenar kenarlık yarıçap 14, enabledBorder kenarlık yarıçap 14 1px cardBorder)
    değilse:
      locating değilse:
        failure varsa:
          · 8
          Text(failure.message, 12.5 muted satır 1.35)
        · 10
        Row:
          Expanded > OutlinedButton(stil ön renk teal, dolgu yatay 6, basınca → failure.needsSettings ise LocationService.openSettings, değilse onRetry) > FittedBox > Text((failure.needsSettings ise 'Ayarları Aç', değilse 'Konumumu Kullan'))
          · 10
          Expanded > FilledButton(stil zemin teal, dolgu yatay 6, basınca → onChoose) > FittedBox > Text('Haritadan Seç')
CategoryTile(label, icon, example, selected, onTap):
  Semantics(seçili selected, button true) > Material(renk (selected ise softTint, değilse card), biçim yarıçap 18 kenar (selected ise 2, değilse 1)px (selected ise teal, değilse cardBorder)) > InkWell(yarıçap 18, dokununca → onTap) > Padding(dolgu 14) > Stack:
    Column(çapraz start):
      Container(en 42, boy 42, renk (selected ise teal, değilse softTint), yarıçap 12) > Icon(icon, renk (selected ise white, değilse teal), 23)
      Spacer
      Text(label, en çok satır 1, taşma ellipsis, w800 ink)
      · 2
      Text(example, en çok satır 2, taşma ellipsis, 11.5 muted satır 1.25)
    selected ise:
      Positioned(sağ 0, üst 0) > Icon(check_circle, renk teal, 22)
Panel(child, padding (varsayılan 14)):
  Container(dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
TintedIcon(icon):
  Container(en 40, boy 40, renk softTint, yarıçap 12) > Icon(icon, renk teal, 22)
InfoRow(icon, label, value):
  Padding(dolgu üst 12) > Row(çapraz start):
    TintedIcon(icon)
    · 12
    Expanded > Column(çapraz start):
      Text(label, 12 muted)
      · 1
      Text(value, w700 ink)
```
