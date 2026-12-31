# Cenaze Hizmetleri – Yerleşim ve Ölçüler

Küme: [14-funeral-services.md](../modules/14-funeral-services.md)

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

## P-14.2 · `lib/screens/funeral/funeral_services.dart`

```text
FuneralServicesScreen:
  Scaffold(zemin background):
    appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      title: Text('Cenaze Hizmetleri', w800 ink)
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24):
        FuneralHotlineCard
        · 14
        Text('Vefatı eşe dosta duyurun; cenaze namazı, defin ve mezar yeri bilgilerine buradan ulaşın.', muted satır 1.4)
        · 16
        ServiceCard(icon volunteer_activism_outlined, title 'Vefat Bildir', subtitle 'Yakınınızın cenaze duyurusunu ve cenaze programını yayımlayın.', badge SessionStore.instance.isGuest ? 'Giriş gerekir' : yok, onTap → requireSignIn(context, reason: SignInReason.funeral, permission: Permission.createRequests, action: () => _push(context, DeathNoticeFormScreen())))
        ServiceCard(icon feed_outlined, title noticesTitle, subtitle 'Cenaze namazı vakitleri, defin yerleri ve taziye adresleri.', onTap → _push(context, DeathNoticesScreen()))
        ServiceCard(icon travel_explore, title 'Mezar Yeri Bul', subtitle 'Yakınınızın mezar yerini bulun, yol tarifi alın.', onTap → _push(context, GraveSearchScreen()))
        · 14
        SessionStore.instance.user?.id case final userId? ise:
          OwnNotices(ownerId userId):
            placeholder: _HowItWorks
        değilse:
          _HowItWorks
_HowItWorks:
  _steps = ['Vefatı bildirin; duyuru, yakınlarınız görsün diye hemen yayımlanır.', 'Namazın saati ve yeri henüz belli değilse, belli olunca bu ekrandan duyurunuzu açıp eklersiniz.', 'Cenaze günü ya da sonrasında aynı duyurudan mezar yerini haritada işaretlersiniz; Mezar Yeri Bul ekranında görünür.']
  AppPanel > Column(çapraz start):
    Text('Vefat bildirimi nasıl ilerler?', 15/w800 ink)
    · 12
    her var i = 0; i < _steps.length; i++ için:
      Padding(dolgu alt i == _steps.length - 1 ? 0 : 10) > Row(çapraz start):
        CircleAvatar(radius 11, zemin softTint) > Text('${i + 1}', 12/w800 funeralTeal)
        · 10
        Expanded > Text(_steps[i], 13 ink satır 1.35)
```

## P-14.2 · `lib/screens/funeral/funeral_widgets.dart`

```text
funeralTeal = primaryDark
FuneralOutlinedButton(icon, label, onPressed, color = funeralTeal):
  OutlinedButton.icon(stil ön renk color, kenar 1px cardBorder, en az 0×44, biçim StadiumBorder, icon icon 18, onPressed → onPressed):
    label: FittedBox > Text(label)
FuneralHotlineCard:
  Container(dolgu 16,12,12,12, renk funeralTeal, yarıçap 18) > Row:
    Expanded > Column(çapraz start):
      Text('Cenaze Hizmetleri Hattı', 14.5/w800 white)
      · 2
      Text('Nakil aracı, taziye çadırı, masa ve sandalye için arayın.', 12 0xDDFFFFFF satır 1.3)
    · 12
    FilledButton.icon(stil zemin white, ön renk funeralTeal, en az 0×44, dolgu yatay 16, biçim StadiumBorder, icon call 18, onPressed → callFuneralHotline(context)):
      label: Text(funeralHotline, 15/w800)
_panelPadding(editable):
  EdgeInsets.fromLTRB(14, editable ? 4 : 14, 14, 12)
FuneralPlanPanel(plan, onEdit, showMap = true):
  AppPanel(dolgu _panelPadding(editable onEdit != null)) > Column(çapraz start):
    FuneralPanelTitle('Cenaze Programı', action 'Düzenle', onAction → onEdit)
    · onEdit == null ? 6 : 0
    InfoRow(icon schedule_rounded, label 'Gün ve saat', value dateAndTime(plan.at))
    InfoRow(icon mosque_outlined, label 'Cenaze namazı', value plan.prayerText)
    InfoRow(icon landscape_outlined, label 'Defin yeri', value plan.cemetery.name)
    showMap ise:
      _PlaceMap(point plan.cemetery.location, action 'Mezarlığa Yol Tarifi')
GravePlacePanel(location, cemetery, onEdit):
  AppPanel(dolgu _panelPadding(editable onEdit != null)) > Column(çapraz start):
    FuneralPanelTitle('Mezar Yeri', action 'Düzelt', onAction → onEdit)
    · onEdit == null ? 6 : 0
    InfoRow(icon landscape_outlined, label 'Mezarlık', value cemetery.name)
    _PlaceMap(point location, action 'Mezara Yol Tarifi')
FuneralPanelTitle(text, action = '', onAction):
  Row:
    Expanded > Text(text, 15/w800 ink)
    onAction != null ise:
      TextButton.icon(stil ön renk funeralTeal, dolgu yatay 8, icon edit_outlined 17, label action, onPressed → onAction)
_PlaceMap(point, action):
  Padding(dolgu üst 10) > Column(çapraz stretch):
    MapPreview(point point, boy 140)
    · 10
    FuneralOutlinedButton(icon directions_outlined, label action, onPressed → openDirections(context, point))
```

