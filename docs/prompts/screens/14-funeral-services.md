# Cenaze Hizmetleri – Yerleşim ve Ölçüler

Küme: [14-funeral-services.md](../modules/14-funeral-services.md)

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

## P-14.2 · `lib/screens/funeral/funeral_services.dart`

```text
FuneralServicesScreen:
  Scaffold(zemin background):
    üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      başlık: Text('Cenaze Hizmetleri', w800 ink)
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24):
        FuneralHotlineCard
        · 14
        Text('Vefatı eşe dosta duyurun; cenaze namazı, defin ve mezar yeri bilgilerine buradan ulaşın.', muted satır 1.4)
        · 16
        ServiceCard(simge volunteer_activism_outlined, başlık 'Vefat Bildir', alt yazı 'Yakınınızın cenaze duyurusunu ve cenaze programını yayımlayın.', badge (SessionStore.isGuest ise 'Giriş gerekir', değilse yok), dokununca → requireSignIn(reason funeral, permission createRequests, action push(DeathNoticeFormScreen)))
        ServiceCard(simge feed_outlined, başlık noticesTitle, alt yazı 'Cenaze namazı vakitleri, defin yerleri ve taziye adresleri.', dokununca → push(DeathNoticesScreen))
        ServiceCard(simge travel_explore, başlık 'Mezar Yeri Bul', alt yazı 'Yakınınızın mezar yerini bulun, yol tarifi alın.', dokununca → push(GraveSearchScreen))
        · 14
        SessionStore.user.id var (userId) ise:
          OwnNotices(ownerId userId):
            placeholder: HowItWorks
        değilse:
          HowItWorks
HowItWorks:
  steps = ['Vefatı bildirin; duyuru, yakınlarınız görsün diye hemen yayımlanır.', 'Namazın saati ve yeri henüz belli değilse, belli olunca bu ekrandan duyurunuzu açıp eklersiniz.', 'Cenaze günü ya da sonrasında aynı duyurudan mezar yerini haritada işaretlersiniz; Mezar Yeri Bul ekranında görünür.']
  AppPanel > Column(çapraz start):
    Text('Vefat bildirimi nasıl ilerler?', 15/w800 ink)
    · 12
    i, 0 ile steps sayısı arasında (steps sayısı hariç), her değer için:
      Padding(dolgu alt (i = steps sayısı - 1 ise 0, değilse 10)) > Row(çapraz start):
        CircleAvatar(yarıçap 11, zemin softTint) > Text('{i + 1}', 12/w800 funeralTeal)
        · 10
        Expanded > Text(steps (i. sıradaki), 13 ink satır 1.35)
```

## P-14.2 · `lib/screens/funeral/funeral_widgets.dart`

```text
funeralTeal = primaryDark
FuneralOutlinedButton(icon, label, onPressed, color (varsayılan funeralTeal)):
  OutlinedButton.icon(stil ön renk color, kenar 1px cardBorder, en az 0×44, biçim StadiumBorder, simge icon 18, basınca → onPressed):
    yazı: FittedBox > Text(label)
FuneralHotlineCard:
  Container(dolgu 16,12,12,12, renk funeralTeal, yarıçap 18) > Row:
    Expanded > Column(çapraz start):
      Text('Cenaze Hizmetleri Hattı', 14.5/w800 white)
      · 2
      Text('Nakil aracı, taziye çadırı, masa ve sandalye için arayın.', 12 0xDDFFFFFF satır 1.3)
    · 12
    FilledButton.icon(stil zemin white, ön renk funeralTeal, en az 0×44, dolgu yatay 16, biçim StadiumBorder, simge call 18, basınca → callFuneralHotline):
      yazı: Text(funeralHotline, 15/w800)
panelPadding(editable):
  EdgeInsets.fromLTRB(14, (editable ise 4, değilse 14), 14, 12)
FuneralPlanPanel(plan, onEdit, showMap (varsayılan true)):
  AppPanel(dolgu panelPadding(editable onEdit var)) > Column(çapraz start):
    FuneralPanelTitle('Cenaze Programı', action 'Düzenle', onAction → onEdit)
    · (onEdit yoksa 6, değilse 0)
    InfoRow(simge schedule_rounded, yazı 'Gün ve saat', değer dateAndTime(plan.at))
    InfoRow(simge mosque_outlined, yazı 'Cenaze namazı', değer plan.prayerText)
    InfoRow(simge landscape_outlined, yazı 'Defin yeri', değer plan.cemetery.name)
    showMap ise:
      PlaceMap(point plan.cemetery.location, action 'Mezarlığa Yol Tarifi')
GravePlacePanel(location, cemetery, onEdit):
  AppPanel(dolgu panelPadding(editable onEdit var)) > Column(çapraz start):
    FuneralPanelTitle('Mezar Yeri', action 'Düzelt', onAction → onEdit)
    · (onEdit yoksa 6, değilse 0)
    InfoRow(simge landscape_outlined, yazı 'Mezarlık', değer cemetery.name)
    PlaceMap(point location, action 'Mezara Yol Tarifi')
FuneralPanelTitle(text, action (varsayılan ''), onAction):
  Row:
    Expanded > Text(text, 15/w800 ink)
    onAction varsa:
      TextButton.icon(stil ön renk funeralTeal, dolgu yatay 8, simge edit_outlined 17, yazı action, basınca → onAction)
PlaceMap(point, action):
  Padding(dolgu üst 10) > Column(çapraz stretch):
    MapPreview(point, boy 140)
    · 10
    FuneralOutlinedButton(simge directions_outlined, yazı action, basınca → openDirections(point))
```

