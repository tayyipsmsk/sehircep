# Kullanıcı, Rol ve Birim Yönetimi – Yerleşim ve Ölçüler

Küme: [18-user-role-management.md](../modules/18-user-role-management.md)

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

## P-18.1 · `lib/screens/admin/admin_panel.dart`

```text
AdminPanel(user, onLogout):
  AnimatedBuilder:
    user = OrganizationStore.instance.userById(this.user.id) ?? this.user
    tickets = OperationsStore.instance.ticketsFor(user)
    waiting = tickets.where((t) => t.status == OperationStatus.received).length
    StaffShell(user user):
      tabs: 
        StaffTab(icon home_rounded, label 'Ana sayfa'):
          _AdminHome(user user, tickets tickets, onAllRequests → select(1))
        StaffTab(icon format_list_bulleted_rounded, label 'Talepler', badge waiting):
          TicketRecordsView(user user, title 'Talepler', intro 'Tüm birimlerdeki vatandaş talepleri')
        StaffTab(icon admin_panel_settings_outlined, label 'Yönetim'):
          AdminManagementView(user user, title 'Yönetim')
        StaffTab(icon person_outline_rounded, label 'Hesabım'):
          StaffAccountView(user user, onLogout → onLogout)
_AdminHome(user, tickets, onAllRequests):
  store = OperationsStore.instance
  open = tickets.where((t) => t.status != OperationStatus.completed).toList()
  recent = store.recentActivities(tickets)
  media = MediaQuery.of(context)
  short = media.size.height / media.textScaler.scale(1) < 800
  load = [for (final name in OrganizationStore.instance.departments) (name, open.where((t) => responsibleDepartment(t) == name).length)].where((row) => row.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2))
  top =
    · 4
    StaffGreeting(user user, showDate !short):
      badge: StaffInfoBadge(icon admin_panel_settings_outlined, title 'Tüm birimler', subtitle 'Yetki alanınız')
    · short ? 12 : 18
    StaffHighlightCard(compact short, icon location_city_rounded, title open.isEmpty ? 'Açık talep bulunmuyor' : 'Belediye genelinde ${open.length} açık talep', subtitle 'Tüm birimlerdeki vatandaş talepleri'):
      tiles: 
        StaffHighlightTile(anahtar 'admin-pending-assign', count _count(OperationStatus.received), label 'Atama Bekleyen', onTap → _showRecords(context, 'Atama Bekleyen', status: OperationStatus.received))
        StaffHighlightTile(anahtar 'admin-pending-approval', count _count(OperationStatus.awaitingApproval), label 'Onay Bekleyen', onTap → _showRecords(context, 'Onay Bekleyen', status: OperationStatus.awaitingApproval))
    · short ? 10 : 14
    _DepartmentLoad(rows load.take(short ? 3 : 4).toList(), hidden load.length - (short ? 3 : 4), compact short, onOpen(name) → _showRecords(context, name, department: name), onAll → _push(context, DepartmentManagementScreen(user: user)))
    · short ? 12 : 18
    StaffSectionHeading('Son İşlemler', action 'Tüm Talepler', onAction → onAllRequests)
    · 6
  card(index) =
    activity = recent[index]
    ticket = store.ticketById(activity.ticketId)
    Padding(dolgu alt 8) > OperationActivityCard(anahtar 'admin-activity-$index', activity activity, ticket ticket, onTap → if (ticket != null) {_push(context, ManagerTicketDetail(id: ticket.id, user: user));})
  empty =
    OperationEmptyNotice('Henüz işlem bulunmuyor.')
  Center > ConstrainedBox(constraints maxWidth 720):
    short ise:
      ListView(anahtar 'admin-home-scroll', dolgu 20,0,20,12):
        …top
        recent.isEmpty ise:
          empty
        değilse:
          her var i = 0; i < recent.length; i++ için:
            card(i)
    değilse:
      Padding(dolgu yatay 20) > Column(çapraz stretch):
        …top
        Expanded:
          recent.isEmpty ise:
            Align(hiza topCenter) > empty
          değilse:
            ListView.builder(anahtar 'admin-recent', dolgu alt 12, itemCount recent.length):
              itemBuilder: card(i)
_DepartmentLoad(rows, hidden, compact, onOpen, onAll):
  max = rows.isEmpty ? 1 : rows.first.$2
  Container(dolgu 14,compact ? 8 : 10,6,compact ? 6 : 8, renk card, yarıçap 16, kenar 1px cardBorder) > Column(çapraz stretch):
    Row:
      Icon(account_tree_outlined, renk primaryDark, 18)
      · 6
      Expanded > Text('Birimlere göre açık talepler', maxLines 1, overflow ellipsis, 13/w800 ink)
      TextButton(anahtar 'admin-departments-all', stil ön renk primary, visualDensity VisualDensity.compact, dolgu yatay 8, yazı 12.5/w700, onPressed → onAll) > Text(hidden > 0 ? 'Tümü (+$hidden)' : 'Birimler')
    rows.isEmpty ise:
      Padding(dolgu 0,4,8,8) > Text('Açık talebi olan birim yok.', 12.5 muted)
    her final (name, count) in rows için:
      InkWell(anahtar 'admin-load-$name', yarıçap 10, onTap → onOpen(name)) > Padding(dolgu 0,compact ? 5 : 6,8,compact ? 5 : 6) > Row:
        Expanded(flex 5) > Text(name, maxLines 1, overflow ellipsis, 13/w600 ink)
        · 10
        Expanded(flex 4) > ClipRRect(yarıçap 4) > LinearProgressIndicator(value count / max, minHeight 8, zemin softTint, renk primary)
        SizedBox(en 30) > Text('$count', textAlign end, 14/w800 ink)
```

