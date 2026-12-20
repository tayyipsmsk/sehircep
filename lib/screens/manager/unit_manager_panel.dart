import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/core/theme/app_brand.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/screens/manager/manager_records_page.dart';
import 'package:kentbag/screens/manager/manager_ticket_detail.dart';
import 'package:kentbag/screens/manager/manager_widgets.dart';
import 'package:kentbag/screens/staff/staff_shell.dart';

/// Birim Yöneticisinin paneli. Ana sayfa, biriminde ondan iş bekleyen
/// vatandaş taleplerini (ekip ataması ve tamamlanma onayı) öne çıkarır;
/// Talepler sekmesi birimin tüm kayıtlarını, Hesabım sekmesi yetkilerini
/// gösterir.
class UnitManagerPanel extends StatelessWidget {
  const UnitManagerPanel({
    super.key,
    required this.user,
    required this.onLogout,
  });

  final AppUser user;
  final ValueChanged<BuildContext> onLogout;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      OperationsStore.instance,
      AccessControl.instance,
    ]),
    builder: (context, _) {
      final tickets = OperationsStore.instance.ticketsFor(user);
      final waiting = tickets
          .where((t) => t.status == OperationStatus.received)
          .length;
      final department = user.department ?? 'Biriminiz';
      return StaffShell(
        user: user,
        tabs: [
          StaffTab(
            icon: Icons.home_rounded,
            label: 'Ana sayfa',
            builder: (context, select) => _UnitHome(
              user: user,
              tickets: tickets,
              onAllRequests: () => select(1),
            ),
          ),
          StaffTab(
            icon: Icons.format_list_bulleted_rounded,
            label: 'Talepler',
            badge: waiting,
            builder: (context, _) => TicketRecordsView(
              user: user,
              title: 'Talepler',
              intro: '$department birimine gelen vatandaş talepleri',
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

class _UnitHome extends StatelessWidget {
  const _UnitHome({
    required this.user,
    required this.tickets,
    required this.onAllRequests,
  });

  final AppUser user;
  final List<OperationTicket> tickets;
  final VoidCallback onAllRequests;

  int _count(OperationStatus status) =>
      tickets.where((t) => t.status == status).length;

  void _showRecords(
    BuildContext context,
    String title, {
    OperationStatus? status,
    bool onlyOpen = false,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ManagerRecordsPage(
        title: title,
        status: status,
        onlyOpen: onlyOpen,
        user: user,
      ),
    ),
  );

  void _open(BuildContext context, OperationTicket ticket) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ManagerTicketDetail(id: ticket.id, user: user),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    final ids = {for (final t in tickets) t.id};
    final recent = store.activities
        .where((a) => ids.contains(a.ticketId))
        .take(5)
        .toList();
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
          icon: Icons.account_tree_outlined,
          title: user.department ?? 'Birim atanmadı',
          subtitle: 'Biriminiz',
        ),
      ),
      SizedBox(height: short ? 12 : 18),
      _PendingCard(
        assign: _count(OperationStatus.received),
        approval: _count(OperationStatus.awaitingApproval),
        compact: short,
        onAssign: () => _showRecords(
          context,
          'Atama Bekleyen',
          status: OperationStatus.received,
        ),
        onApproval: () => _showRecords(
          context,
          'Onay Bekleyen',
          status: OperationStatus.awaitingApproval,
        ),
      ),
      SizedBox(height: short ? 10 : 14),
      _UnitStatus(
        open: tickets
            .where((t) => t.status != OperationStatus.completed)
            .length,
        inProgress: _count(OperationStatus.inProgress),
        completed: _count(OperationStatus.completed),
        compact: short,
        onOpen: () => _showRecords(context, 'Açık Talepler', onlyOpen: true),
        onInProgress: () => _showRecords(
          context,
          'İşlemde',
          status: OperationStatus.inProgress,
        ),
        onCompleted: () => _showRecords(
          context,
          'Tamamlanan',
          status: OperationStatus.completed,
        ),
      ),
      SizedBox(height: short ? 12 : 18),
      StaffSectionHeading(
        'Son İşlemler',
        action: 'Tüm Talepler',
        onAction: onAllRequests,
      ),
      const SizedBox(height: 6),
    ];

    Widget card(int index) {
      final activity = recent[index];
      final ticket = store.ticketById(activity.ticketId);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OperationActivityCard(
          key: ValueKey('activity-$index'),
          activity: activity,
          ticket: ticket,
          onTap: () {
            if (ticket != null) _open(context, ticket);
          },
        ),
      );
    }

    const empty = OperationEmptyNotice('Biriminizde henüz işlem bulunmuyor.');
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: short
            ? ListView(
                key: const ValueKey('unit-home-scroll'),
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
                              key: const ValueKey('recent-activity-list'),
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
    return content;
  }
}

/// Birim yöneticisinden iş bekleyen talepler: ekip ataması ve onay.
class _PendingCard extends StatelessWidget {
  const _PendingCard({
    required this.assign,
    required this.approval,
    required this.compact,
    required this.onAssign,
    required this.onApproval,
  });

  final int assign;
  final int approval;
  final bool compact;
  final VoidCallback onAssign;
  final VoidCallback onApproval;

  @override
  Widget build(BuildContext context) {
    final total = assign + approval;
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppBrand.primaryDark, AppBrand.primary],
        ),
      ),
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
                  total > 0
                      ? Icons.pending_actions_rounded
                      : Icons.task_alt_rounded,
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
                      total > 0
                          ? 'Sizi bekleyen $total iş'
                          : 'Bekleyen işiniz yok',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total > 0
                          ? 'Vatandaş talepleri yanıtınızı bekliyor.'
                          : 'Yeni talepler geldiğinde burada görünecek.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .82),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 14),
          Row(
            children: [
              Expanded(
                child: _PendingTile(
                  key: const ValueKey('pending-assign'),
                  count: assign,
                  label: 'Atama Bekleyen',
                  compact: compact,
                  onTap: onAssign,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PendingTile(
                  key: const ValueKey('pending-approval'),
                  count: approval,
                  label: 'Onay Bekleyen',
                  compact: compact,
                  onTap: onApproval,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({
    super.key,
    required this.count,
    required this.label,
    required this.compact,
    required this.onTap,
  });

  final int count;
  final String label;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .13),
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 6, compact ? 8 : 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 19 : 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: .85),
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Birimin genel durumu; Vatandaş ana sayfasındaki döviz şeridi düzeninde.
class _UnitStatus extends StatelessWidget {
  const _UnitStatus({
    required this.open,
    required this.inProgress,
    required this.completed,
    required this.compact,
    required this.onOpen,
    required this.onInProgress,
    required this.onCompleted,
  });

  final int open;
  final int inProgress;
  final int completed;
  final bool compact;
  final VoidCallback onOpen;
  final VoidCallback onInProgress;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    Widget divider() => Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: AppBrand.cardBorder,
    );
    return Container(
      padding: EdgeInsets.fromLTRB(14, compact ? 10 : 12, 14, compact ? 8 : 10),
      decoration: BoxDecoration(
        color: AppBrand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppBrand.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact) ...[
            const Row(
              children: [
                Icon(
                  Icons.insights_rounded,
                  color: AppBrand.primaryDark,
                  size: 18,
                ),
                SizedBox(width: 6),
                Text(
                  'Birim durumu',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              _StatusCell(
                key: const ValueKey('unit-open'),
                label: 'Açık talep',
                value: open,
                color: AppBrand.primaryDark,
                onTap: onOpen,
              ),
              divider(),
              _StatusCell(
                key: const ValueKey('unit-in-progress'),
                label: 'İşlemde',
                value: inProgress,
                color: operationStatusColor(OperationStatus.inProgress),
                onTap: onInProgress,
              ),
              divider(),
              _StatusCell(
                key: const ValueKey('unit-completed'),
                label: 'Tamamlanan',
                value: completed,
                color: operationStatusColor(OperationStatus.completed),
                onTap: onCompleted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 20,
                height: 1.1,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
