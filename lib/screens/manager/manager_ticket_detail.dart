import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/manager/manager_widgets.dart';
import 'package:kentbag/widgets/app_surfaces.dart';
import 'package:kentbag/widgets/empty_state_view.dart';

/// Yönetici, birim yöneticisi ve gözlemcinin açtığı talep ayrıntısı. İşlem
/// düğmeleri ekranın altında sabit durur; görünürlükleri yetkiye bağlıdır.
class ManagerTicketDetail extends StatelessWidget {
  const ManagerTicketDetail({super.key, required this.id, required this.user});

  final String id;
  final AppUser user;

  /// Tüm talepleri görebilen kullanıcı her birime, birim yöneticisi yalnızca
  /// kendi birimine atama yapabilir.
  List<String> get _teams {
    final all = OrganizationStore.instance.departments;
    if (user.can(Permission.viewAllTickets)) return all;
    final own = user.department;
    return [if (own != null && all.contains(own)) own];
  }

  void _notify(BuildContext context, String message) {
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
              const SizedBox(height: 14),
              const SampleNote('Atama şimdilik yalnızca bu oturumda saklanır.'),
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
    if (team == null || !context.mounted) return;
    if (OperationsStore.instance.assign(id, team, by: user)) {
      _notify(context, 'Talep $team birimine atandı.');
    }
  }

