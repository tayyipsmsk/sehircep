# Kullanıcı, Rol ve Birim Yönetimi – Yerleşim ve Ölçüler

Küme: [18-user-role-management.md](../modules/18-user-role-management.md)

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

## P-18.1 · `lib/screens/admin/admin_panel.dart`

```text
AdminPanel(user, onLogout):
  AnimatedBuilder:
    user = OrganizationStore.userById(user.id), yoksa user
    tickets = OperationsStore.ticketsFor(user)
    waiting = tickets içinde status = received olanlar sayısı
    StaffShell(user):
      tabs: 
        StaffTab(simge home_rounded, yazı 'Ana sayfa'):
          AdminHome(user, tickets, onAllRequests → select(1))
        StaffTab(simge format_list_bulleted_rounded, yazı 'Talepler', badge waiting):
          TicketRecordsView(user, başlık 'Talepler', intro 'Tüm birimlerdeki vatandaş talepleri')
        StaffTab(simge admin_panel_settings_outlined, yazı 'Yönetim'):
          AdminManagementView(user, başlık 'Yönetim')
        StaffTab(simge person_outline_rounded, yazı 'Hesabım'):
          StaffAccountView(user, onLogout → onLogout)
AdminHome(user, tickets, onAllRequests):
  store = OperationsStore
  open = tickets içinde status ≠ completed olanlar
  recent = store.recentActivities(tickets)
  short = ekran yüksekliği / yazı ölçeği < 800
  load = [OrganizationStore.departments içindeki her name için: (name, open içinde responsibleDepartment(t) = name olanlar sayısı)] içinde 2. değeri > 0 olanlar; çoktan aza
  top:
    · 4
    StaffGreeting(user, showDate short değil):
      badge: StaffInfoBadge(simge admin_panel_settings_outlined, başlık 'Tüm birimler', alt yazı 'Yetki alanınız')
    · (short ise 12, değilse 18)
    StaffHighlightCard(sıkışık short, simge location_city_rounded, başlık (open boşsa 'Açık talep bulunmuyor', değilse 'Belediye genelinde {open sayısı} açık talep'), alt yazı 'Tüm birimlerdeki vatandaş talepleri'):
      tiles: 
        StaffHighlightTile(anahtar 'admin-pending-assign', sayı count(received), yazı 'Atama Bekleyen', dokununca → showRecords('Atama Bekleyen', status received))
        StaffHighlightTile(anahtar 'admin-pending-approval', sayı count(awaitingApproval), yazı 'Onay Bekleyen', dokununca → showRecords('Onay Bekleyen', status awaitingApproval))
    · (short ise 10, değilse 14)
    DepartmentLoad(rows load (ilk (short ise 3, değilse 4)), hidden load sayısı - (short ise 3, değilse 4), sıkışık short, onOpen (name) → showRecords(name, department name), onAll → push(DepartmentManagementScreen(user)))
    · (short ise 12, değilse 18)
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index):
    activity = recent (index. sıradaki)
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'admin-activity-{index}', activity, ticket, dokununca → ticket varsa push(ManagerTicketDetail(id ticket.id, user)))
  empty:
    OperationEmptyNotice('Henüz işlem bulunmuyor.')
  Center > ConstrainedBox(sınır maxWidth 720):
    short ise:
      ListView(anahtar 'admin-home-scroll', dolgu 20,0,20,12):
        …top
        recent boşsa:
          empty
        değilse:
          i, 0 ile recent sayısı arasında (recent sayısı hariç), her değer için:
            card(i)
    değilse:
      Padding(dolgu yatay 20) > Column(çapraz stretch):
        …top
        Expanded:
          recent boşsa:
            Align(hiza topCenter) > empty
          değilse:
            ListView.builder(anahtar 'admin-recent', dolgu alt 12, itemCount recent sayısı):
              her öğe: card(i)
DepartmentLoad(rows, hidden, compact, onOpen, onAll):
  max = rows boşsa 1, değilse ilk rows (2. değer)
  Container(dolgu 14,(compact ise 8, değilse 10),6,(compact ise 6, değilse 8), renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz stretch):
    Row:
      Icon(account_tree_outlined, renk primaryDark, 18)
      · 6
      Expanded > Text('Birimlere göre açık talepler', en çok satır 1, taşma ellipsis, 13/w800 ink)
      TextButton(anahtar 'admin-departments-all', stil ön renk primary, visualDensity VisualDensity.compact, dolgu yatay 8, yazı 12.5/w700, basınca → onAll) > Text((hidden > 0 ise 'Tümü (+{hidden})', değilse 'Birimler'))
    rows boşsa:
      Padding(dolgu 0,4,8,8) > Text('Açık talebi olan birim yok.', 12.5 muted)
    rows içindeki her (name, count) için:
      InkWell(anahtar 'admin-load-{name}', yarıçap 10, dokununca → onOpen(name)) > Padding(dolgu 0,(compact ise 5, değilse 6),8,(compact ise 5, değilse 6)) > Row:
        Expanded(pay 5) > Text(name, en çok satır 1, taşma ellipsis, 13/w600 ink)
        · 10
        Expanded(pay 4) > ClipRRect(yarıçap 4) > LinearProgressIndicator(değer count / max, en az boy 8, zemin softTint, renk primary)
        SizedBox(en 30) > Text('{count}', yazı hizası end, 14/w800 ink)
```