## P-18.1 · `lib/screens/admin/admin_widgets.dart`

```text
RoleBadge(role):
  AdminTag(role.label, renk roleColor(role), filled true)
AdminTag(label, color = primaryDark, filled = false):
  Container(dolgu yatay 9 dikey 4, renk filled ? color.withValues(alpha: .1) : yok, kenar filled ? yok : 1px color.withValues(alpha: .35), yarıçap 20) > Text(label, maxLines 1, overflow ellipsis, 11/w700 color)
AdminCard(icon, title, subtitle, onTap, trailing, iconColor = primaryDark):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(onTap → onTap) > Padding(dolgu 14,14,8,14) > Row:
    AdminIcon(icon, renk iconColor)
    · 12
    Expanded > Column(çapraz start):
      Text(title, 15/w800 ink)
      · 3
      Text(subtitle, 12.5 muted)
    ?trailing ?? (onTap == null ? null : Icon(chevron_right_rounded, color: muted))
AdminIcon(icon, color = primaryDark, size = 44):
  Container(en size, boy size, renk color == primaryDark ? softTint : color.withValues(alpha: .1), yarıçap size * .3) > Icon(icon, renk color, size * .52)
AdminIntro(text):
  Text(text, 13 muted satır 1.35)
AdminSectionTitle(text):
  Padding(dolgu sol 2 alt 8) > Text(text, 15/w800 ink)
NoPermissionView:
  Center > EmptyStateView(icon lock_outline_rounded, title 'Bu bölüme erişim yetkiniz yok.', message 'Yetkiler Sistem Yöneticisi tarafından rol ekranından verilir.')
AdminEmptyNotice(icon, title, message):
  AppPanel(dolgu EdgeInsets.zero) > EmptyStateView(icon icon, title title, message message)
AdminPrimaryButton(label, onPressed, icon, busy = false):
  style = en az boy 52, zemin primary, disabledBackgroundColor primary.withValues(alpha: .7), biçim yarıçap 18, yazı 15/w700
  busy ise:
    FilledButton(stil style) > SizedBox.square(dimension 22) > CircularProgressIndicator(strokeWidth 2.4, renk white)
  icon == null ise:
    FilledButton(stil style, onPressed → onPressed) > Text(label)
  değilse:
    FilledButton.icon(stil style, icon icon, label label, onPressed → onPressed)
AdminAddButton(icon, label, onPressed):
  FloatingActionButton.extended(zemin primaryDark, ön renk white, biçim yarıçap 18, icon icon, onPressed → onPressed):
    label: Text(label, w700)
adminDialogTitle(text):
  Text(text, w800 ink)
```