## P-14.3 · `lib/screens/funeral/death_notice_form.dart`

```text
DeathNoticeFormScreen:
  stepLabels = ['Bilgiler', 'Önizleme']
  publish penceresi:
    PublishedDialog(planKnown notice.plan var)
  PopScope(canPop preview yok, onPopInvokedWithResult (didPop, result) → didPop değil ve sending değilse preview boşalır) > Scaffold(zemin background):
    üst çubuk: AppBar(zemin background, surfaceTintColor transparent, centerTitle false):
      solda: IconButton(ipucu 'Geri', simge arrow_back_rounded, basınca → geri dönülür)
      başlık: Text('Vefat Bildir', 19/w800 ink)
    gövde: SafeArea(alt false) > Align(hiza topCenter) > ConstrainedBox(sınır maxWidth 560) > Form(anahtar formKey) > SingleChildScrollView(dolgu 20,8,20,20) > Column(çapraz stretch):
      StepProgress(step (preview yoksa 0, değilse 1), labels stepLabels)
      · 22
      preview yoksa:
        …detailsStep
      değilse:
        …previewStep(preview)
    alt çubuk: SafeArea > Padding(dolgu 20,8,20,12) > SizedBox(boy 54) > FilledButton(stil zemin funeralTeal, biçim StadiumBorder, yazı 16/w700, basınca → sending ise yok, değilse (preview yoksa continue, değilse publish(preview))):
      sending ise:
        SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.5)
      değilse:
        Text((preview yoksa 'Devam Et', değilse 'Duyuruyu Yayımla'))
  heading(title, subtitle):
    Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 21/w800 ink)
      · 4
      Text(subtitle, muted satır 1.35)
  detailsStep:
    heading('Vefat Eden Kişi', 'Başınız sağ olsun. Bilgiler, yakınlarınızın göreceği cenaze duyurusunda yer alır.')
    TextFormField(textCapitalization words, süs funeralInputDecoration('Vefat edenin adı soyadı *'), denetim → validName):
      inputFormatters: 
        LengthLimitingTextInputFormatter(80)
    · 22
    FuneralFieldLabel('Namazın saati ve yeri belli mi? *')
    Wrap(aralık 8, satır aralığı 8):
      [(true, 'Belli'), (false, 'Henüz değil')] içindeki her (known, label) için:
        AppChoiceChip(yazı label, seçili planKnown = known, seçilince → planKnown: known)
    FuneralFieldError((showChoiceError ve planKnown yoksa 'Lütfen bir seçim yapın.', değilse yok))
    · 20
    planKnown ise:
      FuneralPlanFields
      · 12
    planKnown = false ise:
      NoteRows([(update_rounded, 'Duyuru şimdi yayımlanır. Namazın saati ve yeri belli olunca duyurunuzu açıp programı siz eklersiniz.')])
      · 20
    CondolenceField
  previewStep(notice):
    heading('Duyurunuz böyle görünecek', 'Bilgileri kontrol edin; düzeltmek için geri dönebilirsiniz.')
    NoticeCard(notice, now şu an, preview true)
    · 14
    NoteRows([(public_rounded, 'Duyuru hemen yayımlanır ve {noticesTitle} ekranında herkese açık olur.'), (lock_outline_rounded, 'Adınız ve telefonunuz duyuruda görünmez.'), (notice.plan yoksa (update_rounded, 'Program belli olunca duyuruya siz eklersiniz.'), değilse (location_on_outlined, 'Defin sonrası mezar yerini haritada siz işaretlersiniz.'))])
NoteRows(rows):
  AppPanel(dolgu yatay 14 dikey 8) > Column:
    rows içindeki her (icon, text) için:
      Padding(dolgu dikey 6) > Row(çapraz start):
        Icon(icon, 20, renk funeralTeal)
        · 12
        Expanded > Text(text, 13 ink satır 1.35)
StepProgress(step, labels):
  Column:
    Row:
      i, 0 ile labels sayısı arasında (labels sayısı hariç), her değer için:
        i > 0 ise:
          Expanded > Container(boy 3, dış boşluk yatay 6, renk (i ≤ step ise funeralTeal, değilse cardBorder), yarıçap 2)
        CircleAvatar(yarıçap 12, zemin (i ≤ step ise funeralTeal, değilse cardBorder)):
          i < step ise:
            Icon(check, renk white, 15)
          değilse:
            Text('{i + 1}', 12/w800 (i = step ise white, değilse muted))
    · 8
    Row:
      i, 0 ile labels sayısı arasında (labels sayısı hariç), her değer için:
        Expanded > Text(labels (i. sıradaki), yazı hizası (i = 0 ise left, değilse (i < labels sayısı - 1 ise center, değilse right)), 11.5/(i = step ise w800, değilse w500) (i ≤ step ise ink, değilse muted))
PublishedDialog(planKnown):
  AlertDialog(zemin card, surfaceTintColor transparent, biçim yarıçap 24, actionsAlignment center, actionsOverflowDirection VerticalDirection.up):
    simge: Container(dolgu 12, renk reportStatusColor('Çözüldü') %14, biçim circle) > Icon(check_rounded, renk reportStatusColor('Çözüldü'), 32)
    başlık: Text('Duyurunuz yayımlandı', yazı hizası center, 20/w800 ink)
    içerik: Text((planKnown ise 'Duyuruyu yakınlarınızla paylaşabilirsiniz. Defin sonrası Cenaze Hizmetleri ekranından duyurunuzu açıp mezar yerini haritada işaretleyin.', değilse 'Namazın saati ve yeri belli olunca Cenaze Hizmetleri ekranından duyurunuzu açıp programı ekleyin.'), yazı hizası center, muted satır 1.35)
    düğmeler: 
      TextButton(basınca → kapanır (sonuç false)) > Text('Tamam')
      FilledButton(stil zemin funeralTeal, basınca → kapanır (sonuç true)) > Text('Duyurumu Aç')
```