## P-18.1 · `lib/screens/admin/admin_widgets.dart`

```text
RoleBadge(role):
  AdminTag(role.label, renk roleColor(role), dolu true)
AdminTag(label, color (varsayılan primaryDark), filled (varsayılan false)):
  Container(dolgu yatay 9 dikey 4, renk (filled ise color %10, değilse yok), kenar (filled ise yok, değilse 1px color %35), yarıçap 20) > Text(label, en çok satır 1, taşma ellipsis, 11/w700 color)
AdminCard(icon, title, subtitle, onTap, trailing, iconColor (varsayılan primaryDark)):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(dokununca → onTap) > Padding(dolgu 14,14,8,14) > Row:
    AdminIcon(icon, renk iconColor)
    · 12
    Expanded > Column(çapraz start):
      Text(title, 15/w800 ink)
      · 3
      Text(subtitle, 12.5 muted)
    (trailing, yoksa onTap yoksa yok, değilse Icon(chevron_right_rounded, color muted)) (varsa)
AdminIcon(icon, color (varsayılan primaryDark), size (varsayılan 44)):
  Container(en size, boy size, renk (color = primaryDark ise softTint, değilse color %10), yarıçap size × .3) > Icon(icon, renk color, size × .52)
AdminIntro(text):
  Text(text, 13 muted satır 1.35)
AdminSectionTitle(text):
  Padding(dolgu sol 2 alt 8) > Text(text, 15/w800 ink)
NoPermissionView:
  Center > EmptyStateView(simge lock_outline_rounded, başlık 'Bu bölüme erişim yetkiniz yok.', ileti 'Yetkiler Sistem Yöneticisi tarafından rol ekranından verilir.')
AdminEmptyNotice(icon, title, message):
  AppPanel(dolgu 0) > EmptyStateView(simge icon, başlık title, ileti message)
AdminPrimaryButton(label, onPressed, icon, busy (varsayılan false)):
  style = en az boy 52, zemin primary, disabledBackgroundColor primary %70, biçim yarıçap 18, yazı 15/w700
  busy ise:
    FilledButton(stil style) > SizedBox.square(dimension 22) > CircularProgressIndicator(çizgi kalınlığı 2.4, renk white)
  icon yoksa:
    FilledButton(stil style, basınca → onPressed) > Text(label)
  değilse:
    FilledButton.icon(stil style, simge icon, yazı label, basınca → onPressed)
AdminAddButton(icon, label, onPressed):
  FloatingActionButton.extended(zemin primaryDark, ön renk white, biçim yarıçap 18, simge icon, basınca → onPressed):
    yazı: Text(label, w700)
adminDialogTitle(text):
  Text(text, w800 ink)
```