## P-14.3 · `lib/screens/funeral/death_notice_form.dart`

```text
DeathNoticeFormScreen:
  _stepLabels = ['Bilgiler', 'Önizleme']
  _publish penceresi:
    _PublishedDialog(planKnown notice.plan != null)
  preview = _preview
  PopScope(canPop preview == null, onPopInvokedWithResult(didPop, result) → if (!didPop && !_sending) setState(() => _preview = null);) > Scaffold(zemin background):
    appBar: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      leading: IconButton(ipucu 'Geri', icon arrow_back_rounded, onPressed → Navigator.maybePop())
      title: Text('Vefat Bildir', 19/w800 ink)
    body: SafeArea(bottom false) > Align(hiza topCenter) > ConstrainedBox(constraints maxWidth 560) > Form(anahtar _formKey) > SingleChildScrollView(dolgu 20,8,20,20) > Column(çapraz stretch):
      _StepProgress(step preview == null ? 0 : 1, labels _stepLabels)
      · 22
      preview == null ise:
        …_detailsStep()
      değilse:
        …_previewStep(preview)
    bottomNavigationBar: SafeArea > Padding(dolgu 20,8,20,12) > SizedBox(boy 54) > FilledButton(stil zemin funeralTeal, biçim StadiumBorder, yazı 16/w700, onPressed → _sending ? null : preview == null ? _continue : () => _publish(preview)):
      _sending ise:
        SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.5)
      değilse:
        Text(preview == null ? 'Devam Et' : 'Duyuruyu Yayımla')
  _heading(title, subtitle):
    Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 21/w800 ink)
      · 4
      Text(subtitle, muted satır 1.35)
  _detailsStep():
    _heading('Vefat Eden Kişi', 'Başınız sağ olsun. Bilgiler, yakınlarınızın göreceği cenaze duyurusunda ' 'yer alır.')
    TextFormField(textCapitalization words, süs funeralInputDecoration('Vefat edenin adı soyadı *'), denetim() → _validName):
      inputFormatters: 
        LengthLimitingTextInputFormatter(80)
    · 22
    FuneralFieldLabel('Namazın saati ve yeri belli mi? *')
    Wrap(aralık 8, satır aralığı 8):
      her final (known, label) in [(true, 'Belli'), (false, 'Henüz değil')] için:
        AppChoiceChip(label label, selected _planKnown == known, onSelected → setState(() => _planKnown = known))
    FuneralFieldError(_showChoiceError && _planKnown == null ? 'Lütfen bir seçim yapın.' : yok)
    · 20
    _planKnown ?? false ise:
      FuneralPlanFields
      · 12
    _planKnown == false ise:
      _NoteRows([(update_rounded, 'Duyuru şimdi yayımlanır. Namazın saati ve yeri belli olunca duyurunuzu ' 'açıp programı siz eklersiniz.')])
      · 20
    CondolenceField
  _previewStep(notice):
    _heading('Duyurunuz böyle görünecek', 'Bilgileri kontrol edin; düzeltmek için geri dönebilirsiniz.')
    NoticeCard(notice, now DateTime.now(), preview true)
    · 14
    _NoteRows([(public_rounded, 'Duyuru hemen yayımlanır ve $noticesTitle ekranında herkese açık olur.'), (lock_outline_rounded, 'Adınız ve telefonunuz duyuruda görünmez.'), notice.plan == null ? (update_rounded, 'Program belli olunca duyuruya siz eklersiniz.') : (location_on_outlined, 'Defin sonrası mezar yerini haritada siz işaretlersiniz.')])
_NoteRows(rows):
  AppPanel(dolgu yatay 14 dikey 8) > Column:
    her final (icon, text) in rows için:
      Padding(dolgu dikey 6) > Row(çapraz start):
        Icon(icon, 20, renk funeralTeal)
        · 12
        Expanded > Text(text, 13 ink satır 1.35)
_StepProgress(step, labels):
  Column:
    Row:
      her var i = 0; i < labels.length; i++ için:
        i > 0 ise:
          Expanded > Container(boy 3, dış boşluk yatay 6, renk i <= step ? funeralTeal : cardBorder, yarıçap 2)
        CircleAvatar(radius 12, zemin i <= step ? funeralTeal : cardBorder):
          i < step ise:
            Icon(check, renk white, 15)
          değilse:
            Text('${i + 1}', 12/w800 i == step ? white : muted)
    · 8
    Row:
      her var i = 0; i < labels.length; i++ için:
        Expanded > Text(labels[i], textAlign i == 0 ? left : i < labels.length - 1 ? center : right, 11.5/i == step ? w800 : w500 i <= step ? ink : muted)
_PublishedDialog(planKnown):
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24, actionsAlignment center, actionsOverflowDirection VerticalDirection.up):
    icon: Container(dolgu 12, renk reportStatusColor('Çözüldü').withValues(alpha: .14), biçim circle) > Icon(check_rounded, renk reportStatusColor('Çözüldü'), 32)
    title: Text('Duyurunuz yayımlandı', textAlign center, 20/w800 ink)
    content: Text(planKnown ? 'Duyuruyu yakınlarınızla paylaşabilirsiniz. Defin sonrası Cenaze Hizmetleri ekranından duyurunuzu açıp mezar yerini haritada işaretleyin.' : 'Namazın saati ve yeri belli olunca Cenaze Hizmetleri ekranından duyurunuzu açıp programı ekleyin.', textAlign center, muted satır 1.35)
    actions: 
      TextButton(onPressed → Navigator.pop(context, false)) > Text('Tamam')
      FilledButton(stil zemin funeralTeal, onPressed → Navigator.pop(context, true)) > Text('Duyurumu Aç')
```