## P-18.2 · `lib/screens/admin/admin_management_view.dart`

```text
AdminManagementView(user, title):
  ListenableBuilder:
    org = OrganizationStore.instance
    users = org.users
    passive = users.where((u) => !u.active).length
    open = OperationsStore.instance.tickets.where((t) => t.status != OperationStatus.completed).length
    sections =
      user.can(Permission.manageUsers) ise:
        AdminCard(anahtar 'admin-users', icon group_outlined, title 'Kullanıcılar', subtitle '${users.length} kullanıcı · ${passive == 0 ? 'pasif hesap yok' : '$passive pasif'}', onTap → _push(context, UserManagementScreen(user: user)))
      user.can(Permission.manageRoles) ise:
        AdminCard(anahtar 'admin-roles', icon verified_user_outlined, title 'Roller ve Yetkiler', subtitle '${UserRole.values.length} rol · işlem bazında yetkiler', onTap → _push(context, RoleManagementScreen(user: user)))
      user.can(Permission.manageDepartments) ise:
        AdminCard(anahtar 'admin-departments', icon account_tree_outlined, title 'Birimler ve Ekipler', subtitle '${org.departments.length} birim · $open açık talep', onTap → _push(context, DepartmentManagementScreen(user: user)))
      user.can(Permission.manageNotices) ise:
        AdminCard(anahtar 'admin-notices', icon feed_outlined, title noticesTitle, subtitle 'Yanlış ya da uygunsuz duyuruyu kaldırma', onTap → _push(context, DeathNoticesScreen(manage: true)))
    sections.isEmpty ise:
      NoPermissionView
    Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,24):
      title != null ise:
        · 8
        Text(title!, 24/w800 ink)
        · 2
      AdminIntro('Kullanıcıları, rollerin yetkilerini, belediye birimlerini ve cenaze duyurularını tek yerden yönetin.')
      · 14
      her final section in sections için:
        section
        · 10
      · 6
      SampleNote('Kullanıcı, rol ve birim değişiklikleri kaydedilir; kişiler yeni yetkilerini bir sonraki girişlerinde kullanır.')
```

## P-18.2 · `lib/screens/admin/user_management_screen.dart`