## P-18.2 · `lib/screens/admin/admin_management_view.dart`

```text
AdminManagementView(user, title):
  ListenableBuilder:
    org = OrganizationStore
    users = org.users
    passive = users içinde active değil olanlar sayısı
    open = OperationsStore.tickets içinde status ≠ completed olanlar sayısı
    sections:
      manageUsers yetkisi varsa:
        AdminCard(anahtar 'admin-users', simge group_outlined, başlık 'Kullanıcılar', alt yazı '{users sayısı} kullanıcı · {passive = 0 ise 'pasif hesap yok', değilse '{passive} pasif'}', dokununca → push(UserManagementScreen(user)))
      manageRoles yetkisi varsa:
        AdminCard(anahtar 'admin-roles', simge verified_user_outlined, başlık 'Roller ve Yetkiler', alt yazı '{bütün UserRole değerleri sayısı} rol · işlem bazında yetkiler', dokununca → push(RoleManagementScreen(user)))
      manageDepartments yetkisi varsa:
        AdminCard(anahtar 'admin-departments', simge account_tree_outlined, başlık 'Birimler ve Ekipler', alt yazı '{org.departments sayısı} birim · {open} açık talep', dokununca → push(DepartmentManagementScreen(user)))
      manageNotices yetkisi varsa:
        AdminCard(anahtar 'admin-notices', simge feed_outlined, başlık noticesTitle, alt yazı 'Yanlış ya da uygunsuz duyuruyu kaldırma', dokununca → push(DeathNoticesScreen(manage true)))
    sections boşsa:
      NoPermissionView
    Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,24):
      title varsa:
        · 8
        Text(title, 24/w800 ink)
        · 2
      AdminIntro('Kullanıcıları, rollerin yetkilerini, belediye birimlerini ve cenaze duyurularını tek yerden yönetin.')
      · 14
      sections içindeki her section için:
        section
        · 10
      · 6
      SampleNote('Kullanıcı, rol ve birim değişiklikleri kaydedilir; kişiler yeni yetkilerini bir sonraki girişlerinde kullanır.')
```

## P-18.2 · `lib/screens/admin/user_management_screen.dart`