## P-14.3 · `lib/screens/funeral/funeral_plan_fields.dart`

```text
FuneralPlanFields(controller):
  ListenableBuilder:
    time = plan.time
    cemeteries = plan.cemeteries
    Column(çapraz start):
      FuneralFieldLabel('Cenaze namazı')
      IntrinsicHeight > Row(çapraz stretch):
        Expanded > FuneralPickerTile(anahtar 'plan-day', simge event_outlined, yazı (plan.day yoksa 'Gün seçin', değilse longDate(plan.day)), dolu plan.day var, dokununca → pickDay)
        · 10
        Expanded > FuneralPickerTile(anahtar 'plan-time', simge schedule_rounded, yazı (time yoksa 'Saat seçin', değilse clockTime(DateTime(0, 1, 1, time.hour, time.minute))), dolu time var, dokununca → pickTime)
      error(plan.timeError)
      · 14
      Wrap(aralık 8, satır aralığı 8):
        funeralPrayers içindeki her prayer için:
          AppChoiceChip(yazı prayer, seçili plan.prayer = prayer, seçilince → plan.prayer: prayer)
      error(plan.prayer yoksa 'Namaz vaktini seçin.', değilse yok)
      · 16
      TextField(textCapitalization words, süs funeralInputDecoration('Cami *').copyWith(prefixIcon Icon(mosque_outlined), errorText (plan.showErrors ise plan.mosqueError, değilse yok))):
        inputFormatters: 
          LengthLimitingTextInputFormatter(120)
      · 20
      FuneralFieldLabel('Defin yeri')
      plan.loadError var (message) ise:
        ErrorBanner(ileti message, onRetry → plan.loadCemeteries)
      değilse:
        cemeteries yoksa:
          LoadingView(ileti 'Mezarlıklar yükleniyor…')
        değilse:
          cemeteries içindeki her cemetery için:
            Padding(dolgu alt 8) > CemeteryTile(cemetery, seçili cemetery.id = plan.cemeteryId, dokununca → plan.cemeteryId: cemetery.id)
          error(plan.cemeteryId yoksa 'Mezarlığı seçin.', değilse yok)
  error(message):
    FuneralFieldError((plan.showErrors ise message, değilse yok))
funeralInputDecoration(label, hint):
  InputDecoration(etiket label, örnek yazı hint, alignLabelWithHint true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder)
CondolenceField(controller):
  TextField(süs funeralInputDecoration('Taziye adresi (isteğe bağlı)', hint 'Mahalle, sokak ve bina no')):
    inputFormatters: 
      LengthLimitingTextInputFormatter(200)
FuneralFieldLabel(text):
  Padding(dolgu alt 8) > Text(text, 14/w700 ink)
FuneralFieldError(message):
  message yoksa:
    boş (yer kaplamaz)
  değilse:
    Padding(dolgu üst 6) > Text(message, 12 0xFFB3261E)
FuneralPickerTile(icon, text, filled, onTap):
  TappableCard(dokununca → onTap) > Row:
    Icon(icon, 20, renk primaryDark)
    · 10
    Expanded > Text(text, en çok satır 2, taşma ellipsis, (filled ise w700, değilse w500) (filled ise ink, değilse muted))
CemeteryTile(cemetery, selected, onTap):
  Semantics(button true, seçili selected) > TappableCard(dokununca → onTap) > Row:
    Icon((selected ise check_circle, değilse radio_button_unchecked_rounded), renk (selected ise primaryDark, değilse fieldBorder))
    · 12
    Expanded > Column(çapraz start):
      Text(cemetery.name, w700 ink)
      cemetery.address doluysa:
        Text(cemetery.address, 12.5 muted)
TappableCard(onTap, child):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(dokununca → onTap) > Padding(dolgu 14) > child
```

