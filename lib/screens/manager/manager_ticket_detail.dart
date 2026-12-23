import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Yönetici, birim yöneticisi ve gözlemcinin açtığı talep ayrıntısı. İşlem
/// düğmeleri ekranın altında sabit durur; görünürlükleri yetkiye bağlıdır.
class ManagerTicketDetail extends StatefulWidget {
  const ManagerTicketDetail({super.key, required this.id, required this.user});

  final String id;
  final AppUser user;

  @override
  State<ManagerTicketDetail> createState() => _ManagerTicketDetailState();
}

class _ManagerTicketDetailState extends State<ManagerTicketDetail> {
  String get id => widget.id;
  AppUser get user => widget.user;

  /// Bir işlem kaydedilirken düğmeler kapalıdır.
  bool _busy = false;

  Future<void> _run(
    Future<String?> Function() action, {
    required String success,
  }) async {
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    _notify(error ?? success);
  }

  /// Tüm talepleri görebilen kullanıcı her birime, birim yöneticisi yalnızca
  /// kendi birimine atama yapabilir.
  List<String> get _teams {
    final all = OrganizationStore.instance.departments;
    if (user.can(Permission.viewAllTickets)) return all;
    final own = user.department;
    return [if (own != null && all.contains(own)) own];
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _assign(BuildContext context, OperationTicket ticket) async {
    final teams = _teams;
    if (teams.isEmpty) return;
    final suggested = suggestedDepartment(ticket);
    var selected = teams.contains(ticket.assignedTeam)
        ? ticket.assignedTeam
        : teams.contains(suggested)
        ? suggested
        : teams.first;
    final team = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppBrand.card,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'Ekip Görevlendir',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Talebin kategorisine göre önerilen birim seçili gelir; gerekirse değiştirebilirsiniz.',
                style: TextStyle(color: AppBrand.muted, height: 1.4),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selected,
                decoration: InputDecoration(
                  labelText: 'Görevli birim',
                  prefixIcon: const Icon(Icons.groups_outlined),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppBrand.fieldBorder),
                  ),
                ),
                isExpanded: true,
                items: [
                  for (final item in teams)
                    DropdownMenuItem(
                      value: item,
                      child: Text(
                        item,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => selected = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, selected),
              style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
              child: const Text('Ekip Ata'),
            ),
          ],
        ),
      ),
    );
    if (team == null || !mounted) return;
    await _run(
      () => OperationsStore.instance.assign(id, team, by: user),
      success: 'Talep $team birimine atandı.',
    );
  }

  Future<void> _approve() => _run(
    () => OperationsStore.instance.approve(id, by: user),
    success: 'Tamamlanma onaylandı; talep kapatıldı.',
  );

  Future<void> _returnForWork(BuildContext context) async {
    var noteText = '';
    final formKey = GlobalKey<FormState>();
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppBrand.card,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Ekibe Geri Gönder',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            onChanged: (value) => noteText = value,
            maxLines: 3,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Düzeltme notu girin.'
                : null,
            decoration: InputDecoration(
              labelText: 'Düzeltme notu',
              hintText: 'Ekibin neyi tamamlaması gerektiğini yazın.',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppBrand.fieldBorder),
              ),
            ),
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
                Navigator.pop(ctx, noteText.trim());
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
            child: const Text('Geri Gönder'),
          ),
        ],
      ),
    );
    if (note == null || note.isEmpty || !mounted) return;
    await _run(
      () => OperationsStore.instance.returnForWork(id, note, by: user),
      success: 'Talep düzeltme notuyla ekibe geri gönderildi.',
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      OperationsStore.instance,
      AccessControl.instance,
    ]),
    builder: (context, _) {
      final matches = OperationsStore.instance
          .ticketsFor(user)
          .where((t) => t.id == id);
      if (matches.isEmpty) {
        return Scaffold(
          backgroundColor: AppBrand.background,
          appBar: screenAppBar('Talep Detayı'),
          body: const Center(
            child: EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Talep bulunamadı.',
              message:
                  'Kayıt kaldırılmış ya da artık yetkiniz dışında olabilir.',
            ),
          ),
        );
      }
      final ticket = matches.first;
      final canAssign = canActOnTicket(user, ticket, Permission.assignTickets);
      final canReview = canActOnTicket(user, ticket, Permission.reviewTickets);
      final readOnly =
          !user.can(Permission.assignTickets) &&
          !user.can(Permission.reviewTickets);
      final actions = <Widget>[
        if (!readOnly &&
            canAssign &&
            (ticket.status == OperationStatus.received ||
                ticket.status == OperationStatus.assigned))
          OperationActionButton.filled(
            icon: Icons.group_add_outlined,
            label: ticket.status == OperationStatus.assigned
                ? 'Ekibi Değiştir'
                : 'Ekip Görevlendir',
            busy: _busy,
            onPressed: () => _assign(context, ticket),
          ),
        if (canReview && ticket.status == OperationStatus.awaitingApproval) ...[
          OperationActionButton.filled(
            icon: Icons.check_circle_outline,
            label: 'Tamamlanmayı Onayla',
            busy: _busy,
            onPressed: _approve,
          ),
          OperationActionButton.outlined(
            icon: Icons.reply_outlined,
            label: 'Ekibe Geri Gönder',
            busy: _busy,
            onPressed: () => _returnForWork(context),
          ),
        ],
      ];
      return Scaffold(
        backgroundColor: AppBrand.background,
        appBar: screenAppBar('Talep Detayı'),
        body: SafeArea(
          top: false,
          bottom: actions.isEmpty,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  OperationTicketHeader(ticket: ticket),
                  if (readOnly) ...[
                    const SizedBox(height: 12),
                    const OperationNotice(
                      icon: Icons.visibility_outlined,
                      text: 'Bu rol yalnızca görüntüleme yetkisine sahiptir; talepte değişiklik yapamaz.',
                    ),
                  ],
                  const SizedBox(height: 12),
                  OperationSection(
                    title: 'Talep Bilgileri',
                    children: operationDetailLines(ticket),
                  ),
                  if (ticket.kind == OperationKind.infrastructure) ...[
                    const SizedBox(height: 12),
                    OperationMediaSection(ticket: ticket),
                  ],
                  const SizedBox(height: 12),
                  OperationSection(
                    title: 'Ekip ve Süreç',
                    children: [
                      OperationProcessSteps(status: ticket.status),
                      const SizedBox(height: 16),
                      OperationInfoLine(
                        icon: Icons.groups_outlined,
                        label: 'Görevli ekip',
                        value: ticket.assignedTeam.isEmpty
                            ? 'Henüz atanmadı'
                            : ticket.assignedTeam,
                      ),
                      if (ticket.staffNote.isNotEmpty)
                        OperationInfoLine(
                          icon: Icons.engineering_outlined,
                          label: 'Ekip notu',
                          value: ticket.staffNote,
                        ),
                      if (ticket.managerNote.isNotEmpty)
                        OperationInfoLine(
                          icon: Icons.note_alt_outlined,
                          label: 'Yönetici notu',
                          value: ticket.managerNote,
                        ),
                    ],
                  ),
                  if (ticket.status == OperationStatus.awaitingApproval &&
                      canReview) ...[
                    const SizedBox(height: 14),
                    const SampleNote(
                      'Onayladığınızda ekip notu ve çalışma fotoğrafı vatandaşa gösterilir.',
                    ),
                  ],
                  if (ticket.kind == OperationKind.funeral) ...[
                    const SizedBox(height: 14),
                    const SampleNote(funeralSessionNote),
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: actions.isEmpty
            ? null
            : OperationActionBar(children: actions),
      );
    },
  );
}