```text
passiveColor = 0xFFB3261E
UserManagementScreen(user):
  allowed = manageUsers yetkisi var
  Scaffold(zemin background, appBar screenAppBar('Kullanıcılar')):
    yüzen düğme: allowed ise:
      AdminAddButton(simge person_add_alt_1_rounded, yazı 'Yeni Kullanıcı', basınca → openForm)
    değilse:
      yok
    gövde: allowed değilse:
      NoPermissionView
    değilse:
      ListenableBuilder:
        all = OrganizationStore.users
        text = searchKey(query)
        users = all içinde roleFilter var ve role ≠ roleFilter ise false; text boş ya da searchKey('{name} {email} {department, yoksa ''}') içinde text var olanlar
        Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,96):
          TextField(değişince (value) → query: value):
            süs: InputDecoration(örnek yazı 'Ad, e-posta veya birim ara', isDense true, dolu true, dolgu rengi card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
              ön simge: Icon(search_rounded)
              son simge: query boşsa:
                yok
              değilse:
                IconButton(ipucu 'Aramayı temizle', simge close_rounded, basınca → search temizlenir; query: '')
          · 12
          SingleChildScrollView(scrollDirection horizontal) > Row:
            [yok, bütün UserRole değerleri] içindeki her role için:
              Padding(dolgu sağ 8) > AppChoiceChip(anahtar 'role-filter-{role.name, yoksa 'all'}', yazı '{role.label, yoksa 'Tümü'} ({role yoksa all sayısı, değilse all içinde aynı role olanlar sayısı})', seçili roleFilter = role, seçilince → roleFilter: role)
          · 14
          Text('{users sayısı} kullanıcı', 13/w700 muted)
          · 10
          users boşsa:
            AdminEmptyNotice(simge person_search_outlined, başlık 'Kullanıcı bulunamadı', ileti 'Aramayı veya rol seçimini değiştirmeyi deneyin.')
          değilse:
            users içindeki her u için:
              UserTile(user u, dokununca → openForm(u))
              · 10
UserTile(user, onTap):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(anahtar 'user-{user.id}', dokununca → onTap) > Padding(dolgu 14,14,8,14) > Row:
    AdminIcon(roleIcon(user.role), renk roleColor(user.role))
    · 12
    Expanded > Column(çapraz start):
      Text(user.name, 15/w800 (user.active ise ink, değilse muted))
      · 2
      Text(user.email, en çok satır 1, taşma ellipsis, 12.5 muted)
      · 8
      Wrap(aralık 6, satır aralığı 4):
        RoleBadge(user.role)
        user.department varsa:
          AdminTag(user.department)
        user.active değilse:
          AdminTag('Pasif', renk passiveColor)
    Icon(chevron_right_rounded, renk muted)
UserFormScreen(actor, editing):
  departments = OrganizationStore.departments
  department var ve departments içinde department yoksa:
  Scaffold(zemin background, appBar screenAppBar(isNew ise 'Yeni Kullanıcı', değilse 'Kullanıcıyı Düzenle')):
    gövde: SafeArea(üst false) > Center > ConstrainedBox(sınır maxWidth 560) > Form(anahtar formKey) > ListView(dolgu 18,4,18,28):
      AppPanel > Row:
        editing yoksa:
          TintedIcon(person_add_alt_1_rounded)
        değilse:
          UserAvatar(initials initialsOf(editing.name), role, yarıçap 24)
        · 14
        Expanded > Column(çapraz start):
          Text((editing.name, yoksa 'Yeni hesap'), 16/w800 ink)
          · 3
          Text((editing.email, yoksa 'Rolüne göre yetkileri otomatik belirlenir.'), 12.5 muted)
          editing varsa:
            · 8
            Wrap(aralık 6, satır aralığı 4):
              RoleBadge(editing.role)
              editing.active değilse:
                AdminTag('Pasif', renk passiveColor)
      · 18
      AdminSectionTitle('Kişi bilgileri')
      TextFormField(textCapitalization words, etiket 'Ad soyad', ön simge person_outline_rounded, denetim (v) → v yok ya da v (kırpılmış) boşsa 'Ad soyad girin.', değilse uyarı yok)
      · 12
      TextFormField(anahtar 'user-email-field', readOnly isNew değil, klavye emailAddress, denetim (v) → v yok ya da v içinde '@' yoksa 'Geçerli bir e-posta adresi girin.', değilse uyarı yok):
        süs: InputDecoration(etiket 'E-posta adresi', yardım (isNew ise 'Kişi bu adrese gelen bağlantıyla şifresini belirler.', değilse 'Giriş adresi değiştirilemez.')):
          ön simge: Icon(mail_outline_rounded)
          son simge: isNew ise:
            yok
          değilse:
            Icon(lock_outline_rounded, 18, renk muted)
      · 18
      AdminSectionTitle('Rol ve birim')
      DropdownButtonFormField(anahtar 'user-role-field', ilk değer role, isExpanded true, etiket 'Rol', ön simge verified_user_outlined, değişince → isSelf ise yok, değilse value varsa role: value):
        items: 
          bütün UserRole değerleri içindeki her role için:
            DropdownMenuItem(değer role) > Text(role.label)
      role.needsDepartment ise:
        · 12
        DropdownButtonFormField(anahtar 'user-department-field', ilk değer department, isExpanded true, denetim (v) → v yoksa 'Birim seçin.', değilse uyarı yok, değişince (value) → department: value):
          süs: InputDecoration(etiket (role = unitManager ise 'Yönettiği birim', değilse 'Bağlı olduğu ekip')):
            ön simge: Icon(account_tree_outlined)
          items: 
            departments içindeki her d için:
              DropdownMenuItem(değer d) > Text(d, taşma ellipsis)
      · 10
      Container(dolgu 12, renk roleColor(role) %8, yarıçap 14) > Row:
        Icon(roleIcon(role), renk roleColor(role), 20)
        · 10
        Expanded > Text(role.description, 12.5 ink satır 1.3)
      · 18
      AdminSectionTitle('Hesap durumu')
      Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > SwitchListTile(anahtar 'user-active-switch', değer active, değişince → isSelf ise yok, değilse active: value):
        başlık: Text('Hesap aktif', w700 ink)
        alt yazı: Text((isSelf ise 'Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.', değilse 'Pasif kullanıcılar uygulamaya giriş yapamaz.'), 12.5 muted)
      · 22
      AdminPrimaryButton(yazı (isNew ise 'Kullanıcı Oluştur', değilse 'Kaydet'), simge (isNew ise person_add_alt_1_rounded, değilse check_rounded), meşgul busy, basınca → save)
      isNew değilse:
        · 8
        TextButton.icon(anahtar 'user-password-link', yazı 'Şifre belirleme bağlantısı gönder', basınca → sendingReset ise yok, değilse sendPasswordLink):
          simge: sendingReset ise:
            SizedBox.square(dimension 16) > CircularProgressIndicator(çizgi kalınlığı 2)
          değilse:
            Icon(mark_email_read_outlined)
      · 12
      SampleNote((isNew ise 'Hesap açılınca kişiye şifresini belirlemesi için e-posta gider; yönetici şifreyi görmez.', değilse 'Değişiklikler kaydedilir ve kişinin bir sonraki girişinde geçerli olur.'))
```

