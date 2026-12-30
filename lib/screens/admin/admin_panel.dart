// P-18.1 – Yönetici paneli ve ortak bileşenler

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/admin/admin_management_view.dart';
import 'package:sehircep/screens/admin/department_management_screen.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/screens/staff/staff_shell.dart';

/// Sistem Yöneticisinin paneli. Ana sayfa belediye genelindeki talepleri ve
/// birimlerin yükünü gösterir; Talepler sekmesi tüm kayıtları, Yönetim
/// sekmesi kullanıcı, rol ve birim yönetimini, Hesabım sekmesi yetkileri
/// içerir.
class AdminPanel extends StatelessWidget {
  const AdminPanel({super.key, required this.user, required this.onLogout});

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
      // Yönetici kendi adını değiştirirse panel yeni adı gösterir.
      final user =
          OrganizationStore.instance.userById(this.user.id) ?? this.user;
      final tickets = OperationsStore.instance.ticketsFor(user);
      final waiting = tickets
          .where((t) => t.status == OperationStatus.received)
          .length;
      return StaffShell(
        user: user,
        tabs: [
          StaffTab(
            icon: Icons.home_rounded,
            label: 'Ana sayfa',
            builder: (context, select) => _AdminHome(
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
              intro: 'Tüm birimlerdeki vatandaş talepleri',
            ),
          ),
          StaffTab(
            icon: Icons.admin_panel_settings_outlined,
            label: 'Yönetim',
            builder: (context, _) =>
                AdminManagementView(user: user, title: 'Yönetim'),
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

class _AdminHome extends StatelessWidget {
  const _AdminHome({
    required this.user,
    required this.tickets,
    required this.onAllRequests,
  });

  final AppUser user;
  final List<OperationTicket> tickets;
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
    String? department,
  }) => _push(
    context,
    ManagerRecordsPage(
      title: title,
      status: status,
      onlyOpen: department != null,
      department: department,
      user: user,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    final open = tickets
        .where((t) => t.status != OperationStatus.completed)
        .toList();
    final recent = store.recentActivities(tickets);
    final media = MediaQuery.of(context);
    // Kısa ekranda ya da büyük yazıda sayfanın tamamı kayar; normalde
    // üst bölüm sabit kalır, yalnızca son işlemler kendi alanında kayar.
    // Birim kartı nedeniyle eşik diğer panellerden yüksektir.
    final short = media.size.height / media.textScaler.scale(1) < 800;

    // Birimlere göre açık talepler; en yoğun birim en üstte.
    final load = [
      for (final name in OrganizationStore.instance.departments)
        (name, open.where((t) => responsibleDepartment(t) == name).length),
    ].where((row) => row.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));

    final top = <Widget>[
      const SizedBox(height: 4),
      StaffGreeting(
        user: user,
        showDate: !short,
        badge: const StaffInfoBadge(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Tüm birimler',
          subtitle: 'Yetki alanınız',
        ),
      ),
      SizedBox(height: short ? 12 : 18),
      StaffHighlightCard(
        compact: short,
        icon: Icons.location_city_rounded,
        title: open.isEmpty
            ? 'Açık talep bulunmuyor'
            : 'Belediye genelinde ${open.length} açık talep',
        subtitle: 'Tüm birimlerdeki vatandaş talepleri',
        tiles: [
          StaffHighlightTile(
            key: const ValueKey('admin-pending-assign'),
            count: _count(OperationStatus.received),
            label: 'Atama Bekleyen',
            onTap: () => _showRecords(
              context,
              'Atama Bekleyen',
              status: OperationStatus.received,
            ),
          ),
          StaffHighlightTile(
            key: const ValueKey('admin-pending-approval'),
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
      SizedBox(height: short ? 10 : 14),
      _DepartmentLoad(
        rows: load.take(short ? 3 : 4).toList(),
        hidden: load.length - (short ? 3 : 4),
        compact: short,
        onOpen: (name) => _showRecords(context, name, department: name),
        onAll: () => _push(context, DepartmentManagementScreen(user: user)),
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
          key: ValueKey('admin-activity-$index'),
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
                key: const ValueKey('admin-home-scroll'),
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
                              key: const ValueKey('admin-recent'),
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

/// Birimlere göre açık talep sayıları; her satır o birimin listesini açar.
class _DepartmentLoad extends StatelessWidget {
  const _DepartmentLoad({
    required this.rows,
    required this.hidden,
    required this.compact,
    required this.onOpen,
    required this.onAll,
  });

  final List<(String, int)> rows;
  final int hidden;
  final bool compact;
  final ValueChanged<String> onOpen;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    final max = rows.isEmpty ? 1 : rows.first.$2;
    return Container(
      padding: EdgeInsets.fromLTRB(14, compact ? 8 : 10, 6, compact ? 6 : 8),
      decoration: BoxDecoration(
        color: AppBrand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppBrand.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_tree_outlined,
                color: AppBrand.primaryDark,
                size: 18,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Birimlere göre açık talepler',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('admin-departments-all'),
                onPressed: onAll,
                style: TextButton.styleFrom(
                  foregroundColor: AppBrand.primary,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(hidden > 0 ? 'Tümü (+$hidden)' : 'Birimler'),
              ),
            ],
          ),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 4, 8, 8),
              child: Text(
                'Açık talebi olan birim yok.',
                style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
              ),
            ),
          for (final (name, count) in rows)
            InkWell(
              key: ValueKey('admin-load-$name'),
              onTap: () => onOpen(name),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  compact ? 5 : 6,
                  8,
                  compact ? 5 : 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: count / max,
                          minHeight: 8,
                          backgroundColor: AppBrand.softTint,
                          color: AppBrand.primary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