## P-14.3 · `lib/screens/funeral/funeral_plan_fields.dart`

```text
FuneralPlanFields(controller):
  ListenableBuilder:
    time = _plan.time
    cemeteries = _plan.cemeteries
    Column(çapraz start):
      FuneralFieldLabel('Cenaze namazı')
      IntrinsicHeight > Row(çapraz stretch):
        Expanded > FuneralPickerTile(anahtar 'plan-day', icon event_outlined, text _plan.day == null ? 'Gün seçin' : longDate(_plan.day!), filled _plan.day != null, onTap → _pickDay)
        · 10
        Expanded > FuneralPickerTile(anahtar 'plan-time', icon schedule_rounded, text time == null ? 'Saat seçin' : clockTime(DateTime(0, 1, 1, time.hour, time.minute)), filled time != null, onTap → _pickTime)
      _error(_plan.timeError)
      · 14
      Wrap(aralık 8, satır aralığı 8):
        her final prayer in funeralPrayers için:
          AppChoiceChip(label prayer, selected _plan.prayer == prayer, onSelected → _plan.prayer = prayer)
      _error(_plan.prayer == null ? 'Namaz vaktini seçin.' : null)
      · 16
      TextField(textCapitalization words, süs funeralInputDecoration('Cami *').copyWith(prefixIcon: Icon(mosque_outlined), errorText: _plan.showErrors ? _plan.mosqueError : null)):
        inputFormatters: 
          LengthLimitingTextInputFormatter(120)
      · 20
      FuneralFieldLabel('Defin yeri')
      _plan.loadError case final message? ise:
        ErrorBanner(message message, onRetry → _plan.loadCemeteries)
      değilse:
        cemeteries == null ise:
          LoadingView(message 'Mezarlıklar yükleniyor…')
        değilse:
          her final cemetery in cemeteries için:
            Padding(dolgu alt 8) > _CemeteryTile(cemetery cemetery, selected cemetery.id == _plan.cemeteryId, onTap → _plan.cemeteryId = cemetery.id)
          _error(_plan.cemeteryId == null ? 'Mezarlığı seçin.' : null)
  _error(message):
    FuneralFieldError(_plan.showErrors ? message : yok)
funeralInputDecoration(label, hint):
  InputDecoration(etiket label, örnek yazı hint, alignLabelWithHint true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder)
CondolenceField(controller):
  TextField(süs funeralInputDecoration('Taziye adresi (isteğe bağlı)', hint 'Mahalle, sokak ve bina no')):
    inputFormatters: 
      LengthLimitingTextInputFormatter(200)
FuneralFieldLabel(text):
  Padding(dolgu alt 8) > Text(text, 14/w700 ink)
FuneralFieldError(message):
  message == null ise:
    SizedBox.shrink
  değilse:
    Padding(dolgu üst 6) > Text(message!, 12 0xFFB3261E)
FuneralPickerTile(icon, text, filled, onTap):
  _TappableCard(onTap → onTap) > Row:
    Icon(icon, 20, renk primaryDark)
    · 10
    Expanded > Text(text, maxLines 2, overflow ellipsis, filled ? w700 : w500 filled ? ink : muted)
_CemeteryTile(cemetery, selected, onTap):
  Semantics(button true, selected selected) > _TappableCard(onTap → onTap) > Row:
    Icon(selected ? check_circle : radio_button_unchecked_rounded, renk selected ? primaryDark : fieldBorder)
    · 12
    Expanded > Column(çapraz start):
      Text(cemetery.name, w700 ink)
      cemetery.address.isNotEmpty ise:
        Text(cemetery.address, 12.5 muted)
_TappableCard(onTap, child):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(onTap → onTap) > Padding(dolgu 14) > child
```