```text
_passiveColor = 0xFFB3261E
UserManagementScreen(user):
  allowed = user.can(Permission.manageUsers)
  Scaffold(zemin background, appBar screenAppBar('Kullanıcılar')):
    floatingActionButton: allowed ise:
      AdminAddButton(icon person_add_alt_1_rounded, label 'Yeni Kullanıcı', onPressed → _openForm)
    değilse:
      yok
    body: !allowed ise:
      NoPermissionView
    değilse:
      ListenableBuilder:
        all = OrganizationStore.instance.users
        text = searchKey(_query)
        users = all.where((u) {if (_roleFilter != null && u.role != _roleFilter) {return false;} return text.isEmpty || searchKey('${u.name} ${u.email} ${u.department ?? ''}').contains(text);}).toList()
        Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,96):
          TextField(onChanged(value) → setState(() => _query = value)):
            decoration: InputDecoration(örnek yazı 'Ad, e-posta veya birim ara', isDense true, filled true, fillColor card, kenar kenarlık yarıçap 16, enabledBorder kenarlık yarıçap 16 1px cardBorder):
              prefixIcon: Icon(search_rounded)
              suffixIcon: _query.isEmpty ise:
                yok
              değilse:
                IconButton(ipucu 'Aramayı temizle', icon close_rounded, onPressed → _search.clear(); setState(() => _query = '');)
          · 12
          SingleChildScrollView(scrollDirection horizontal) > Row:
            her final role in <UserRole?>[null, ...UserRole.values] için:
              Padding(dolgu sağ 8) > AppChoiceChip(anahtar 'role-filter-${role?.name ?? 'all'}', label '${role?.label ?? 'Tümü'} (${role == null ? all.length : all.where((u) => u.role == role).length})', selected _roleFilter == role, onSelected → setState(() => _roleFilter = role))
          · 14
          Text('${users.length} kullanıcı', 13/w700 muted)
          · 10
          users.isEmpty ise:
            AdminEmptyNotice(icon person_search_outlined, title 'Kullanıcı bulunamadı', message 'Aramayı veya rol seçimini değiştirmeyi deneyin.')
          değilse:
            her final u in users için:
              _UserTile(user u, onTap → _openForm(u))
              · 10
_UserTile(user, onTap):
  Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > InkWell(anahtar 'user-${user.id}', onTap → onTap) > Padding(dolgu 14,14,8,14) > Row:
    AdminIcon(roleIcon(user.role), renk roleColor(user.role))
    · 12
    Expanded > Column(çapraz start):
      Text(user.name, 15/w800 user.active ? ink : muted)
      · 2
      Text(user.email, maxLines 1, overflow ellipsis, 12.5 muted)
      · 8
      Wrap(aralık 6, satır aralığı 4):
        RoleBadge(user.role)
        user.department != null ise:
          AdminTag(user.department!)
        !user.active ise:
          AdminTag('Pasif', renk _passiveColor)
    Icon(chevron_right_rounded, renk muted)
UserFormScreen(actor, editing):
  departments = OrganizationStore.instance.departments
  _department != null && !departments.contains(_department) ise:
  editing = editing
  Scaffold(zemin background, appBar screenAppBar(_isNew ? 'Yeni Kullanıcı' : 'Kullanıcıyı Düzenle')):
    body: SafeArea(top false) > Center > ConstrainedBox(constraints maxWidth 560) > Form(anahtar _formKey) > ListView(dolgu 18,4,18,28):
      AppPanel > Row:
        editing == null ise:
          TintedIcon(person_add_alt_1_rounded)
        değilse:
          UserAvatar(initials initialsOf(editing.name), role _role, radius 24)
        · 14
        Expanded > Column(çapraz start):
          Text(editing?.name ?? 'Yeni hesap', 16/w800 ink)
          · 3
          Text(editing?.email ?? 'Rolüne göre yetkileri otomatik belirlenir.', 12.5 muted)
          editing != null ise:
            · 8
            Wrap(aralık 6, satır aralığı 4):
              RoleBadge(editing.role)
              !editing.active ise:
                AdminTag('Pasif', renk _passiveColor)
      · 18
      AdminSectionTitle('Kişi bilgileri')
      TextFormField(textCapitalization words, etiket 'Ad soyad', ön simge person_outline_rounded, denetim(v) → v == null || v.trim().isEmpty ? 'Ad soyad girin.' : null)
      · 12
      TextFormField(anahtar 'user-email-field', readOnly !_isNew, keyboardType emailAddress, denetim(v) → v == null || !v.contains('@') ? 'Geçerli bir e-posta adresi girin.' : null):
        decoration: InputDecoration(etiket 'E-posta adresi', yardım _isNew ? 'Kişi bu adrese gelen bağlantıyla şifresini belirler.' : 'Giriş adresi değiştirilemez.'):
          prefixIcon: Icon(mail_outline_rounded)
          suffixIcon: _isNew ise:
            yok
          değilse:
            Icon(lock_outline_rounded, 18, renk muted)
      · 18
      AdminSectionTitle('Rol ve birim')
      DropdownButtonFormField(anahtar 'user-role-field', initialValue _role, isExpanded true, etiket 'Rol', ön simge verified_user_outlined, onChanged → _isSelf ? null : (value) {if (value != null) setState(() => _role = value);}):
        items: 
          her final role in UserRole.values için:
            DropdownMenuItem(value role) > Text(role.label)
      _role.needsDepartment ise:
        · 12
        DropdownButtonFormField(anahtar 'user-department-field', initialValue _department, isExpanded true, denetim(v) → v == null ? 'Birim seçin.' : null, onChanged(value) → setState(() => _department = value)):
          decoration: InputDecoration(etiket _role == UserRole.unitManager ? 'Yönettiği birim' : 'Bağlı olduğu ekip'):
            prefixIcon: Icon(account_tree_outlined)
          items: 
            her final d in departments için:
              DropdownMenuItem(value d) > Text(d, overflow ellipsis)
      · 10
      Container(dolgu 12, renk roleColor(_role).withValues(alpha: .08), yarıçap 14) > Row:
        Icon(roleIcon(_role), renk roleColor(_role), 20)
        · 10
        Expanded > Text(_role.description, 12.5 ink satır 1.3)
      · 18
      AdminSectionTitle('Hesap durumu')
      Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > SwitchListTile(anahtar 'user-active-switch', value _active, onChanged → _isSelf ? null : (value) => setState(() => _active = value)):
        title: Text('Hesap aktif', w700 ink)
        subtitle: Text(_isSelf ? 'Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.' : 'Pasif kullanıcılar uygulamaya giriş yapamaz.', 12.5 muted)
      · 22
      AdminPrimaryButton(label _isNew ? 'Kullanıcı Oluştur' : 'Kaydet', icon _isNew ? person_add_alt_1_rounded : check_rounded, busy _busy, onPressed → _save)
      !_isNew ise:
        · 8
        TextButton.icon(anahtar 'user-password-link', label 'Şifre belirleme bağlantısı gönder', onPressed → _sendingReset ? null : _sendPasswordLink):
          icon: _sendingReset ise:
            SizedBox.square(dimension 16) > CircularProgressIndicator(strokeWidth 2)
          değilse:
            Icon(mark_email_read_outlined)
      · 12
      SampleNote(_isNew ? 'Hesap açılınca kişiye şifresini belirlemesi için e-posta gider; yönetici şifreyi görmez.' : 'Değişiklikler kaydedilir ve kişinin bir sonraki girişinde geçerli olur.')
```