## P-18.3 · `lib/screens/admin/role_management_screen.dart`

```text
RoleManagementScreen(user):
  Scaffold(zemin background, appBar screenAppBar('Roller ve Yetkiler')):
    gövde: manageRoles yetkisi yoksa:
      NoPermissionView
    değilse:
      ListenableBuilder:
        access = AccessControl
        users = OrganizationStore.users
        Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,24):
          AdminIntro('Bir role dokunarak hangi işlemleri yapabileceğini belirleyin. Değişiklik kaydedilir ve o roldeki kullanıcılara bir sonraki girişlerinde uygulanır.')
          · 14
          bütün UserRole değerleri içindeki her role için:
            AdminCard(anahtar 'role-{role.name}', simge roleIcon(role), iconColor roleColor(role), başlık role.label, alt yazı '{users içinde aynı role olanlar sayısı} kullanıcı · {access.permissionsOf(role) sayısı} yetki{AccessControl.isLocked(role) ise ' · kilitli', değilse ''}', dokununca → RolePermissionsScreen(user, role) açılır)
            · 10
RolePermissionsScreen(user, role):
  groups = boş eşleme
  locked:
    AccessControl.isLocked(role)
  Scaffold(zemin background, appBar screenAppBar(role.label)):
    gövde: manageRoles yetkisi yoksa:
      NoPermissionView
    değilse:
      ListenableBuilder:
        access = AccessControl
        members = OrganizationStore.users içinde aynı role olanlar sayısı
        Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,24):
          AppPanel > Row:
            AdminIcon(roleIcon(role), renk roleColor(role), boyut 48)
            · 14
            Expanded > Column(çapraz start):
              Text(role.description, 14/w700 ink satır 1.3)
              · 6
              Text('{members} kullanıcı · {access.permissionsOf(role) sayısı} / {bütün Permission değerleri sayısı} yetki açık', anahtar 'role-summary', 12.5 muted)
          locked ise:
            · 12
            OperationNotice(simge lock_outline_rounded, yazı 'Sistem Yöneticisi yetkileri kilitlidir; yönetim erişiminin kaybedilmesini önlemek için değiştirilemez.')
          groups içindeki her entry için:
            · 18
            AdminSectionTitle(entry.key)
            Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > Column:
              i, 0 ile entry.value sayısı arasında (entry.value sayısı hariç), her değer için:
                i > 0 ise:
                  Divider(boy 1, indent 16, endIndent 16, renk cardBorder)
                SwitchListTile(anahtar 'perm-{entry.value (i. sıradaki).name}', değer access.can(role, entry.value (i. sıradaki)), değişince → locked ise yok, değilse toggle(entry.value (i. sıradaki), value)):
                  başlık: Text(entry.value (i. sıradaki).label, 14 ink)
          · 14
          SampleNote('Değişiklik kaydedilir; o roldeki kullanıcılar yeni yetkileri bir sonraki girişlerinde kullanır.')
```