## P-14.3 · `lib/screens/funeral/death_notice_plan.dart`

```text
DeathNoticePlanScreen(notice):
  Scaffold(zemin background, appBar screenAppBar(notice.plan == null ? 'Programı Ekle' : 'Programı Düzenle')):
    body: SafeArea(bottom false) > Align(hiza topCenter) > ConstrainedBox(constraints maxWidth 560) > SingleChildScrollView(dolgu 20,4,20,20) > Column(çapraz stretch):
      Text(notice.name, 21/w800 ink)
      · 4
      Text('Kaydettiğinizde cenaze duyurusu hemen yenilenir.', muted satır 1.35)
      · 18
      FuneralPlanFields
      · 12
      CondolenceField
    bottomNavigationBar: SafeArea > Padding(dolgu 20,8,20,12) > FilledButton(stil zemin funeralTeal, en az boy 54, biçim StadiumBorder, yazı 16/w700, onPressed → _saving ? null : _save):
      _saving ise:
        SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.5)
      değilse:
        Text('Kaydet')
```

## P-14.4 · `lib/screens/funeral/death_notices_screen.dart`

```text
DeathNoticesScreen(manage = false):
  Scaffold(zemin background, appBar screenAppBar(noticesTitle)):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24):
        TextField(onChanged(value) → setState(() => _query = value)):
          decoration: InputDecoration(örnek yazı 'İsim, cami veya mezarlık ara', isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
            prefixIcon: Icon(search_rounded)
        · 12
        Wrap(aralık 8, satır aralığı 8):
          her final filter in _DayFilter.values için:
            AppChoiceChip(label manage && filter == _DayFilter.past ? 'Geçmiş' : filter.label, selected _filter == filter, onSelected → setState(() => _filter = filter))
        · 14
        …_content()
        · 8
        Row(çapraz start):
          Icon(info_outline_rounded, 16, renk muted)
          · 6
          Expanded > Text(manage ? 'Kaldırılan duyuru geri getirilemez; varsa mezar yeri kaydı da silinir. Duyuruyu yayımlayana bildirim gitmez.' : 'Duyuruları vefat edenlerin yakınları yayımlar; program değişirse duyuru da yenilenir.', 12 muted)
  _content():
    all = _notices.value
    all == null ise:
      _notices.error case final message? ise:
        ErrorRetryView(message message, onRetry → _notices.retry)
      değilse:
        LoadingView(message 'Duyurular yükleniyor…')
    now = DateTime.now()
    visible = _visible(all, now)
    _notices.error case final message? ise:
      ErrorBanner(message message, onRetry → _notices.retry)
    all.isEmpty ise:
      EmptyStateView(icon feed_outlined, title 'Yayında cenaze duyurusu yok', message manage ? 'Son bir yıla ve önümüzdeki günlere ait duyuru bulunmuyor.' : 'Son bir haftaya ve önümüzdeki günlere ait duyuru bulunmuyor.')
    değilse:
      visible.isEmpty ise:
        EmptyStateView(icon feed_outlined, title 'Duyuru bulunamadı', message 'Seçtiğiniz tarihte veya aramanıza uygun cenaze duyurusu yok.')
      değilse:
        her final notice in visible için:
          NoticeCard(notice, now now, manage manage, onRemove → _removing == null ? () => _remove(notice) : null, onUpdate → notice.ownerId == SessionStore.instance.user?.id ? () => Navigator.push(sayfa(DeathNoticeDetailScreen(noticeId: notice.id, initial: notice))) : null)
```

