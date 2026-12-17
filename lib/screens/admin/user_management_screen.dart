import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_widgets.dart';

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
      backgroundColor: adminPage,
      appBar: AppBar(
        backgroundColor: adminPage,
        title: const Text('Kullanıcılar'),
      ),
      floatingActionButton: allowed
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              backgroundColor: adminTeal,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Yeni Kullanıcı'),
            )
          : null,
      body: !allowed
          ? const NoPermissionView()
          : ListenableBuilder(
              listenable: OrganizationStore.instance,
              builder: (context, _) {
                final text = _query.trim().toLowerCase();
                final users = OrganizationStore.instance.users.where((u) {
                  if (_roleFilter != null && u.role != _roleFilter) {
                    return false;
                  }
                  return text.isEmpty ||
                      '${u.name} ${u.email} ${u.department ?? ''}'
                          .toLowerCase()
                          .contains(text);
                }).toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
                  children: [
                    TextField(
                      controller: _search,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: 'Ad, e-posta veya birim ara',
                        prefixIcon: const Icon(Icons.search_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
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
                              child: ChoiceChip(
                                label: Text(role?.label ?? 'Tümü'),
                                selected: _roleFilter == role,
                                onSelected: (_) =>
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
                        color: adminMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (users.isEmpty)
                      const AdminEmptyNotice(
                        'Bu filtrelere uygun kullanıcı bulunamadı.',
                      )
                    else
                      for (final u in users) ...[
                        _UserTile(user: u, onTap: () => _openForm(u)),
                        const SizedBox(height: 10),
                      ],
                  ],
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
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      key: ValueKey('user-${user.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: roleColor(user.role).withValues(alpha: .12),
              foregroundColor: roleColor(user.role),
              child: Icon(roleIcon(user.role), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      color: user.active ? adminInk : adminMuted,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: const TextStyle(color: adminMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      RoleBadge(user.role),
                      if (user.department != null)
                        _Tag(user.department!, adminTeal),
                      if (!user.active) const _Tag('Pasif', Color(0xFFB04545)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: adminMuted),
          ],
        ),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      border: Border.all(color: color.withValues(alpha: .35)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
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

  bool get _isNew => widget.editing == null;
  bool get _isSelf => widget.editing?.id == widget.actor.id;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final store = OrganizationStore.instance;
    final draft = AppUser(
      id: widget.editing?.id ?? '',
      name: _name.text,
      email: _email.text,
      role: _role,
      department: _role.needsDepartment ? _department : null,
      active: _active,
    );
    final error = _isNew ? store.addUser(draft) : store.updateUser(draft);
    final messenger = ScaffoldMessenger.of(context);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _isNew
              ? 'Kullanıcı oluşturuldu.'
              : 'Kullanıcı bilgileri güncellendi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final departments = OrganizationStore.instance.departments;
    if (_department != null && !departments.contains(_department)) {
      _department = null;
    }
    return Scaffold(
      backgroundColor: adminPage,
      appBar: AppBar(
        backgroundColor: adminPage,
        title: Text(_isNew ? 'Yeni Kullanıcı' : 'Kullanıcıyı Düzenle'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                children: [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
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
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-posta adresi',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Geçerli bir e-posta adresi girin.'
                        : null,
                  ),
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 8),
                  Text(
                    _role.description,
                    style: const TextStyle(color: adminMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: SwitchListTile(
                      key: const ValueKey('user-active-switch'),
                      value: _active,
                      onChanged: _isSelf
                          ? null
                          : (value) => setState(() => _active = value),
                      title: const Text('Hesap aktif'),
                      subtitle: Text(
                        _isSelf
                            ? 'Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.'
                            : 'Pasif kullanıcılar uygulamaya giriş yapamaz.',
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: adminTeal,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(_isNew ? 'Kullanıcı Oluştur' : 'Kaydet'),
                    ),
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
