# Arıza Bildirimi – Yerleşim ve Ölçüler

Küme: [09-infrastructure-report.md](../modules/09-infrastructure-report.md)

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

## P-9.1 · `lib/widgets/photo_source_sheet.dart`

```text
_removeColor = 0xFFB3261E
pickPhotoWithSheet alt penceresi (showDragHandle true, zemin card):
  SafeArea > Column(mainAxisSize min):
    her final choice in [if (service.hasCamera) _PhotoChoice.camera, _PhotoChoice.gallery, if (onRemove != null) _PhotoChoice.remove] için:
      ListTile(onTap → Navigator.pop(choice)):
        leading: Icon(choice.icon, renk choice == _PhotoChoice.remove ? _removeColor : primaryDark)
        title: Text(choice.label, w700 choice == _PhotoChoice.remove ? _removeColor : ink)
    · 8
```

## P-9.3 · `lib/screens/citizen/location_picker_screen.dart`

```text
LocationPickerScreen(initial, title = 'Konumu Seçin', hint = 'İğneyi sorunun olduğu yere getirin.', action = 'Bu Konumu Kullan', zoom = 17, showAddress = true, check):
  Scaffold(zemin background, appBar screenAppBar(title)):
    body: Column:
      Expanded > Stack:
        Positioned.fill > CityMap(center _point, zoom zoom, onMoved → _moved)
        Center > IgnorePointer > Padding(dolgu alt 44) > SizedBox(en 48, boy 44) > MapPin(renk 0xFFC44843, size: 42)
        Positioned(right 12, bottom 12) > MapRoundButton(icon my_location_rounded, ipucu 'Konumuma git', busy _locating, onPressed → _goToUser)
      SafeArea(top false) > Padding(dolgu 20,14,20,12) > Column(çapraz stretch):
        Row:
          TintedIcon(location_on_outlined, size: 40)
          · 12
          Expanded > Text(_problem ?? (_searching ? 'Adres aranıyor…' : _address ?? hint), w700 _problem == null ? ink : 0xFFB3261E satır 1.3)
        · 14
        FilledButton(stil zemin primaryDark, en az boy 52, biçim StadiumBorder, onPressed → _confirm) > Text(action)
```

## P-9.4 · `lib/screens/citizen/infrastructure_report.dart`