## P-14.4 · `lib/screens/funeral/death_notice_detail.dart`

```text
DeathNoticeDetailScreen(noticeId, initial):
  ListenableBuilder:
    waiting = _live.loading || _live.error != null
    notice = _live.value ?? (waiting ? initial : null)
    Scaffold(zemin background, appBar screenAppBar(_isMine(notice) ? 'Vefat Bildirimi' : 'Cenaze Duyurusu'), bottomNavigationBar notice == null ? yok : _actions(notice)):
      body: SafeArea(bottom false) > Center > ConstrainedBox(constraints maxWidth 600):
        notice == null ise:
          SingleChildScrollView > _placeholder()
        değilse:
          _content(notice)
  _placeholder():
    _live.loading ise:
      LoadingView(message 'Duyuru yükleniyor…')
    _live.error case final message? ise:
      ErrorRetryView(message message, onRetry → _live.retry)
    EmptyStateView(icon search_off_rounded, title 'Bildirim bulunamadı', message 'Bu duyuru kaldırılmış olabilir.')
  _actions(notice):
    mine = _isMine(notice)
    plan = notice.plan
    next = !mine ? yok : plan == null ? (event_available_outlined, 'Programı Ekle', () => _editPlan(notice)) : notice.graveLocation == null && notice.canSaveGrave(DateTime.now()) ? (add_location_alt_outlined, 'Mezar Yerini Kaydet', () => _guarded(() => _markGrave(notice, plan.cemetery))) : yok
    DecoratedBox(renk card, kenar Border(top: 1px cardBorder)) > SafeArea(top false) > Padding(dolgu 20,12,20,12) > Column(mainAxisSize min):
      mine && plan != null && notice.graveLocation == null && next == null ise:
        Padding(dolgu alt 10) > Row:
          Icon(lock_clock_outlined, 18, renk funeralTeal)
          · 8
          Expanded > Text('Mezar yerini işaretleme ${longDate(plan.at)} günü burada açılır.', 13 ink satır 1.3)
      Row:
        next case (final icon, final label, final onPressed) ise:
          Expanded(flex 3) > FilledButton.icon(stil zemin funeralTeal, en az 0×48, biçim StadiumBorder, dolgu yatay 8, icon icon 19, onPressed → _busy ? null : onPressed):
            label: FittedBox > Text(label)
          · 10
        Expanded(flex 2) > Builder:
          OutlinedButton.icon(stil ön renk funeralTeal, kenar 1px funeralTeal, en az 0×48, biçim StadiumBorder, icon share_outlined 19, onPressed → shareNotice(context, notice)):
            label: FittedBox > Text(next == null ? 'Duyuruyu Paylaş' : 'Paylaş')
  _content(notice):
    mine = _isMine(notice)
    plan = notice.plan
    grave = notice.graveLocation
    ListView(dolgu 20,4,20,24):
      _live.error case final message? ise:
        ErrorBanner(message message, onRetry → _live.retry)
      Align(hiza centerLeft) > ReportStatusChip(notice.stage.label)
      · 8
      Text(notice.name, 23/w800 ink satır 1.15)
      · 4
      Text(mine ? 'Duyuru, $noticesTitle ekranında herkese açık.' : 'Bu duyuruyu vefat edenin yakınları yayımladı.', muted)
      · 16
      plan != null && grave != null ise:
        GravePlacePanel(location grave, cemetery plan.cemetery, onEdit → _busy || !mine ? null : () => _guarded(() => _markGrave(notice, plan.cemetery)))
        · 12
      plan != null ise:
        FuneralPlanPanel(plan plan, showMap grave == null, onEdit → mine && grave == null ? () => _editPlan(notice) : null)
      değilse:
        AppPanel > Column(çapraz start):
          FuneralPanelTitle('Cenaze Programı')
          · 6
          Text(mine ? 'Henüz belli değil. Namazın saati ve yeri kesinleşince ekleyin; duyurunuz hemen yenilenir.' : 'Henüz belli değil. Belli olunca burada yazacak.', muted satır 1.4)
      notice.condolence.isNotEmpty ise:
        · 12
        AppPanel(dolgu 14,8,14,8) > InfoRow(icon home_outlined, label 'Taziye adresi', value notice.condolence)
      mine ise:
        …_ownerSection(notice)
  _ownerSection(notice):
    plan = notice.plan
    grave = notice.graveLocation
    · 24
    Text('Süreç Takibi', 18/w800 ink)
    · 14
    AppPanel(dolgu 14,16,14,2) > Column:
      _TimelineStep(title 'Duyuru Yayımlandı', subtitle dateAndTime(notice.createdAt), done true, lineDone plan != null, last false)
      _TimelineStep(title 'Cenaze Programı', subtitle plan == null ? 'Belli olunca siz ekleyeceksiniz.' : dateAndTime(plan.at), done plan != null, lineDone grave != null, last false)
      _TimelineStep(title 'Mezar Yeri', subtitle grave != null ? 'Haritada işaretlendi, Mezar Yeri Bul ekranında aranabilir.' : plan == null ? 'Program eklendikten sonra, cenaze günü işaretlersiniz.' : 'Cenaze gününden itibaren haritada siz işaretlersiniz.', done grave != null, lineDone false, last true)
    · 12
    Center > TextButton.icon(stil ön renk noticeRemoveColor, icon delete_outline_rounded 19, label 'Duyuruyu Kaldır', onPressed → _busy ? null : () => _guarded(() => _remove(notice)))
_TimelineStep(title, subtitle, done, lineDone, last):
  IntrinsicHeight > Row(çapraz start):
    SizedBox(en 26) > Column:
      CircleAvatar(radius 12, zemin done ? funeralTeal : cardBorder) > Icon(done ? check : circle, renk white, done ? 15 : 8)
      !last ise:
        Expanded > Container(en 2, dış boşluk dikey 3, renk lineDone ? funeralTeal : cardBorder)
    · 12
    Expanded > Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 14.5/w800 done ? ink : muted)
      · 2
      Text(subtitle, 12.5 muted)
```