## P-18.3 · `lib/screens/admin/role_management_screen.dart`

```text
RoleManagementScreen(user):
  Scaffold(zemin background, appBar screenAppBar('Roller ve Yetkiler')):
    body: !user.can(Permission.manageRoles) ise:
      NoPermissionView
    değilse:
      ListenableBuilder:
        access = AccessControl.instance
        users = OrganizationStore.instance.users
        Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,24):
          AdminIntro('Bir role dokunarak hangi işlemleri yapabileceğini belirleyin. Değişiklik kaydedilir ve o roldeki kullanıcılara bir sonraki girişlerinde uygulanır.')
          · 14
          her final role in UserRole.values için:
            AdminCard(anahtar 'role-${role.name}', icon roleIcon(role), iconColor roleColor(role), title role.label, subtitle '${users.where((u) => u.role == role).length} kullanıcı · ${access.permissionsOf(role).length} yetki${AccessControl.isLocked(role) ? ' · kilitli' : ''}', onTap → Navigator.push(sayfa(RolePermissionsScreen(user: user, role: role))))
            · 10
RolePermissionsScreen(user, role):
  groups = <String, List<Permission>>{}
  locked =
    AccessControl.isLocked(role)
  Scaffold(zemin background, appBar screenAppBar(role.label)):
    body: !user.can(Permission.manageRoles) ise:
      NoPermissionView
    değilse:
      ListenableBuilder:
        access = AccessControl.instance
        members = OrganizationStore.instance.users.where((u) => u.role == role).length
        Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,24):
          AppPanel > Row:
            AdminIcon(roleIcon(role), renk roleColor(role), size: 48)
            · 14
            Expanded > Column(çapraz start):
              Text(role.description, 14/w700 ink satır 1.3)
              · 6
              Text('$members kullanıcı · ${access.permissionsOf(role).length} / ${Permission.values.length} yetki açık', anahtar 'role-summary', 12.5 muted)
          locked ise:
            · 12
            OperationNotice(icon lock_outline_rounded, text 'Sistem Yöneticisi yetkileri kilitlidir; yönetim erişiminin kaybedilmesini önlemek için değiştirilemez.')
          her final entry in groups.entries için:
            · 18
            AdminSectionTitle(entry.key)
            Material(renk card, clipBehavior antiAlias, biçim yarıçap 16 kenar 1px cardBorder) > Column:
              her var i = 0; i < entry.value.length; i++ için:
                i > 0 ise:
                  Divider(boy 1, indent 16, endIndent 16, renk cardBorder)
                SwitchListTile(anahtar 'perm-${entry.value[i].name}', value access.can(role, entry.value[i]), onChanged → locked ? null : (value) => _toggle(context, entry.value[i], value)):
                  title: Text(entry.value[i].label, 14 ink)
          · 14
          SampleNote('Değişiklik kaydedilir; o roldeki kullanıcılar yeni yetkileri bir sonraki girişlerinde kullanır.')
```