## P-14.3 · `lib/screens/funeral/death_notice_plan.dart`

```text
DeathNoticePlanScreen(notice):
  Scaffold(zemin background, appBar screenAppBar(notice.plan yoksa 'Programı Ekle', değilse 'Programı Düzenle')):
    gövde: SafeArea(alt false) > Align(hiza topCenter) > ConstrainedBox(sınır maxWidth 560) > SingleChildScrollView(dolgu 20,4,20,20) > Column(çapraz stretch):
      Text(notice.name, 21/w800 ink)
      · 4
      Text('Kaydettiğinizde cenaze duyurusu hemen yenilenir.', muted satır 1.35)
      · 18
      FuneralPlanFields
      · 12
      CondolenceField
    alt çubuk: SafeArea > Padding(dolgu 20,8,20,12) > FilledButton(stil zemin funeralTeal, en az boy 54, biçim StadiumBorder, yazı 16/w700, basınca → saving ise yok, değilse save):
      saving ise:
        SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.5)
      değilse:
        Text('Kaydet')
```

## P-14.4 · `lib/screens/funeral/death_notices_screen.dart`

```text
DeathNoticesScreen(manage (varsayılan false)):
  Scaffold(zemin background, appBar screenAppBar(noticesTitle)):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListenableBuilder:
      ListView(dolgu 20,4,20,24):
        TextField(değişince (value) → query: value):
          süs: InputDecoration(örnek yazı 'İsim, cami veya mezarlık ara', isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
            ön simge: Icon(search_rounded)
        · 12
        Wrap(aralık 8, satır aralığı 8):
          bütün DayFilter değerleri içindeki her filter için:
            AppChoiceChip(yazı (manage ve filter = past ise 'Geçmiş', değilse filter.label), seçili filter seçili, seçilince → filter: filter)
        · 14
        …content
        · 8
        Row(çapraz start):
          Icon(info_outline_rounded, 16, renk muted)
          · 6
          Expanded > Text((manage ise 'Kaldırılan duyuru geri getirilemez; varsa mezar yeri kaydı da silinir. Duyuruyu yayımlayana bildirim gitmez.', değilse 'Duyuruları vefat edenlerin yakınları yayımlar; program değişirse duyuru da yenilenir.'), 12 muted)
  content:
    all = notices verisi
    all yoksa:
      notices hatası var (message) ise:
        ErrorRetryView(ileti message, onRetry → notices.retry)
      değilse:
        LoadingView(ileti 'Duyurular yükleniyor…')
    now = şu an
    visible = visible(all, now)
    notices hatası var (message) ise:
      ErrorBanner(ileti message, onRetry → notices.retry)
    all boşsa:
      EmptyStateView(simge feed_outlined, başlık 'Yayında cenaze duyurusu yok', ileti (manage ise 'Son bir yıla ve önümüzdeki günlere ait duyuru bulunmuyor.', değilse 'Son bir haftaya ve önümüzdeki günlere ait duyuru bulunmuyor.'))
    değilse:
      visible boşsa:
        EmptyStateView(simge feed_outlined, başlık 'Duyuru bulunamadı', ileti 'Seçtiğiniz tarihte veya aramanıza uygun cenaze duyurusu yok.')
      değilse:
        visible içindeki her notice için:
          NoticeCard(notice, now, manage, onRemove → removing yoksa remove(notice), değilse yok, onUpdate → notice.ownerId = SessionStore.user.id ise DeathNoticeDetailScreen(noticeId notice.id, initial notice) açılır, değilse yok)
```