  Future<void> _approve(BuildContext context) async {
    if (OperationsStore.instance.approve(id, by: user)) {
      _notify(context, 'Tamamlanma onaylandı; talep kapatıldı.');
    }
  }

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
    if (note == null || note.isEmpty || !context.mounted) return;
    if (OperationsStore.instance.returnForWork(id, note, by: user)) {
      _notify(context, 'Talep düzeltme notuyla ekibe geri gönderildi.');
    }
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
          _ActionButton.filled(
            icon: Icons.group_add_outlined,
            label: ticket.status == OperationStatus.assigned
                ? 'Ekibi Değiştir'
                : 'Ekip Görevlendir',
            onPressed: () => _assign(context, ticket),
          ),
        if (canReview && ticket.status == OperationStatus.awaitingApproval) ...[
          _ActionButton.filled(
            icon: Icons.check_circle_outline,
            label: 'Tamamlanmayı Onayla',
            onPressed: () => _approve(context),
          ),
          _ActionButton.outlined(
            icon: Icons.reply_outlined,
            label: 'Ekibe Geri Gönder',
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
                  _Header(ticket: ticket),
                  if (readOnly) ...[
                    const SizedBox(height: 12),
                    const _ReadOnlyNotice(),
                  ],
                  const SizedBox(height: 12),
                  _Section(
                    title: 'Talep Bilgileri',
                    children: _details(ticket),
                  ),
                  const SizedBox(height: 12),
                  _Section(
                    title: 'Ekip ve Süreç',
                    children: [
                      _ProcessSteps(status: ticket.status),
                      const SizedBox(height: 16),
                      _InfoLine(
                        icon: Icons.groups_outlined,
                        label: 'Görevli ekip',
                        value: ticket.assignedTeam.isEmpty
                            ? 'Henüz atanmadı'
                            : ticket.assignedTeam,
                      ),
                      if (ticket.staffNote.isNotEmpty)
                        _InfoLine(
                          icon: Icons.engineering_outlined,
                          label: 'Ekip notu',
                          value: ticket.staffNote,
                        ),
                      if (ticket.managerNote.isNotEmpty)
                        _InfoLine(
                          icon: Icons.note_alt_outlined,
                          label: 'Yönetici notu',
                          value: ticket.managerNote,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const SampleNote(
                    'Atama ve durum değişiklikleri şimdilik yalnızca bu oturumda saklanır.',
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: actions.isEmpty
            ? null
            : _ActionBar(children: actions),
      );
    },
  );

  List<Widget> _details(OperationTicket ticket) {
    final funeral = ticket.kind == OperationKind.funeral;
    return [
      if (funeral)
        _InfoLine(
          icon: Icons.confirmation_number_outlined,
          label: 'Talep kodu',
          value: ticket.id.startsWith('funeral-')
              ? ticket.id.substring('funeral-'.length)
              : ticket.id,
        ),
      _InfoLine(
        icon: Icons.location_on_outlined,
        label: 'Konum',
        value: ticket.address,
      ),
      _InfoLine(
        icon: Icons.description_outlined,
        label: 'Açıklama',
        value: ticket.description.isEmpty
            ? 'Açıklama eklenmemiş.'
            : ticket.description,
      ),
      _InfoLine(
        icon: Icons.calendar_today_outlined,
        label: 'Oluşturulma',
        value: operationDate(ticket.createdAt),
      ),
      if (!funeral && ticket.previousReportTitle?.trim().isNotEmpty == true)
        _InfoLine(
          icon: Icons.history_rounded,
          label: 'Önceki bildirim',
          value: ticket.previousReportTitle!,
        ),
      if (!funeral) ...[
        const _InfoLine(
          icon: Icons.photo_outlined,
          label: 'Fotoğraf',
          value: 'Bu kayıtta fotoğraf verisi tutulmuyor.',
        ),
        const _InfoLine(
          icon: Icons.my_location_outlined,
          label: 'Koordinat',
          value: 'Bu kayıtta koordinat verisi tutulmuyor.',
        ),
      ],
      if (ticket.services.isNotEmpty)
        _InfoLine(
          icon: Icons.checklist_rounded,
          label: 'Talep edilen hizmetler',
          value: ticket.services.join(' · '),
        ),
      if (funeral && ticket.deceasedName.isNotEmpty)
        _InfoLine(
          icon: Icons.person_outline,
          label: 'Vefat eden kişi',
          value: ticket.deceasedName,
        ),
      if (funeral && ticket.relationship.isNotEmpty)
        _InfoLine(
          icon: Icons.family_restroom_outlined,
          label: 'Yakınlık derecesi',
          value: ticket.relationship,
        ),
      if (funeral && ticket.locationType.isNotEmpty)
        _InfoLine(
          icon: Icons.home_work_outlined,
          label: 'Bulunduğu yer',
          value: ticket.locationType,
        ),
      if (funeral && ticket.tentAddress.isNotEmpty)
        _InfoLine(
          icon: Icons.location_city_outlined,
          label: 'Taziye çadırı adresi',
          value: ticket.tentAddress,
        ),
      if (funeral && ticket.tentDetails.isNotEmpty)
        _InfoLine(
          icon: Icons.event_seat_outlined,
          label: 'Çadır / sandalye bilgisi',
          value: ticket.tentDetails,
        ),
      if (funeral && ticket.contactName.isNotEmpty)
        _InfoLine(
          icon: Icons.person_outline,
          label: 'Başvuran',
          value: ticket.contactName,
        ),
      if (funeral && ticket.contactPhone.isNotEmpty)
        _InfoLine(
          icon: Icons.phone_outlined,
          label: 'İletişim',
          value: ticket.contactPhone,
        ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.ticket});

  final OperationTicket ticket;

  @override
  Widget build(BuildContext context) {
    final funeral = ticket.kind == OperationKind.funeral;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintedIcon(operationIcon(ticket), size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.title,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      funeral ? 'Cenaze & Defin Talebi' : ticket.category,
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OperationStatusBadge(ticket.status),
              if (ticket.isSample)
                const OperationSampleTag(label: 'Örnek kayıt'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Alındı → Atandı → İşlemde → Onayda → Tamamlandı adımları.
class _ProcessSteps extends StatelessWidget {
  const _ProcessSteps({required this.status});

  final OperationStatus status;

  static const _labels = [
    'Alındı',
    'Atandı',
    'İşlemde',
    'Onayda',
    'Tamamlandı',
  ];

  @override
  Widget build(BuildContext context) {
    final current = status.index;
    final finished = status == OperationStatus.completed;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _labels.length; i++)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: 24,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == 0
                              ? Colors.transparent
                              : i <= current
                              ? AppBrand.primary
                              : AppBrand.cardBorder,
                        ),
                      ),
                      _StepDot(
                        done: i < current || finished,
                        current: i == current && !finished,
                        color: operationStatusColor(status),
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == _labels.length - 1
                              ? Colors.transparent
                              : i < current
                              ? AppBrand.primary
                              : AppBrand.cardBorder,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      color: i <= current ? AppBrand.ink : AppBrand.muted,
                      fontSize: 11.5,
                      fontWeight: i == current
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.done,
    required this.current,
    required this.color,
  });

  final bool done;
  final bool current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (done) {
      return const CircleAvatar(
        radius: 11,
        backgroundColor: AppBrand.primary,
        child: Icon(Icons.check_rounded, size: 14, color: Colors.white),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: current ? color : AppBrand.card,
        border: Border.all(
          color: current ? color : AppBrand.cardBorder,
          width: 2,
        ),
      ),
      child: current
          ? const Icon(Icons.circle, size: 8, color: Colors.white)
          : null,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppBrand.primaryDark, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppBrand.muted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppBrand.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ReadOnlyNotice extends StatelessWidget {
  const _ReadOnlyNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppBrand.softTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const Row(
      children: [
        Icon(Icons.visibility_outlined, color: AppBrand.primaryDark, size: 20),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Bu rol yalnızca görüntüleme yetkisine sahiptir; talepte değişiklik yapamaz.',
            style: TextStyle(color: AppBrand.ink, fontSize: 12.5, height: 1.3),
          ),
        ),
      ],
    ),
  );
}

/// Ekranın altında sabit duran işlem düğmeleri.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppBrand.card,
      border: Border(top: BorderSide(color: AppBrand.cardBorder)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              children[i],
            ],
          ],
        ),
      ),
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton.filled({
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : outlined = false;

  const _ActionButton.outlined({
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : outlined = true;

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    const size = Size.fromHeight(50);
    const text = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
    return outlined
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              shape: shape,
              foregroundColor: AppBrand.primaryDark,
              side: const BorderSide(color: AppBrand.cardBorder),
              textStyle: text,
            ),
            icon: Icon(icon),
            label: Text(label),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: size,
              shape: shape,
              backgroundColor: AppBrand.primary,
              textStyle: text,
            ),
            icon: Icon(icon),
            label: Text(label),
          );
  }
}