## P-14.4 · `lib/screens/funeral/notice_card.dart`

```text
noticesTitle = 'Cenaze Duyuruları'
confirmNoticeRemoval penceresi:
  AlertDialog(zemin card, surfaceTintColor transparent, title 'Duyuru kaldırılsın mı?', content notice.graveLocation == null ? '${notice.name} için yayımlanan duyuru herkesten kalkar. Bu işlem geri alınamaz.' : '${notice.name} için yayımlanan duyuru ve mezar yeri kaydı silinir. Bu işlem geri alınamaz.'):
    actions: 
      TextButton(onPressed → Navigator.pop(context, false)) > Text('Vazgeç')
      FilledButton(stil zemin noticeRemoveColor, onPressed → Navigator.pop(context, true)) > Text('Kaldır')
noticeRemoveColor = 0xFFB3261E
NoticeCard(notice, now, preview = false, manage = false, onRemove, onUpdate):
  plan = notice.plan
  final (reportedAt, grave) = switch (notice) {DeathNotice(: final createdAt, : final graveLocation) => (createdAt, graveLocation), _ => (now, null)};
  AppPanel(dış boşluk alt preview ? 0 : 12) > Column(çapraz start):
    Row(çapraz start):
      Expanded > Column(çapraz start):
        plan == null ise:
          Padding(dolgu alt 6) > _Badge('Program bekleniyor', renk 0xFFB07A00)
        Text(notice.name, 18/w800 ink)
        · 2
        Text(plan == null ? '${longDate(reportedAt)} günü bildirildi' : dateAndTime(plan.at), muted)
      plan != null ise:
        · 8
        _Badge(nearDay(plan.at, now), renk funeralTeal)
    Divider(boy 24, renk cardBorder)
    plan == null ise:
      Text('Cenaze programı henüz belli değil. Belli olunca bu duyuruda yazacak.', ink satır 1.4)
    değilse:
      InfoRow(icon mosque_outlined, label 'Cenaze namazı', value plan.prayerText)
      InfoRow(icon landscape_outlined, label 'Defin yeri', value plan.cemetery.name)
    notice.condolence.isNotEmpty ise:
      InfoRow(icon home_outlined, label 'Taziye', value notice.condolence)
    grave != null ise:
      InfoRow(icon location_on_outlined, label 'Mezar yeri', value 'Haritada işaretlendi')
    manage ise:
      · 12
      SizedBox(en double.infinity) > FuneralOutlinedButton(icon delete_outline_rounded, label 'Duyuruyu Kaldır', renk noticeRemoveColor, onPressed → onRemove)
    değilse:
      !preview ise:
        · 12
        onUpdate != null ise:
          SizedBox(en double.infinity) > FilledButton.icon(stil zemin funeralTeal, en az 0×44, biçim StadiumBorder, icon edit_outlined 18, label 'Güncelle', onPressed → onUpdate)
          · 8
        Row:
          plan != null ise:
            Expanded > FuneralOutlinedButton(icon directions_outlined, label grave == null ? 'Yol Tarifi' : 'Mezara Yol Tarifi', onPressed → openDirections(context, grave ?? plan.cemetery.location))
            · 8
          Expanded > Builder:
            FuneralOutlinedButton(icon share_outlined, label 'Paylaş', onPressed → shareNotice(context, notice))
_Badge(text, color):
  Container(dolgu yatay 9 dikey 4, renk color.withValues(alpha: .12), yarıçap 20) > Text(text, 11.5/w700 color)
```