## P-14.4 · `lib/screens/funeral/death_notice_detail.dart`

```text
DeathNoticeDetailScreen(noticeId, initial):
  ListenableBuilder:
    waiting = live.loading ya da live hatası var
    notice = live verisi, yoksa waiting ise initial, değilse yok
    Scaffold(zemin background, appBar screenAppBar(isMine(notice) ise 'Vefat Bildirimi', değilse 'Cenaze Duyurusu'), bottomNavigationBar (notice yoksa yok, değilse actions(notice))):
      gövde: SafeArea(alt false) > Center > ConstrainedBox(sınır maxWidth 600):
        notice yoksa:
          SingleChildScrollView > placeholder
        değilse:
          content(notice)
  placeholder:
    live.loading ise:
      LoadingView(ileti 'Duyuru yükleniyor…')
    live hatası var (message) ise:
      ErrorRetryView(ileti message, onRetry → live.retry)
    EmptyStateView(simge search_off_rounded, başlık 'Bildirim bulunamadı', ileti 'Bu duyuru kaldırılmış olabilir.')
  actions(notice):
    mine = isMine(notice)
    plan = notice.plan
    next = mine değilse yok, değilse (plan yoksa (event_available_outlined, 'Programı Ekle', editPlan(notice)), değilse (notice.graveLocation yok ve notice.canSaveGrave(şu an) ise (add_location_alt_outlined, 'Mezar Yerini Kaydet', guarded(markGrave(notice, plan.cemetery))), değilse yok))
    DecoratedBox(renk card, kenar Border(üst 1px cardBorder)) > SafeArea(üst false) > Padding(dolgu 20,12,20,12) > Column(ana boyut min):
      mine ve plan var ve notice.graveLocation yok ve next yoksa:
        Padding(dolgu alt 10) > Row:
          Icon(lock_clock_outlined, 18, renk funeralTeal)
          · 8
          Expanded > Text('Mezar yerini işaretleme {longDate(plan.at)} günü burada açılır.', 13 ink satır 1.3)
      Row:
        next (icon, label, onPressed) ise:
          Expanded(pay 3) > FilledButton.icon(stil zemin funeralTeal, en az 0×48, biçim StadiumBorder, dolgu yatay 8, simge icon 19, basınca → busy ise yok, değilse onPressed):
            yazı: FittedBox > Text(label)
          · 10
        Expanded(pay 2) > Builder:
          OutlinedButton.icon(stil ön renk funeralTeal, kenar 1px funeralTeal, en az 0×48, biçim StadiumBorder, simge share_outlined 19, basınca → shareNotice(notice)):
            yazı: FittedBox > Text((next yoksa 'Duyuruyu Paylaş', değilse 'Paylaş'))
  content(notice):
    mine = isMine(notice)
    plan = notice.plan
    grave = notice.graveLocation
    ListView(dolgu 20,4,20,24):
      live hatası var (message) ise:
        ErrorBanner(ileti message, onRetry → live.retry)
      Align(hiza centerLeft) > ReportStatusChip(notice.stage.label)
      · 8
      Text(notice.name, 23/w800 ink satır 1.15)
      · 4
      Text((mine ise 'Duyuru, {noticesTitle} ekranında herkese açık.', değilse 'Bu duyuruyu vefat edenin yakınları yayımladı.'), muted)
      · 16
      plan var ve grave varsa:
        GravePlacePanel(location grave, cemetery plan.cemetery, onEdit → busy ya da mine değilse yok, değilse guarded(markGrave(notice, plan.cemetery)))
        · 12
      plan varsa:
        FuneralPlanPanel(plan, showMap grave yok, onEdit → mine ve grave yoksa editPlan(notice), değilse yok)
      değilse:
        AppPanel > Column(çapraz start):
          FuneralPanelTitle('Cenaze Programı')
          · 6
          Text((mine ise 'Henüz belli değil. Namazın saati ve yeri kesinleşince ekleyin; duyurunuz hemen yenilenir.', değilse 'Henüz belli değil. Belli olunca burada yazacak.'), muted satır 1.4)
      notice.condolence doluysa:
        · 12
        AppPanel(dolgu 14,8,14,8) > InfoRow(simge home_outlined, yazı 'Taziye adresi', değer notice.condolence)
      mine ise:
        …ownerSection(notice)
  ownerSection(notice):
    plan = notice.plan
    grave = notice.graveLocation
    · 24
    Text('Süreç Takibi', 18/w800 ink)
    · 14
    AppPanel(dolgu 14,16,14,2) > Column:
      TimelineStep(başlık 'Duyuru Yayımlandı', alt yazı dateAndTime(notice.createdAt), done true, lineDone plan var, last false)
      TimelineStep(başlık 'Cenaze Programı', alt yazı (plan yoksa 'Belli olunca siz ekleyeceksiniz.', değilse dateAndTime(plan.at)), done plan var, lineDone grave var, last false)
      TimelineStep(başlık 'Mezar Yeri', alt yazı (grave varsa 'Haritada işaretlendi, Mezar Yeri Bul ekranında aranabilir.', değilse (plan yoksa 'Program eklendikten sonra, cenaze günü işaretlersiniz.', değilse 'Cenaze gününden itibaren haritada siz işaretlersiniz.')), done grave var, lineDone false, last true)
    · 12
    Center > TextButton.icon(stil ön renk noticeRemoveColor, simge delete_outline_rounded 19, yazı 'Duyuruyu Kaldır', basınca → busy ise yok, değilse guarded(remove(notice)))
TimelineStep(title, subtitle, done, lineDone, last):
  IntrinsicHeight > Row(çapraz start):
    SizedBox(en 26) > Column:
      CircleAvatar(yarıçap 12, zemin (done ise funeralTeal, değilse cardBorder)) > Icon((done ise check, değilse circle), renk white, (done ise 15, değilse 8))
      last değilse:
        Expanded > Container(en 2, dış boşluk dikey 3, renk (lineDone ise funeralTeal, değilse cardBorder))
    · 12
    Expanded > Padding(dolgu alt 16) > Column(çapraz start):
      Text(title, 14.5/w800 (done ise ink, değilse muted))
      · 2
      Text(subtitle, 12.5 muted)
```

