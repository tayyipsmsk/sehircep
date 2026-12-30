// P-11.3 – Birim Yöneticisi paneli ve talep listesi

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/screens/staff/staff_shell.dart';

/// Birim Yöneticisinin paneli. Ana sayfa, biriminde ondan iş bekleyen
/// vatandaş taleplerini (ekip ataması ve tamamlanma onayı) öne çıkarır;
/// Talepler sekmesi birimin tüm kayıtlarını, Hesabım sekmesi yetkilerini
/// gösterir. Birim durumu sayıları [Permission.viewStatistics] yetkisine
/// bağlıdır.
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
    final recent = store.recentActivities(tickets);
    final media = MediaQuery.of(context);
    // Kısa ekranda ya da büyük yazıda sayfanın tamamı kayar; normalde
    // üst bölüm sabit kalır, yalnızca son işlemler kendi alanında kayar.
    final short = media.size.height / media.textScaler.scale(1) < 640;
    final pending =
        _count(OperationStatus.received) +
        _count(OperationStatus.awaitingApproval);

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
      StaffHighlightCard(
        compact: short,
        icon: pending > 0
            ? Icons.pending_actions_rounded
            : Icons.task_alt_rounded,
        title: pending > 0
            ? 'Sizi bekleyen $pending iş'
            : 'Bekleyen işiniz yok',
        subtitle: pending > 0
            ? 'Vatandaş talepleri yanıtınızı bekliyor.'
            : 'Yeni talepler geldiğinde burada görünecek.',
        tiles: [
          StaffHighlightTile(
            key: const ValueKey('pending-assign'),
            count: _count(OperationStatus.received),
            label: 'Atama Bekleyen',
            onTap: () => _showRecords(
              context,
              'Atama Bekleyen',
              status: OperationStatus.received,
            ),
          ),
          StaffHighlightTile(
            key: const ValueKey('pending-approval'),
            count: _count(OperationStatus.awaitingApproval),
            label: 'Onay Bekleyen',
            onTap: () => _showRecords(
              context,
              'Onay Bekleyen',
              status: OperationStatus.awaitingApproval,
            ),
          ),
        ],
      ),
      if (user.can(Permission.viewStatistics)) ...[
        SizedBox(height: short ? 10 : 14),
        StaffStatusStrip(
          title: 'Birim durumu',
          compact: short,
          items: [
            StaffStatusItem(
              key: const ValueKey('unit-open'),
              label: 'Açık talep',
              value: tickets
                  .where((t) => t.status != OperationStatus.completed)
                  .length,
              color: AppBrand.primaryDark,
              onTap: () =>
                  _showRecords(context, 'Açık Talepler', onlyOpen: true),
            ),
            StaffStatusItem(
              key: const ValueKey('unit-in-progress'),
              label: 'İşlemde',
              value: _count(OperationStatus.inProgress),
              color: operationStatusColor(OperationStatus.inProgress),
              onTap: () => _showRecords(
                context,
                'İşlemde',
                status: OperationStatus.inProgress,
              ),
            ),
            StaffStatusItem(
              key: const ValueKey('unit-completed'),
              label: 'Tamamlanan',
              value: _count(OperationStatus.completed),
              color: operationStatusColor(OperationStatus.completed),
              onTap: () => _showRecords(
                context,
                'Tamamlanan',
                status: OperationStatus.completed,
              ),
            ),
          ],
        ),
      ],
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