## P-14.4 · `lib/screens/funeral/own_notices.dart`

```text
OwnNotices(ownerId, placeholder):
  _shown = 3
  ListenableBuilder:
    error = _notices.error
    error != null ise:
      ErrorBanner(message error, onRetry → _notices.retry)
    all = _notices.value
    all == null ise:
      SizedBox.shrink
    all.isEmpty ise:
      placeholder
    now = DateTime.now()
    ordered =
      her final done in [false, true] için:
        her final notice in all için:
          (notice.graveLocation != null) == done ise:
            notice
    Column(çapraz stretch):
      Row:
        Expanded > Text('Bildirdiğim Vefatlar', 18/w800 ink)
        all.length > _shown ise:
          TextButton(stil ön renk funeralTeal, onPressed → _push(MyRequestsScreen(initialTab: 1))) > Text('Tümü (${all.length})')
      · 10
      her final notice in ordered.take(_shown) için:
        ServiceCard(icon edit_calendar_outlined, title notice.name, subtitle _nextStep(notice, now), onTap → _push(DeathNoticeDetailScreen(noticeId: notice.id, initial: notice))):
          status: ReportStatusChip(notice.stage.label)
```

## P-14.5 · `lib/screens/funeral/grave_search_screen.dart`

```text
GraveSearchScreen:
  _typingPause = 400 ms
  Scaffold(zemin background, appBar screenAppBar('Mezar Yeri Bul')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 600) > ListView(dolgu 20,4,20,24):
      TextField(textCapitalization words, onChanged → _onQueryChanged, onSubmitted → if (_searching) _search();):
        decoration: InputDecoration(örnek yazı 'Ad soyad ile arayın', isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          prefixIcon: Icon(search_rounded)
      _cemeteries.isNotEmpty ise:
        · 12
        Wrap(aralık 8, satır aralığı 8):
          AppChoiceChip(label 'Tümü', selected _cemeteryId == null, onSelected → _selectCemetery(null))
          her final cemetery in _cemeteries için:
            AppChoiceChip(label cemetery.name, selected _cemeteryId == cemetery.id, onSelected → _selectCemetery(cemetery.id))
      · 14
      …_content()
  _content():
    !_searching ise:
      EmptyStateView(icon travel_explore, title 'Aradığınız kişinin adını yazın', message 'Ad ve soyadın ilk harflerini yazmanız yeterli. Mezarlık seçerek sonuçları daraltabilirsiniz.')
      _cemeteries.isNotEmpty ise:
        _CemeteryList(_cemeteries)
    _error case final message? ise:
      ErrorRetryView(message message, onRetry → _search)
    results = _results
    results == null ise:
      LoadingView(message 'Kayıtlar aranıyor…')
    results.isEmpty ise:
      EmptyStateView(icon search_off_rounded, title 'Kayıt bulunamadı', message 'Yazımı kontrol edin ya da bilgi almak için Cenaze Hizmetleri Hattı’nı arayın.'):
        action: TextButton.icon(icon call_outlined 18, label 'Hattı Ara', onPressed → callFuneralHotline(context))
    many = results.length >= CemeteryRepository.resultLimit
    Padding(dolgu alt 10) > Text(many ? 'İlk ${results.length} kayıt gösteriliyor; soyadı da yazarak daraltın.' : '${results.length} kayıt bulundu', 13/w600 muted)
    her final grave in results için:
      _GraveCard(grave grave, showMap results.length == 1)
_CemeteryList(cemeteries):
  AppPanel(dolgu 14,14,8,8) > Column(çapraz start):
    Text('Mezarlıklar', 15/w800 ink)
    · 4
    her final cemetery in cemeteries için:
      Row:
        Icon(location_on_outlined, 20, renk funeralTeal)
        · 10
        Expanded > Column(çapraz start):
          Text(cemetery.name, w700 ink)
          cemetery.address.isNotEmpty ise:
            Text(cemetery.address, 12.5 muted)
        IconButton(ipucu '${cemetery.name} için yol tarifi', icon directions_outlined funeralTeal, onPressed → openDirections(context, cemetery.location))
_GraveCard(grave, showMap):
  grave = grave
  AppPanel(dış boşluk alt 12) > Column(çapraz start):
    Text(grave.name, 17/w800 ink)
    · 2
    Text('Defin tarihi: ${fullDate(grave.burialDate)}', 13 muted)
    · 12
    Row:
      Icon(location_on_outlined, 18, renk funeralTeal)
      · 6
      Expanded > Text(grave.cemetery, w700 ink)
    _mapOpen ise:
      · 12
      MapPreview(point grave.location, boy 160)
    · 12
    Row:
      Expanded > FuneralOutlinedButton(icon _mapOpen ? map : map_outlined, label _mapOpen ? 'Haritayı Gizle' : 'Haritada Göster', onPressed → setState(() => _mapOpen = !_mapOpen))
      · 8
      Expanded > FuneralOutlinedButton(icon directions_outlined, label 'Yol Tarifi', onPressed → openDirections(context, grave.location))
```