## P-14.4 · `lib/screens/funeral/notice_card.dart`

```text
noticesTitle = 'Cenaze Duyuruları'
confirmNoticeRemoval penceresi:
  AlertDialog(zemin card, surfaceTintColor transparent, başlık 'Duyuru kaldırılsın mı?', içerik (notice.graveLocation yoksa '{notice.name} için yayımlanan duyuru herkesten kalkar. Bu işlem geri alınamaz.', değilse '{notice.name} için yayımlanan duyuru ve mezar yeri kaydı silinir. Bu işlem geri alınamaz.')):
    düğmeler: 
      TextButton(basınca → kapanır (sonuç false)) > Text('Vazgeç')
      FilledButton(stil zemin noticeRemoveColor, basınca → kapanır (sonuç true)) > Text('Kaldır')
noticeRemoveColor = 0xFFB3261E
NoticeCard(notice, now, preview (varsayılan false), manage (varsayılan false), onRemove, onUpdate):
  plan = notice.plan
  (reportedAt, grave) = notice: createdAt, graveLocation → (createdAt, graveLocation); diğer → (now, yok)
  AppPanel(dış boşluk alt (preview ise 0, değilse 12)) > Column(çapraz start):
    Row(çapraz start):
      Expanded > Column(çapraz start):
        plan yoksa:
          Padding(dolgu alt 6) > Badge('Program bekleniyor', renk 0xFFB07A00)
        Text(notice.name, 18/w800 ink)
        · 2
        Text((plan yoksa '{longDate(reportedAt)} günü bildirildi', değilse dateAndTime(plan.at)), muted)
      plan varsa:
        · 8
        Badge(nearDay(plan.at, now), renk funeralTeal)
    Divider(boy 24, renk cardBorder)
    plan yoksa:
      Text('Cenaze programı henüz belli değil. Belli olunca bu duyuruda yazacak.', ink satır 1.4)
    değilse:
      InfoRow(simge mosque_outlined, yazı 'Cenaze namazı', değer plan.prayerText)
      InfoRow(simge landscape_outlined, yazı 'Defin yeri', değer plan.cemetery.name)
    notice.condolence doluysa:
      InfoRow(simge home_outlined, yazı 'Taziye', değer notice.condolence)
    grave varsa:
      InfoRow(simge location_on_outlined, yazı 'Mezar yeri', değer 'Haritada işaretlendi')
    manage ise:
      · 12
      SizedBox(en sonsuz) > FuneralOutlinedButton(simge delete_outline_rounded, yazı 'Duyuruyu Kaldır', renk noticeRemoveColor, basınca → onRemove)
    değilse:
      preview değilse:
        · 12
        onUpdate varsa:
          SizedBox(en sonsuz) > FilledButton.icon(stil zemin funeralTeal, en az 0×44, biçim StadiumBorder, simge edit_outlined 18, yazı 'Güncelle', basınca → onUpdate)
          · 8
        Row:
          plan varsa:
            Expanded > FuneralOutlinedButton(simge directions_outlined, yazı (grave yoksa 'Yol Tarifi', değilse 'Mezara Yol Tarifi'), basınca → openDirections(grave, yoksa plan.cemetery.location))
            · 8
          Expanded > Builder:
            FuneralOutlinedButton(simge share_outlined, yazı 'Paylaş', basınca → shareNotice(notice))
Badge(text, color):
  Container(dolgu yatay 9 dikey 4, renk color %12, yarıçap 20) > Text(text, 11.5/w700 color)
```

