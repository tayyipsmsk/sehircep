import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/screens/field/field_task_list.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/screens/staff/staff_shell.dart';

/// Saha ekibinin paneli. Ana sayfa, görevlinin şu an üzerinde çalıştığı ya
/// da sıradaki görevini öne çıkarır; Görevlerim sekmesi ekibe atanan tüm
/// görevleri, Hesabım sekmesi yetkilerini gösterir.
class FieldTeamPanel extends StatelessWidget {
  const FieldTeamPanel({super.key, required this.user, required this.onLogout});

  final AppUser user;
  final ValueChanged<BuildContext> onLogout;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      OperationsStore.instance,
      AccessControl.instance,
    ]),
    builder: (context, _) {
      final tasks = fieldTasksFor(user);
      final waiting = tasks
          .where((t) => t.status == OperationStatus.assigned)
          .length;
      return StaffShell(
        user: user,
        tabs: [
          StaffTab(
            icon: Icons.home_rounded,
            label: 'Ana sayfa',
            builder: (context, select) => _FieldHome(
              user: user,
              tasks: tasks,
              onAllTasks: () => select(1),
            ),
          ),
          StaffTab(
            icon: Icons.assignment_outlined,
            label: 'Görevlerim',
            badge: waiting,
            builder: (context, _) => FieldTaskListView(
              user: user,
              title: 'Görevlerim',
              intro: user.department == null
                  ? 'Tüm ekiplere atanan görevler'
                  : '${user.department} ekibine atanan görevler',
            ),
          ),
          StaffTab(
            icon: Icons.person_outline_rounded,
            label: 'Hesabım',
            builder: (context, _) =>
                StaffAccountView(user: user, onLogout: onLogout),
          ),
        ],
      );
    },
  );
}

class _FieldHome extends StatelessWidget {
  const _FieldHome({
    required this.user,
    required this.tasks,
    required this.onAllTasks,
  });

  final AppUser user;
  final List<OperationTicket> tasks;
  final VoidCallback onAllTasks;

  int _count(FieldTaskGroup group) =>
      tasks.where((t) => group.includes(t.status)).length;

  void _showGroup(BuildContext context, FieldTaskGroup group) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FieldTaskListPage(group: group, user: user),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    final byId = {for (final t in tasks) t.id: t};
    final history = store.fieldActivities
        .where((a) => byId.containsKey(a.ticketId))
        .toList();
    final recent = history.take(5).toList();
    // Önce en son üzerinde çalışılan görev; yoksa başlanmayı bekleyen görev.
    final inProgress = [
      for (final a in history)
        if (byId[a.ticketId]!.status == OperationStatus.inProgress)
          byId[a.ticketId]!,
      ...tasks.where((t) => t.status == OperationStatus.inProgress),
    ];
    final next =
        tasks.where((t) => t.status == OperationStatus.assigned).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final focus = inProgress.firstOrNull ?? next.firstOrNull;

    final media = MediaQuery.of(context);
    // Kısa ekranda ya da büyük yazıda sayfanın tamamı kayar; normalde
    // üst bölüm sabit kalır, yalnızca son işlemler kendi alanında kayar.
    final short = media.size.height / media.textScaler.scale(1) < 640;

    final top = <Widget>[
      const SizedBox(height: 4),
      StaffGreeting(
        user: user,
        showDate: !short,
        badge: StaffInfoBadge(
          icon: Icons.engineering_outlined,
          title: user.department ?? 'Tüm ekipler',
          subtitle: 'Ekibiniz',
        ),
      ),
      SizedBox(height: short ? 12 : 18),
      _FocusTaskCard(
        ticket: focus,
        compact: short,
        onOpen: () {
          if (focus != null) openFieldTask(context, focus, user);
        },
      ),
      SizedBox(height: short ? 10 : 14),
      StaffStatusStrip(
        title: 'Görev durumu',
        compact: short,
        items: [
          for (final (group, color) in [
            (FieldTaskGroup.active, AppBrand.primaryDark),
            (
              FieldTaskGroup.approval,
              operationStatusColor(OperationStatus.awaitingApproval),
            ),
            (
              FieldTaskGroup.done,
              operationStatusColor(OperationStatus.completed),
            ),
          ])
            StaffStatusItem(
              key: ValueKey('field-group-${group.name}'),
              label: group.label,
              value: _count(group),
              color: color,
              onTap: () => _showGroup(context, group),
            ),
        ],
      ),
      SizedBox(height: short ? 12 : 18),
      StaffSectionHeading(
        'Son İşlemler',
        action: 'Tüm Görevler',
        onAction: onAllTasks,
      ),
      const SizedBox(height: 6),
    ];

    Widget card(int index) {
      final activity = recent[index];
      final ticket = byId[activity.ticketId]!;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OperationActivityCard(
          key: ValueKey('field-activity-$index'),
          activity: activity,
          ticket: ticket,
          onTap: () => openFieldTask(context, ticket, user),
        ),
      );
    }

    const empty = OperationEmptyNotice('Henüz görev işlemi bulunmuyor.');
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: short
            ? ListView(
                key: const ValueKey('field-home-scroll'),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                children: [
                  ...top,
                  if (recent.isEmpty)
                    empty
                  else
                    for (var i = 0; i < recent.length; i++) card(i),
                ],
              )
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...top,
                    Expanded(
                      child: recent.isEmpty
                          ? const Align(
                              alignment: Alignment.topCenter,
                              child: empty,
                            )
                          : ListView.builder(
                              key: const ValueKey('field-recent'),
                              padding: const EdgeInsets.only(bottom: 12),
                              itemCount: recent.length,
                              itemBuilder: (context, i) => card(i),
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Görevlinin şu anki ya da sıradaki görevi; yoksa boş durum.
class _FocusTaskCard extends StatelessWidget {
  const _FocusTaskCard({
    required this.ticket,
    required this.compact,
    required this.onOpen,
  });

  final OperationTicket? ticket;
  final bool compact;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final ticket = this.ticket;
    final working = ticket?.status == OperationStatus.inProgress;
    final soft = Colors.white.withValues(alpha: .84);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppBrand.primaryDark, AppBrand.primary],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('field-current'),
          onTap: ticket == null ? null : onOpen,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: EdgeInsets.all(compact ? 14 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        ticket == null
                            ? Icons.task_alt_rounded
                            : operationIcon(ticket),
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ticket == null
                                ? 'Bekleyen göreviniz yok'
                                : working
                                ? 'Şu anki göreviniz'
                                : 'Sıradaki göreviniz',
                            style: ticket == null
                                ? const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  )
                                : TextStyle(
                                    color: soft,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ticket?.title ??
                                'Yeni görev atandığında burada görünecek.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: ticket == null
                                ? TextStyle(color: soft, fontSize: 12.5)
                                : const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (ticket != null) ...[
                  SizedBox(height: compact ? 8 : 10),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: soft),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          ticket.address.isEmpty
                              ? 'Adres belirtilmedi'
                              : ticket.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: soft, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                  if (fieldTaskReturned(ticket)) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE7B8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.reply_rounded,
                              size: 14,
                              color: fieldReturnColor,
                            ),
                            SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Yönetici düzeltme istedi',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: fieldReturnColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: compact ? 10 : 14),
                  FilledButton.icon(
                    onPressed: onOpen,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppBrand.primaryDark,
                      minimumSize: Size.fromHeight(compact ? 40 : 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: Icon(
                      working
                          ? Icons.arrow_forward_rounded
                          : Icons.assignment_outlined,
                    ),
                    label: Text(working ? 'Göreve Devam Et' : 'Görevi İncele'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
