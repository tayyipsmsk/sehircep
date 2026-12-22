import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/providers/session_store.dart' show initialsOf;
import 'package:sehircep/screens/admin/admin_widgets.dart';
import 'package:sehircep/services/auth_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

const _passiveColor = Color(0xFFB3261E);

/// Kullanıcı listesi: arama, role göre filtre, yeni kullanıcı ekleme.
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key, required this.user});
  final AppUser user;

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _search = TextEditingController();
  String _query = '';
  UserRole? _roleFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openForm([AppUser? editing]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => UserFormScreen(actor: widget.user, editing: editing),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final allowed = widget.user.can(Permission.manageUsers);
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: screenAppBar('Kullanıcılar'),
      floatingActionButton: allowed
          ? AdminAddButton(
              icon: Icons.person_add_alt_1_rounded,
              label: 'Yeni Kullanıcı',
              onPressed: _openForm,
            )
          : null,
      body: !allowed
          ? const NoPermissionView()
          : ListenableBuilder(
              listenable: OrganizationStore.instance,
              builder: (context, _) {
                final all = OrganizationStore.instance.users;
                final text = searchKey(_query);
                final users = all.where((u) {
                  if (_roleFilter != null && u.role != _roleFilter) {
                    return false;
                  }
                  return text.isEmpty ||
                      searchKey('${u.name} ${u.email} ${u.department ?? ''}')
                          .contains(text);
                }).toList();
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 96),
                      children: [
                        TextField(
                          controller: _search,
                          onChanged: (value) => setState(() => _query = value),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Ad, e-posta veya birim ara',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Aramayı temizle',
                                    onPressed: () {
                                      _search.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                            isDense: true,
                            filled: true,
                            fillColor: AppBrand.card,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppBrand.cardBorder,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final role in <UserRole?>[
                                null,
                                ...UserRole.values,
                              ])
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: AppChoiceChip(
                                    key: ValueKey(
                                      'role-filter-${role?.name ?? 'all'}',
                                    ),
                                    label:
                                        '${role?.label ?? 'Tümü'} '
                                        '(${role == null ? all.length : all.where((u) => u.role == role).length})',
                                    selected: _roleFilter == role,
                                    onSelected: () =>
                                        setState(() => _roleFilter = role),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '${users.length} kullanıcı',
                          style: const TextStyle(
                            color: AppBrand.muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (users.isEmpty)
                          const AdminEmptyNotice(
                            icon: Icons.person_search_outlined,
                            title: 'Kullanıcı bulunamadı',
                            message: 'Aramayı veya rol seçimini değiştirmeyi deneyin.',
                          )
                        else
                          for (final u in users) ...[
                            _UserTile(user: u, onTap: () => _openForm(u)),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.onTap});
  final AppUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      key: ValueKey('user-${user.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        child: Row(
          children: [
            AdminIcon(roleIcon(user.role), color: roleColor(user.role)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      color: user.active ? AppBrand.ink : AppBrand.muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      RoleBadge(user.role),
                      if (user.department != null) AdminTag(user.department!),
                      if (!user.active)
                        const AdminTag('Pasif', color: _passiveColor),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
          ],
        ),
      ),
    ),
  );
}

/// Kullanıcı ekleme ve düzenleme formu: ad, e-posta, rol, birim, aktiflik.
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, required this.actor, this.editing});
  final AppUser actor;
  final AppUser? editing;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _email = TextEditingController(text: widget.editing?.email);
  late UserRole _role = widget.editing?.role ?? UserRole.fieldTeam;
  late String? _department = widget.editing?.department;
  late bool _active = widget.editing?.active ?? true;
  bool _busy = false;
  bool _sendingReset = false;

  bool get _isNew => widget.editing == null;
  bool get _isSelf => widget.editing?.id == widget.actor.id;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final store = OrganizationStore.instance;
    final draft = AppUser(
      id: widget.editing?.id ?? '',
      name: _name.text,
      email: _email.text,
      role: _role,
      department: _role.needsDepartment ? _department : null,
      active: _active,
    );
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final error = _isNew
        ? await store.addUser(draft)
        : await store.updateUser(draft);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isNew
              ? 'Kullanıcı oluşturuldu. Şifresini belirlemesi için '
                    '${draft.email.trim().toLowerCase()} adresine e-posta '
                    'gönderildi.'
              : 'Kullanıcı bilgileri güncellendi.',
        ),
      ),
    );
  }

  /// Kişi şifresini unutursa ya da ilk e-postayı kaybederse yeni bağlantı.
  Future<void> _sendPasswordLink() async {
    final email = widget.editing!.email;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    setState(() => _sendingReset = true);
    String message;
    try {
      await AuthService.instance.sendPasswordReset(email);
      message = '$email adresine şifre belirleme bağlantısı gönderildi.';
    } on AppFailure catch (failure) {
      message = failure.message;
    }
    if (!mounted) return;
    setState(() => _sendingReset = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final departments = OrganizationStore.instance.departments;
    if (_department != null && !departments.contains(_department)) {
      _department = null;
    }
    final editing = widget.editing;
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: screenAppBar(_isNew ? 'Yeni Kullanıcı' : 'Kullanıcıyı Düzenle'),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                children: [
                  AppPanel(
                    child: Row(
                      children: [
                        editing == null
                            ? const TintedIcon(Icons.person_add_alt_1_rounded)
                            : CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color(0xFFD9E5E5),
                                child: Text(
                                  initialsOf(editing.name),
                                  style: const TextStyle(
                                    color: AppBrand.primaryDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                editing?.name ?? 'Yeni hesap',
                                style: const TextStyle(
                                  color: AppBrand.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                editing?.email ?? 'Rolüne göre yetkileri otomatik belirlenir.',
                                style: const TextStyle(
                                  color: AppBrand.muted,
                                  fontSize: 12.5,
                                ),
                              ),
                              if (editing != null) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    RoleBadge(editing.role),
                                    if (!editing.active)
                                      const AdminTag(
                                        'Pasif',
                                        color: _passiveColor,
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const AdminSectionTitle('Kişi bilgileri'),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ad soyad',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ad soyad girin.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('user-email-field'),
                    controller: _email,
                    readOnly: !_isNew,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'E-posta adresi',
                      prefixIcon: const Icon(Icons.mail_outline_rounded),
                      suffixIcon: _isNew
                          ? null
                          : const Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: AppBrand.muted,
                            ),
                      helperText: _isNew
                          ? 'Kişi bu adrese gelen bağlantıyla şifresini belirler.'
                          : 'Giriş adresi değiştirilemez.',
                    ),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Geçerli bir e-posta adresi girin.'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  const AdminSectionTitle('Rol ve birim'),
                  DropdownButtonFormField<UserRole>(
                    key: const ValueKey('user-role-field'),
                    initialValue: _role,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Rol',
                      prefixIcon: Icon(Icons.verified_user_outlined),
                    ),
                    items: [
                      for (final role in UserRole.values)
                        DropdownMenuItem(value: role, child: Text(role.label)),
                    ],
                    onChanged: _isSelf
                        ? null
                        : (value) {
                            if (value != null) setState(() => _role = value);
                          },
                  ),
                  if (_role.needsDepartment) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('user-department-field'),
                      initialValue: _department,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: _role == UserRole.unitManager
                            ? 'Yönettiği birim'
                            : 'Bağlı olduğu ekip',
                        prefixIcon: const Icon(Icons.account_tree_outlined),
                      ),
                      items: [
                        for (final d in departments)
                          DropdownMenuItem(
                            value: d,
                            child: Text(d, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      validator: (v) => v == null ? 'Birim seçin.' : null,
                      onChanged: (value) => setState(() => _department = value),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: roleColor(_role).withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          roleIcon(_role),
                          color: roleColor(_role),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _role.description,
                            style: const TextStyle(
                              color: AppBrand.ink,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const AdminSectionTitle('Hesap durumu'),
                  Material(
                    color: AppBrand.card,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppBrand.cardBorder),
                    ),
                    child: SwitchListTile(
                      key: const ValueKey('user-active-switch'),
                      value: _active,
                      onChanged: _isSelf
                          ? null
                          : (value) => setState(() => _active = value),
                      title: const Text(
                        'Hesap aktif',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        _isSelf
                            ? 'Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.'
                            : 'Pasif kullanıcılar uygulamaya giriş yapamaz.',
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  AdminPrimaryButton(
                    label: _isNew ? 'Kullanıcı Oluştur' : 'Kaydet',
                    icon: _isNew
                        ? Icons.person_add_alt_1_rounded
                        : Icons.check_rounded,
                    busy: _busy,
                    onPressed: _save,
                  ),
                  if (!_isNew) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      key: const ValueKey('user-password-link'),
                      onPressed: _sendingReset ? null : _sendPasswordLink,
                      icon: _sendingReset
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.mark_email_read_outlined),
                      label: const Text('Şifre belirleme bağlantısı gönder'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SampleNote(
                    _isNew
                        ? 'Hesap açılınca kişiye şifresini belirlemesi için '
                              'e-posta gider; yönetici şifreyi görmez.'
                        : 'Değişiklikler kaydedilir ve kişinin bir sonraki '
                              'girişinde geçerli olur.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
