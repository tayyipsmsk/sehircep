import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_widgets.dart';

/// Belediye birimleri ve her birimin yöneticisi, saha ekibi ve açık talepleri.
/// Şimdilik her birimin tek bir saha ekibi vardır; ekip adı birim adıdır.
class DepartmentManagementScreen extends StatelessWidget {
  const DepartmentManagementScreen({super.key, required this.user});
  final AppUser user;

  Future<void> _add(BuildContext context) async {
    var name = '';
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Birim'),
        content: Form(
          key: formKey,
          child: TextFormField(
            autofocus: true,
            onChanged: (value) => name = value,
            decoration: const InputDecoration(labelText: 'Birim adı'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Birim adı girin.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, name.trim());
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    final error = OrganizationStore.instance.addDepartment(result);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '$result birimi eklendi.')));
  }

  Future<void> _remove(
    BuildContext context,
    String name,
    bool hasTickets,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Birimi sil'),
        content: Text('$name birimi silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final error = OrganizationStore.instance.removeDepartment(
      name,
      hasTickets: hasTickets,
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '$name birimi silindi.')));
  }

  @override
  Widget build(BuildContext context) {
    final allowed = user.can(Permission.manageDepartments);
    return Scaffold(
      backgroundColor: adminPage,
      appBar: AppBar(
        backgroundColor: adminPage,
        title: const Text('Birimler ve Ekipler'),
      ),
      floatingActionButton: allowed
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              backgroundColor: adminTeal,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Yeni Birim'),
            )
          : null,
      body: !allowed
          ? const NoPermissionView()
          : ListenableBuilder(
              listenable: Listenable.merge([
                OrganizationStore.instance,
                OperationsStore.instance,
              ]),
              builder: (context, _) {
                final org = OrganizationStore.instance;
                final tickets = OperationsStore.instance.tickets;
                final departments = org.departments;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
                  children: [
                    const Text(
                      'Talepler kategoriye göre ilgili birime yönlendirilir. '
                      'Kullanıcısı veya talebi olan birim silinemez.',
                      style: TextStyle(color: adminMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    if (departments.isEmpty)
                      const AdminEmptyNotice('Henüz birim tanımlanmamış.'),
                    for (final name in departments) ...[
                      Builder(
                        builder: (context) {
                          final members = org.users
                              .where((u) => u.department == name)
                              .toList();
                          final managers = members
                              .where((u) => u.role == UserRole.unitManager)
                              .length;
                          final field = members
                              .where((u) => u.role == UserRole.fieldTeam)
                              .length;
                          final related = tickets
                              .where((t) => responsibleDepartment(t) == name)
                              .toList();
                          final open = related
                              .where(
                                (t) => t.status != OperationStatus.completed,
                              )
                              .length;
                          return AdminCard(
                            key: ValueKey('department-$name'),
                            icon: Icons.account_tree_outlined,
                            title: name,
                            subtitle:
                                '$managers yönetici · $field saha personeli · '
                                '$open açık talep',
                            trailing: IconButton(
                              tooltip: 'Birimi sil',
                              onPressed: () =>
                                  _remove(context, name, related.isNotEmpty),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: adminMuted,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
    );
  }
}
