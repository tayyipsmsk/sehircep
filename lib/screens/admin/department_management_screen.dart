// P-18.4 – Birimler ve ekipler

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/admin/admin_widgets.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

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
        backgroundColor: AppBrand.card,
        surfaceTintColor: Colors.transparent,
        title: adminDialogTitle('Yeni Birim'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                autofocus: true,
                onChanged: (value) => name = value,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Birim adı',
                  prefixIcon: Icon(Icons.account_tree_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Birim adı girin.'
                    : null,
              ),
              const SizedBox(height: 14),
              const SampleNote('Yeni birimin saha ekibi de aynı adı taşır.'),
            ],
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
            style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await OrganizationStore.instance.addDepartment(result);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(error ?? '$result birimi eklendi.')),
      );
  }

  Future<void> _remove(
    BuildContext context,
    String name,
    bool hasTickets,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppBrand.card,
        surfaceTintColor: Colors.transparent,
        title: adminDialogTitle('Birimi sil'),
        content: Text(
          '$name birimi silinsin mi? Kullanıcısı veya talebi olan birim '
          'silinemez.',
          style: const TextStyle(color: AppBrand.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await OrganizationStore.instance.removeDepartment(
      name,
      hasTickets: hasTickets,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? '$name birimi silindi.')));
  }

  @override
  Widget build(BuildContext context) {
    final allowed = user.can(Permission.manageDepartments);
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: screenAppBar('Birimler ve Ekipler'),
      floatingActionButton: allowed
          ? AdminAddButton(
              icon: Icons.add_rounded,
              label: 'Yeni Birim',
              onPressed: () => _add(context),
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
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 96),
                      children: [
                        const AdminIntro(
                          'Talepler kategoriye göre ilgili birime yönlendirilir. '
                          'Birime dokunarak taleplerini görebilirsiniz; '
                          'kullanıcısı veya talebi olan birim silinemez.',
                        ),
                        const SizedBox(height: 14),
                        if (departments.isEmpty)
                          const AdminEmptyNotice(
                            icon: Icons.account_tree_outlined,
                            title: 'Henüz birim yok',
                            message:
                                'Yeni Birim düğmesiyle ilk birimi ekleyin.',
                          ),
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
                                  .where(
                                    (t) => responsibleDepartment(t) == name,
                                  )
                                  .toList();
                              final open = related
                                  .where(
                                    (t) =>
                                        t.status != OperationStatus.completed,
                                  )
                                  .length;
                              return AdminCard(
                                key: ValueKey('department-$name'),
                                icon: Icons.account_tree_outlined,
                                title: name,
                                subtitle:
                                    '$managers yönetici · $field saha personeli · '
                                    '$open açık talep',
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ManagerRecordsPage(
                                      title: name,
                                      status: null,
                                      onlyOpen: false,
                                      department: name,
                                      user: user,
                                    ),
                                  ),
                                ),
                                trailing: IconButton(
                                  tooltip: 'Birimi sil',
                                  onPressed: () => _remove(
                                    context,
                                    name,
                                    related.isNotEmpty,
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppBrand.muted,
                                  ),
                                ),
                              );
                            },
                          ),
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