## P-14.4 · `lib/screens/funeral/own_notices.dart`

```text
OwnNotices(ownerId, placeholder):
  shown = 3
  ListenableBuilder:
    error = notices hatası
    error varsa:
      ErrorBanner(ileti error, onRetry → notices.retry)
    all = notices verisi
    all yoksa:
      boş (yer kaplamaz)
    all boşsa:
      placeholder
    now = şu an
    ordered:
      [false, true] içindeki her done için:
        all içindeki her notice için:
          (notice.graveLocation var) = done ise:
            notice
    Column(çapraz stretch):
      Row:
        Expanded > Text('Bildirdiğim Vefatlar', 18/w800 ink)
        all sayısı > shown ise:
          TextButton(stil ön renk funeralTeal, basınca → push(MyRequestsScreen(initialTab 1))) > Text('Tümü ({all sayısı})')
      · 10
      ordered (ilk shown) içindeki her notice için:
        ServiceCard(simge edit_calendar_outlined, başlık notice.name, alt yazı nextStep(notice, now), dokununca → push(DeathNoticeDetailScreen(noticeId notice.id, initial notice))):
          status: ReportStatusChip(notice.stage.label)
```

## P-14.5 · `lib/screens/funeral/grave_search_screen.dart`

```text
GraveSearchScreen:
  typingPause = 400 ms
  Scaffold(zemin background, appBar screenAppBar('Mezar Yeri Bul')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 600) > ListView(dolgu 20,4,20,24):
      TextField(textCapitalization words, değişince → onQueryChanged, klavyeden onaylanınca → searching ise search):
        süs: InputDecoration(örnek yazı 'Ad soyad ile arayın', isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
          ön simge: Icon(search_rounded)
      cemeteries doluysa:
        · 12
        Wrap(aralık 8, satır aralığı 8):
          AppChoiceChip(yazı 'Tümü', seçili cemeteryId yok, seçilince → selectCemetery(yok))
          cemeteries içindeki her cemetery için:
            AppChoiceChip(yazı cemetery.name, seçili cemeteryId = cemetery.id, seçilince → selectCemetery(cemetery.id))
      · 14
      …content
  content:
    searching değilse:
      EmptyStateView(simge travel_explore, başlık 'Aradığınız kişinin adını yazın', ileti 'Ad ve soyadın ilk harflerini yazmanız yeterli. Mezarlık seçerek sonuçları daraltabilirsiniz.')
      cemeteries doluysa:
        CemeteryList(cemeteries)
    error var (message) ise:
      ErrorRetryView(ileti message, onRetry → search)
    results yoksa:
      LoadingView(ileti 'Kayıtlar aranıyor…')
    results boşsa:
      EmptyStateView(simge search_off_rounded, başlık 'Kayıt bulunamadı', ileti 'Yazımı kontrol edin ya da bilgi almak için Cenaze Hizmetleri Hattı’nı arayın.'):
        action: TextButton.icon(simge call_outlined 18, yazı 'Hattı Ara', basınca → callFuneralHotline)
    many = results sayısı ≥ CemeteryRepository.resultLimit
    Padding(dolgu alt 10) > Text((many ise 'İlk {results sayısı} kayıt gösteriliyor; soyadı da yazarak daraltın.', değilse '{results sayısı} kayıt bulundu'), 13/w600 muted)
    results içindeki her grave için:
      GraveCard(grave, showMap results sayısı = 1)
CemeteryList(cemeteries):
  AppPanel(dolgu 14,14,8,8) > Column(çapraz start):
    Text('Mezarlıklar', 15/w800 ink)
    · 4
    cemeteries içindeki her cemetery için:
      Row:
        Icon(location_on_outlined, 20, renk funeralTeal)
        · 10
        Expanded > Column(çapraz start):
          Text(cemetery.name, w700 ink)
          cemetery.address doluysa:
            Text(cemetery.address, 12.5 muted)
        IconButton(ipucu '{cemetery.name} için yol tarifi', simge directions_outlined funeralTeal, basınca → openDirections(cemetery.location))
GraveCard(grave, showMap):
  AppPanel(dış boşluk alt 12) > Column(çapraz start):
    Text(grave.name, 17/w800 ink)
    · 2
    Text('Defin tarihi: {fullDate(grave.burialDate)}', 13 muted)
    · 12
    Row:
      Icon(location_on_outlined, 18, renk funeralTeal)
      · 6
      Expanded > Text(grave.cemetery, w700 ink)
    mapOpen ise:
      · 12
      MapPreview(point grave.location, boy 160)
    · 12
    Row:
      Expanded > FuneralOutlinedButton(simge (mapOpen ise map, değilse map_outlined), yazı (mapOpen ise 'Haritayı Gizle', değilse 'Haritada Göster'), basınca → mapOpen: mapOpen değil)
      · 8
      Expanded > FuneralOutlinedButton(simge directions_outlined, yazı 'Yol Tarifi', basınca → openDirections(grave.location))
```
