// P-19.1 – Gözlemci paneli

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';
import 'package:sehircep/screens/observer/observer_reports_view.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/screens/staff/staff_shell.dart';

/// Gözlemcinin paneli. Belediye genelindeki talepleri izler, hiçbir kayıtta
/// değişiklik yapmaz: ana sayfa genel durumu, Raporlar sekmesi süreç, birim
/// ve kategori dağılımını, Talepler sekmesi tüm kayıtları salt okunur
/// gösterir. Raporlar sekmesi ve ana sayfadaki sayılar
/// [Permission.viewStatistics] yetkisine bağlıdır.
class ObserverPanel extends StatelessWidget {
  const ObserverPanel({super.key, required this.user, required this.onLogout});

  final AppUser user;
  final ValueChanged<BuildContext> onLogout;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([
      OperationsStore.instance,
      AccessControl.instance,
      OrganizationStore.instance,
    ]),
    builder: (context, _) {
      final tickets = OperationsStore.instance.ticketsFor(user);
      final showStatistics = user.can(Permission.viewStatistics);
      return StaffShell(
        user: user,
        tabs: [
          StaffTab(
            icon: Icons.home_rounded,
            label: 'Ana sayfa',
            builder: (context, select) => _ObserverHome(
              user: user,
              tickets: tickets,
              showStatistics: showStatistics,
              onAllRequests: () => select(showStatistics ? 2 : 1),
            ),
          ),
          if (showStatistics)
            StaffTab(
              icon: Icons.bar_chart_rounded,
              label: 'Raporlar',
              builder: (context, _) =>
                  ObserverReportsView(user: user, tickets: tickets),
            ),
          StaffTab(
            icon: Icons.format_list_bulleted_rounded,
            label: 'Talepler',
            builder: (context, _) => TicketRecordsView(
              user: user,
              title: 'Talepler',
              intro: 'Tüm birimlerdeki talepler · yalnızca görüntüleme',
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

class _ObserverHome extends StatelessWidget {
  const _ObserverHome({
    required this.user,
    required this.tickets,
    required this.showStatistics,
    required this.onAllRequests,
  });

  final AppUser user;
  final List<OperationTicket> tickets;
  final bool showStatistics;
  final VoidCallback onAllRequests;

  int _count(OperationStatus status) =>
      tickets.where((t) => t.status == status).length;

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  void _showRecords(
    BuildContext context,
    String title, {
    OperationStatus? status,
    bool onlyOpen = false,
  }) => _push(
    context,
    ManagerRecordsPage(
      title: title,
      status: status,
      onlyOpen: onlyOpen,
      user: user,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    final open = tickets
        .where((t) => t.status != OperationStatus.completed)
        .length;
    final recent = store.recentActivities(tickets);
    final media = MediaQuery.of(context);
    // Kısa ekranda ya da büyük yazıda sayfanın tamamı kayar; normalde
    // üst bölüm sabit kalır, yalnızca son işlemler kendi alanında kayar.
    final short = media.size.height / media.textScaler.scale(1) < 700;

    StaffStatusItem stage(String key, String label, OperationStatus status) =>
        StaffStatusItem(
          key: ValueKey('observer-stage-$key'),
          label: label,
          value: _count(status),
          color: operationStatusColor(status),
          onTap: () => _showRecords(
            context,
            operationStatusLabel(status),
            status: status,
          ),
        );

    final top = <Widget>[
      const SizedBox(height: 4),
      StaffGreeting(
        user: user,
        showDate: !short,
        badge: const StaffInfoBadge(
          icon: Icons.visibility_outlined,
          title: 'Tüm birimler',
          subtitle: 'İzleme alanınız',
        ),
      ),
      SizedBox(height: short ? 12 : 18),
      if (showStatistics) ...[
        StaffHighlightCard(
          compact: short,
          icon: Icons.insights_rounded,
          title: tickets.isEmpty
              ? 'Henüz talep bulunmuyor'
              : 'Belediye genelinde ${tickets.length} talep',
          subtitle: 'Tüm birimler · yalnızca görüntüleme',
          tiles: [
            StaffHighlightTile(
              key: const ValueKey('observer-open'),
              count: open,
              label: 'Açık Talep',
              onTap: () =>
                  _showRecords(context, 'Açık Talepler', onlyOpen: true),
            ),
            StaffHighlightTile(
              key: const ValueKey('observer-completed'),
              count: _count(OperationStatus.completed),
              label: 'Tamamlanan',
              onTap: () => _showRecords(
                context,
                'Tamamlanan',
                status: OperationStatus.completed,
              ),
            ),
          ],
        ),
        SizedBox(height: short ? 10 : 14),
        StaffStatusStrip(
          title: 'Açık talep aşamaları',
          compact: short,
          items: [
            stage('received', 'Bekleyen', OperationStatus.received),
            stage('assigned', 'Atanan', OperationStatus.assigned),
            stage('in-progress', 'İşlemde', OperationStatus.inProgress),
            stage('approval', 'Onayda', OperationStatus.awaitingApproval),
          ],
        ),
        SizedBox(height: short ? 12 : 18),
      ],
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
          key: ValueKey('observer-activity-$index'),
          activity: activity,
          ticket: ticket,
          onTap: () {
            if (ticket != null) {
              _push(context, ManagerTicketDetail(id: ticket.id, user: user));
            }
          },
        ),
      );
    }

    const empty = OperationEmptyNotice('Henüz işlem bulunmuyor.');
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: short
            ? ListView(
                key: const ValueKey('observer-home-scroll'),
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
                              key: const ValueKey('observer-recent'),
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