## P-18.4 · `lib/screens/admin/department_management_screen.dart`

```text
DepartmentManagementScreen(user):
  _add penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, title adminDialogTitle('Yeni Birim')):
      content: Form(anahtar formKey) > Column(mainAxisSize min):
        TextFormField(autofocus true, textCapitalization words, etiket 'Birim adı', ön simge account_tree_outlined, onChanged(value) → name = value, denetim(value) → value == null || value.trim().isEmpty ? 'Birim adı girin.' : null)
        · 14
        SampleNote('Yeni birimin saha ekibi de aynı adı taşır.')
      actions: 
        TextButton(onPressed → Navigator.pop(ctx)) > Text('Vazgeç')
        FilledButton(stil zemin primary, onPressed → if (formKey.currentState!.validate()) {Navigator.pop(ctx, name.trim());}) > Text('Ekle')
  _remove penceresi:
    AlertDialog(zemin card, surfaceTintColor transparent, title adminDialogTitle('Birimi sil')):
      content: Text('$name birimi silinsin mi? Kullanıcısı veya talebi olan birim silinemez.', muted satır 1.4)
      actions: 
        TextButton(onPressed → Navigator.pop(ctx, false)) > Text('Vazgeç')
        FilledButton(stil zemin 0xFFB3261E, onPressed → Navigator.pop(ctx, true)) > Text('Sil')
  allowed = user.can(Permission.manageDepartments)
  Scaffold(zemin background, appBar screenAppBar('Birimler ve Ekipler')):
    floatingActionButton: allowed ise:
      AdminAddButton(icon add_rounded, label 'Yeni Birim', onPressed → _add(context))
    değilse:
      yok
    body: !allowed ise:
      NoPermissionView
    değilse:
      ListenableBuilder:
        org = OrganizationStore.instance
        tickets = OperationsStore.instance.tickets
        departments = org.departments
        Center > ConstrainedBox(constraints maxWidth 720) > ListView(dolgu 18,4,18,96):
          AdminIntro('Talepler kategoriye göre ilgili birime yönlendirilir. Birime dokunarak taleplerini görebilirsiniz; kullanıcısı veya talebi olan birim silinemez.')
          · 14
          departments.isEmpty ise:
            AdminEmptyNotice(icon account_tree_outlined, title 'Henüz birim yok', message 'Yeni Birim düğmesiyle ilk birimi ekleyin.')
          her final name in departments için:
            Builder:
              members = org.users.where((u) => u.department == name).toList()
              managers = members.where((u) => u.role == UserRole.unitManager).length
              field = members.where((u) => u.role == UserRole.fieldTeam).length
              related = tickets.where((t) => responsibleDepartment(t) == name).toList()
              open = related.where((t) => t.status != OperationStatus.completed).length
              AdminCard(anahtar 'department-$name', icon account_tree_outlined, title name, subtitle '$managers yönetici · $field saha personeli · $open açık talep', onTap → Navigator.push(sayfa(ManagerRecordsPage(title: name, status: null, onlyOpen: false, department: name, user: user)))):
                trailing: IconButton(ipucu 'Birimi sil', icon delete_outline_rounded muted, onPressed → _remove(context, name, related.isNotEmpty))
            · 10
```