## P-18.4 · `lib/screens/admin/department_management_screen.dart`

```text
DepartmentManagementScreen(user):
  add penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, başlık adminDialogTitle('Yeni Birim')):
      içerik: Form(anahtar formKey) > Column(ana boyut min):
        TextFormField(autofocus true, textCapitalization words, etiket 'Birim adı', ön simge account_tree_outlined, değişince (value) → name: value, denetim (value) → value yok ya da value (kırpılmış) boşsa 'Birim adı girin.', değilse uyarı yok)
        · 14
        SampleNote('Yeni birimin saha ekibi de aynı adı taşır.')
      düğmeler: 
        TextButton(basınca → kapanır (sonuç ctx)) > Text('Vazgeç')
        FilledButton(stil zemin primary, basınca → formKey.validate ise kapanır (sonuç ctx)) > Text('Ekle')
  remove penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, başlık adminDialogTitle('Birimi sil')):
      içerik: Text('{name} birimi silinsin mi? Kullanıcısı veya talebi olan birim silinemez.', muted satır 1.4)
      düğmeler: 
        TextButton(basınca → kapanır (sonuç ctx)) > Text('Vazgeç')
        FilledButton(stil zemin 0xFFB3261E, basınca → kapanır (sonuç ctx)) > Text('Sil')
  allowed = manageDepartments yetkisi var
  Scaffold(zemin background, appBar screenAppBar('Birimler ve Ekipler')):
    yüzen düğme: allowed ise:
      AdminAddButton(simge add_rounded, yazı 'Yeni Birim', basınca → add)
    değilse:
      yok
    gövde: allowed değilse:
      NoPermissionView
    değilse:
      ListenableBuilder:
        org = OrganizationStore
        tickets = OperationsStore.tickets
        departments = org.departments
        Center > ConstrainedBox(sınır maxWidth 720) > ListView(dolgu 18,4,18,96):
          AdminIntro('Talepler kategoriye göre ilgili birime yönlendirilir. Birime dokunarak taleplerini görebilirsiniz; kullanıcısı veya talebi olan birim silinemez.')
          · 14
          departments boşsa:
            AdminEmptyNotice(simge account_tree_outlined, başlık 'Henüz birim yok', ileti 'Yeni Birim düğmesiyle ilk birimi ekleyin.')
          departments içindeki her name için:
            Builder:
              members = org.users içinde department = name olanlar
              managers = members içinde role = unitManager olanlar sayısı
              field = members içinde role = fieldTeam olanlar sayısı
              related = tickets içinde responsibleDepartment(t) = name olanlar
              open = related içinde status ≠ completed olanlar sayısı
              AdminCard(anahtar 'department-{name}', simge account_tree_outlined, başlık name, alt yazı '{managers} yönetici · {field} saha personeli · {open} açık talep', dokununca → ManagerRecordsPage(title name, status yok, onlyOpen false, department name, user) açılır):
                sağda: IconButton(ipucu 'Birimi sil', simge delete_outline_rounded muted, basınca → remove(name, related dolu))
            · 10
```