```text
_teal = primaryDark
_similarDistanceMeters = 150.0
InfrastructureReportScreen(previous):
  _continueDespiteSimilar penceresi:
    _SimilarReportDialog(report report, own own, canSupport canSupport)
  _send penceresi:
    _ReportSentDialog
  PopScope(canPop _step == 0, onPopInvokedWithResult(didPop, result) → if (!didPop && _step > 0) {setState(() => _step = _isFollowUp ? 0 : _step - 1);}) > Scaffold(zemin background):
    appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      leading: IconButton(ipucu 'Geri', icon arrow_back_rounded, onPressed → _goBack)
      title: Text('Arıza Bildir', w800 ink)
      actions: 
        Container(dış boşluk sağ 16, dolgu yatay 11 dikey 6, renk softTint, yarıçap 20) > Text(_isFollowUp ? 'Adım ${_step == 0 ? 1 : 2} / 2' : 'Adım ${_step + 1} / 3', 12/w700 _teal)
    body: SafeArea(bottom false) > Center > ConstrainedBox(constraints maxWidth 560) > ListView(dolgu 20,8,20,20):
      _ProgressIndicator(step _step, isFollowUp _isFollowUp)
      · 22
      _step == 0 ise:
        _buildPhotoStep()
      _step == 1 ise:
        _buildCategoryStep()
      _step == 2 ise:
        _buildSummaryStep()
    bottomNavigationBar: SafeArea > Padding(dolgu 20,8,20,12) > SizedBox(boy 54) > FilledButton(stil zemin _teal, biçim StadiumBorder, yazı 16/w700, onPressed → _saved || _busy ? null : _continue):
      _busy ise:
        Row(mainAxisSize min):
          SizedBox.square(dimension 18) > CircularProgressIndicator(strokeWidth 2.4)
          · 10
          Flexible > Text(_step == 2 ? 'Gönderiliyor…' : 'Benzer kayıt aranıyor…', maxLines 1, overflow ellipsis)
      değilse:
        Text(_step == 2 ? 'Bildirimi Gönder' : 'Devam Et')
  _heading(title, subtitle):
    Column(çapraz start):
      Text(title, 21/w800 ink)
      · 4
      Text(subtitle, muted satır 1.35)
  _buildPhotoStep():
    Column(çapraz stretch):
      previous case final previous? ise:
        _Panel > Row:
          _TintedIcon(history_rounded)
          · 12
          Expanded > Column(çapraz start):
            Text('Önceki çözülmüş bildirim', 12/w800 _teal)
            · 2
            Text(previous.title, w700 ink)
            Text(previous.address, 12.5 muted)
        · 18
      _heading('Fotoğraf ve Konum', 'Sorunun fotoğrafını ekleyin ve konumu kontrol edin.')
      · 16
      _PhotoPicker(photo _photo, busy _photoBusy, onCamera → PhotoService.instance.hasCamera ? () => _addPhoto(PhotoSource.camera) : null, onGallery → _addPhoto(PhotoSource.gallery), onReplace → _addPhoto)
      · 12
      _LocationPanel(point _point, locating _locating, failure _locationFailure, address _addressController, onRetry → _locate, onChoose → _chooseOnMap)
      · 12
      TextField(minLines 2, maxLines 4, maxLength 250, etiket 'Not (isteğe bağlı)', örnek yazı 'Sorunu kısaca anlatın', yardım 'Bildirimler haritada herkese açıktır; ad, telefon gibi kişisel bilgi yazmayın.', helperMaxLines 2, alignLabelWithHint true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder)
  _buildCategoryStep():
    Column(çapraz start):
      _heading('Sorun Kategorisini Seçin', 'Bildiriminiz seçtiğiniz kategoriye göre ilgili birime iletilir.')
      · 16
      _buildCategories()
  _buildCategories():
    categories = _categories
    _categoriesError case final message? ise:
      ErrorRetryView(message message, onRetry → _loadCategories)
    categories == null ise:
      Center > LoadingView(message 'Kategoriler yükleniyor…')
    GridView.builder(shrinkWrap true, itemCount categories.length):
      physics: NeverScrollableScrollPhysics
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount 2, mainAxisSpacing 12, crossAxisSpacing 12, mainAxisExtent 136)
      itemBuilder:
        category = categories[index]
        _CategoryTile(label category.name, icon reportCategoryIcon(category.id), example category.description, selected _category?.id == category.id, onTap → setState(() => _category = category))
  _buildSummaryStep():
    Column(çapraz stretch):
      _heading('Bildirimi Onaylayın', 'Göndermeden önce bilgileri kontrol edin.')
      · 16
      _Panel(dolgu 12) > Column(çapraz stretch):
        ClipRRect(yarıçap 16) > Image.memory(_photo!, boy 170, en double.infinity, fit cover)
        · 6
        _InfoRow(icon category_outlined, label 'Kategori', value _categoryName)
        _InfoRow(icon location_on_outlined, label 'Konum', value _address)
        previous case final previous? ise:
          _InfoRow(icon history_rounded, label 'Önceki bildirim', value previous.title)
        _InfoRow(icon notes_rounded, label 'Not', value _noteController.text.trim().isEmpty ? 'Not eklenmedi' : _noteController.text.trim())
      · 14
      Row(çapraz start):
        Icon(info_outline_rounded, 18, renk muted)
        · 8
        Expanded > Text('Bildiriminiz ilgili birime iletilir ve adınız gösterilmeden haritada yer alır. Durumunu İşlemlerim ekranından takip edebilirsiniz.', 12.5 muted)
_SimilarReportDialog(report, own, canSupport):
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24):
    icon: Container(dolgu 12, renk 0xFFFBF0DA, biçim circle) > Icon(campaign_outlined, renk 0xFFB07A00, 30)
    title: Text('Yakınınızda benzer bildirim var', textAlign center, 19/w800 ink)
    content: SingleChildScrollView > Column(mainAxisSize min):
      Text(own ? 'Bu sorunu daha önce bildirmiş olabilirsiniz. Durumunu İşlemlerim ekranından takip edebilirsiniz.' : canSupport ? 'Aynı sorun daha önce bildirilmiş olabilir. Mevcut bildirimi desteklemek çözümü hızlandırır.' : 'Aynı sorun daha önce bildirilmiş olabilir. Durumunu haritadan takip edebilirsiniz.', textAlign center, muted satır 1.35)
      · 16
      Container(dolgu 12, renk background, yarıçap 16) > Row:
        _TintedIcon(reportCategoryIcon(report.categoryId))
        · 12
        Expanded > Column(çapraz start):
          Text(report.title, w700 ink)
          Text(report.address, 12 muted)
          · 6
          Row:
            ReportStatusChip(report.statusLabel(own: own))
            · 8
            Flexible > Text('${report.supportCount} kişi destekliyor', 11.5 muted)
      · 18
      SizedBox(en double.infinity, boy 48) > FilledButton(stil zemin _teal, biçim StadiumBorder, onPressed → Navigator.pop(context, _DuplicateChoice.support)) > Text(canSupport ? 'Mevcut Bildirimi Destekle' : 'Vazgeç')
      · 4
      TextButton(onPressed → Navigator.pop(context, _DuplicateChoice.createNew)) > Text('Yine de Yeni Bildirim Oluştur')
_ReportSentDialog:
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24, actionsAlignment center, actionsOverflowDirection VerticalDirection.up):
    icon: Container(dolgu 12, renk reportStatusColor('Çözüldü').withValues(alpha: .14), biçim circle) > Icon(check_rounded, renk reportStatusColor('Çözüldü'), 32)
    title: Text('Bildiriminiz alındı', textAlign center, 20/w800 ink)
    content: Text('Bildiriminiz ilgili birime iletildi. Durumunu İşlemlerim ekranından takip edebilirsiniz.', textAlign center, muted satır 1.35)
    actions: 
      TextButton(onPressed → Navigator.pop(context, false)) > Text('Tamam')
      FilledButton(stil zemin _teal, onPressed → Navigator.pop(context, true)) > Text('İşlemlerime Git')
_ProgressIndicator(step, isFollowUp = false):
  labels = isFollowUp ? ['Fotoğraf & Konum', 'Onay'] : ['Fotoğraf & Konum', 'Kategori', 'Onay']
  activeStep = isFollowUp && step == 2 ? 1 : step
  Column:
    Row:
      her var i = 0; i < labels.length; i++ için:
        i > 0 ise:
          Expanded > Container(boy 3, dış boşluk yatay 6, renk i <= activeStep ? _teal : cardBorder, yarıçap 2)
        CircleAvatar(radius 12, zemin i <= activeStep ? _teal : cardBorder):
          i < activeStep ise:
            Icon(check, renk white, 15)
          değilse:
            Text('${i + 1}', 12/w800 i == activeStep ? white : muted)
    · 8
    Row(çapraz start):
      her var i = 0; i < labels.length; i++ için:
        Expanded > Text(labels[i], textAlign i == 0 ? left : i < labels.length - 1 ? center : right, 11.5/i == activeStep ? w800 : w500 i <= activeStep ? ink : muted)
_PhotoPicker(photo, busy, onCamera, onGallery, onReplace):
  photo = this.photo
  photo != null ise:
    Stack:
      ClipRRect(yarıçap 20) > Image.memory(photo, boy 210, en double.infinity, fit cover, semanticLabel 'Eklediğiniz fotoğraf')
      Positioned(left 12, top 12) > Container(dolgu yatay 10 dikey 5, renk reportStatusColor('Çözüldü'), yarıçap 20) > Row(mainAxisSize min):
        Icon(check_rounded, renk white, 15)
        · 4
        Text('Fotoğraf eklendi', 12/w700 white)
      Positioned(right 12, bottom 12) > FilledButton.tonalIcon(icon refresh_rounded 18, label busy ? 'Hazırlanıyor…' : 'Değiştir', onPressed → busy ? null : onReplace)
  Container(constraints minHeight 210, dolgu 14, renk card, yarıçap 20, kenar 1.5px cardBorder) > Column(ana center):
    Container(dolgu 14, renk softTint, biçim circle) > Icon(photo_camera_outlined, renk _teal, 30)
    · 10
    Text('Sorunun fotoğrafını ekleyin', w800 ink)
    · 2
    Text('Sorun net görünecek şekilde çekin.', 12.5 muted)
    · 14
    busy ise:
      SizedBox(boy 44) > Row(ana center):
        SizedBox.square(dimension 18) > CircularProgressIndicator(strokeWidth 2.4)
        · 10
        Text('Fotoğraf hazırlanıyor…', 13 muted)
    değilse:
      Row:
        onCamera != null ise:
          Expanded > FilledButton.icon(stil zemin _teal, en az 0×44, dolgu yatay 8, icon photo_camera_rounded 18, onPressed → onCamera):
            label: FittedBox > Text('Fotoğraf Çek')
          · 10
        Expanded > FilledButton.tonalIcon(stil en az 0×44, dolgu yatay 8, icon photo_library_outlined 18, onPressed → onGallery):
          label: FittedBox > Text('Galeriden Seç')
_LocationPanel(point, locating, failure, address, onRetry, onChoose):
  point = this.point
  failure = this.failure
  _Panel(dolgu 12) > Column(çapraz stretch):
    Row:
      _TintedIcon(location_on_outlined)
      · 12
      Expanded > Text(point != null ? 'Sorunun yeri' : locating ? 'Konumunuz alınıyor…' : 'Konum seçilmedi', w700 ink)
      point != null ise:
        TextButton(onPressed → onChoose) > Text('Düzelt')
      değilse:
        locating ise:
          Padding(dolgu sağ 10) > SizedBox.square(dimension 18) > CircularProgressIndicator(strokeWidth 2.4)
    point != null ise:
      · 10
      MapPreview(point point, boy 130)
      · 10
      TextField(anahtar 'report-address', minLines 1, maxLines 2, maxLength 160, textCapitalization words, etiket 'Adres', örnek yazı 'Mahalle, sokak ya da yakındaki bir yer', counterText '', isDense true, fillColor background, kenar kenarlık yarıçap 14, enabledBorder kenarlık yarıçap 14 1px cardBorder)
    değilse:
      !locating ise:
        failure != null ise:
          · 8
          Text(failure.message, 12.5 muted satır 1.35)
        · 10
        Row:
          Expanded > OutlinedButton(stil ön renk _teal, dolgu yatay 6, onPressed → failure?.needsSettings ?? false ? LocationService.instance.openSettings : onRetry) > FittedBox > Text(failure?.needsSettings ?? false ? 'Ayarları Aç' : 'Konumumu Kullan')
          · 10
          Expanded > FilledButton(stil zemin _teal, dolgu yatay 6, onPressed → onChoose) > FittedBox > Text('Haritadan Seç')
_CategoryTile(label, icon, example, selected, onTap):
  Semantics(selected selected, button true) > Material(renk selected ? softTint : card, biçim yarıçap 18 kenar selected ? 2 : 1px selected ? _teal : cardBorder) > InkWell(yarıçap 18, onTap → onTap) > Padding(dolgu 14) > Stack:
    Column(çapraz start):
      Container(en 42, boy 42, renk selected ? _teal : softTint, yarıçap 12) > Icon(icon, renk selected ? white : _teal, 23)
      Spacer
      Text(label, maxLines 1, overflow ellipsis, w800 ink)
      · 2
      Text(example, maxLines 2, overflow ellipsis, 11.5 muted satır 1.25)
    selected ise:
      Positioned(right 0, top 0) > Icon(check_circle, renk _teal, 22)
_Panel(child, padding = 14):
  Container(dolgu padding, renk card, yarıçap 18, kenar 1px cardBorder) > child
_TintedIcon(icon):
  Container(en 40, boy 40, renk softTint, yarıçap 12) > Icon(icon, renk _teal, 22)
_InfoRow(icon, label, value):
  Padding(dolgu üst 12) > Row(çapraz start):
    _TintedIcon(icon)
    · 12
    Expanded > Column(çapraz start):
      Text(label, 12 muted)
      · 1
      Text(value, w700 ink)
```
