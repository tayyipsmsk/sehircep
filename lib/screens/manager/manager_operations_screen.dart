import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/screens/admin/admin_console_screen.dart';
import 'package:kentbag/screens/manager/manager_records_page.dart';
import 'package:kentbag/screens/manager/manager_ticket_detail.dart';

const _teal = Color(0xFF07575E);
const _ink = Color(0xFF14383B);
const _muted = Color(0xFF647779);
const _page = Color(0xFFF2F7F6);

/// Varsayılan kullanıcı: tüm birimleri gören yönetici (testler ve önizleme için).
const _fullAccessUser = AppUser(
  id: 'demo-admin',
  name: 'Yönetici',
  email: 'admin@demo.com',
  role: UserRole.systemAdmin,
);

/// Belediye operasyon paneli. Kendi paneli henüz hazırlanmayan Sistem
/// Yöneticisi ve Gözlemci bu paneli kullanır; görünen talepler ve butonlar
/// [user] yetkilerine göre belirlenir. Talep listesi ve detayı
/// [ManagerRecordsPage] ve [ManagerTicketDetail] ile ortaktır.
class ManagerOperationsScreen extends StatefulWidget {
  const ManagerOperationsScreen({
    super.key,
    required this.onLogout,
    this.user = _fullAccessUser,
  });
  final ValueChanged<BuildContext> onLogout;
  final AppUser user;

  @override
  State<ManagerOperationsScreen> createState() =>
      _ManagerOperationsScreenState();
}

class _ManagerOperationsScreenState extends State<ManagerOperationsScreen> {
  final _store = OperationsStore.instance;

  void _open(OperationTicket ticket) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ManagerTicketDetail(id: ticket.id, user: widget.user),
    ),
  );

  void _showRecords({OperationStatus? status, bool onlyOpen = false}) {
    final title = onlyOpen
        ? 'Açık Talepler'
        : status == null
        ? 'Tüm Kayıtlar'
        : switch (status) {
            OperationStatus.received => 'Atama Bekleyen',
            OperationStatus.assigned => 'Ekibe Atanan',
            OperationStatus.inProgress => 'İşlemde',
            OperationStatus.awaitingApproval => 'Onay Bekleyen',
            OperationStatus.completed => 'Tamamlanan',
          };
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ManagerRecordsPage(
          title: title,
          status: status,
          onlyOpen: onlyOpen,
          user: widget.user,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _page,
    body: SafeArea(
      child: AnimatedBuilder(
        animation: Listenable.merge([_store, AccessControl.instance]),
        builder: (context, _) {
          final tickets = _store.ticketsFor(widget.user);
          final height = MediaQuery.sizeOf(context).height;
          final short =
              height / MediaQuery.textScalerOf(context).scale(1) < 600;
          return Column(
            children: [
              _ManagerHeader(
                user: widget.user,
                short: short,
                onLogout: () => widget.onLogout(context),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => _overview(
                    tickets,
                    compact: short || constraints.maxHeight < 700,
                    short: short,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _overview(
    List<OperationTicket> tickets, {
    required bool compact,
    required bool short,
  }) {
    final awaiting = tickets
        .where((t) => t.status == OperationStatus.awaitingApproval)
        .length;
    final open = tickets
        .where((t) => t.status != OperationStatus.completed)
        .length;
    final unassigned = tickets
        .where((t) => t.status == OperationStatus.received)
        .length;
    final done = tickets
        .where((t) => t.status == OperationStatus.completed)
        .length;
    final inProgress = tickets
        .where((t) => t.status == OperationStatus.inProgress)
        .toList();
    final visibleIds = {for (final t in tickets) t.id};
    final recent = _store.activities
        .where((a) => visibleIds.contains(a.ticketId))
        .take(5)
        .toList();
    final showStats = widget.user.can(Permission.viewStatistics);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        short ? 12 : 18,
        compact ? 6 : 18,
        short ? 12 : 18,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('summary-all'),
              onTap: () => _showRecords(),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Operasyon Özeti',
                        style: TextStyle(
                          color: _ink,
                          fontSize: short ? 18 : 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _teal),
                ],
              ),
            ),
          ),
          if (!short) ...[
            const SizedBox(height: 4),
            const Text(
              'Bildirim ve hizmet taleplerini tek yerden takip edin.',
              style: TextStyle(color: _muted, fontSize: 13),
            ),
          ],
          if (showStats) ...[
            SizedBox(height: compact ? 8 : 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Atama Bekleyen',
                    value: '$unassigned',
                    icon: Icons.person_add_alt_1_rounded,
                    color: const Color(0xFFB87608),
                    compact: compact,
                    onTap: () => _showRecords(status: OperationStatus.received),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Açık Talep',
                    value: '$open',
                    icon: Icons.inbox_outlined,
                    color: _teal,
                    compact: compact,
                    onTap: () => _showRecords(onlyOpen: true),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 10),
            _InProgressStrip(
              tickets: inProgress,
              onOpen: _open,
              onSeeAll: () => _showRecords(status: OperationStatus.inProgress),
            ),
            SizedBox(height: compact ? 8 : 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Onay Bekleyen',
                    value: '$awaiting',
                    icon: Icons.fact_check_outlined,
                    color: const Color(0xFF805AAA),
                    compact: compact,
                    onTap: () =>
                        _showRecords(status: OperationStatus.awaitingApproval),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Tamamlanan',
                    value: '$done',
                    icon: Icons.task_alt_rounded,
                    color: const Color(0xFF2E8763),
                    compact: compact,
                    onTap: () =>
                        _showRecords(status: OperationStatus.completed),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: compact ? 12 : 20),
          Text(
            'Son İşlemler',
            style: TextStyle(
              color: _ink,
              fontSize: short ? 17 : 19,
              height: 1.18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: recent.isEmpty
                ? const _EmptyNotice('Henüz işlem bulunmuyor.')
                : ListView.builder(
                    key: const ValueKey('recent-activity-list'),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: recent.length,
                    itemBuilder: (context, index) {
                      final activity = recent[index];
                      final ticket = _store.ticketById(activity.ticketId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ActivityCard(
                          key: ValueKey('activity-$index'),
                          activity: activity,
                          ticket: ticket,
                          onTap: () {
                            if (ticket != null) _open(ticket);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _InProgressStrip extends StatelessWidget {
  const _InProgressStrip({
    required this.tickets,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<OperationTicket> tickets;
  final ValueChanged<OperationTicket> onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    const stripColor = Color(0xFFE1F0ED);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'İşlemde (${tickets.length})',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: onSeeAll,
              key: const ValueKey('in-progress-all'),
              child: const Text('Tümünü Gör'),
            ),
          ],
        ),
        Material(
          color: tickets.isEmpty ? stripColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: tickets.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    'Aktif kayıt yok.',
                    style: TextStyle(color: _ink, fontSize: 13),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, bounds) {
                    final width = tickets.length == 1
                        ? bounds.maxWidth
                        : bounds.maxWidth * (bounds.maxWidth < 640 ? .86 : .42);
                    return SizedBox(
                      height:
                          22 +
                          MediaQuery.textScalerOf(context).scale(14) * 1.2 +
                          MediaQuery.textScalerOf(context).scale(12) * 1.2,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            ...ScrollConfiguration.of(context).dragDevices,
                            PointerDeviceKind.mouse,
                          },
                        ),
                        child: ListView.separated(
                          key: const ValueKey('in-progress-strip'),
                          primary: false,
                          scrollDirection: Axis.horizontal,
                          itemCount: tickets.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final ticket = tickets[i];
                            return SizedBox(
                              width: width,
                              child: Material(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    color: Color(0xFFC5DED9),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  key: ValueKey('in-progress-${ticket.id}'),
                                  onTap: () => onOpen(ticket),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 15,
                                          backgroundColor: stripColor,
                                          child: Icon(
                                            ticket.kind == OperationKind.funeral
                                                ? Icons
                                                      .volunteer_activism_outlined
                                                : switch (ticket.category) {
                                                    'Su & Kanalizasyon' =>
                                                      Icons.water_drop_outlined,
                                                    'Park & Bahçe' =>
                                                      Icons.park_outlined,
                                                    _ =>
                                                      Icons
                                                          .construction_outlined,
                                                  },
                                            size: 17,
                                            color: _teal,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                ticket.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: _ink,
                                                  fontSize: 14,
                                                  height: 1.2,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                [
                                                      if (ticket.isSample)
                                                        'Örnek',
                                                      ticket.assignedTeam,
                                                    ]
                                                    .where((s) => s.isNotEmpty)
                                                    .join(' · '),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  height: 1.2,
                                                  color: _teal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: _teal,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ManagerHeader extends StatelessWidget {
  const _ManagerHeader({
    required this.user,
    required this.onLogout,
    required this.short,
  });
  final AppUser user;
  final VoidCallback onLogout;
  final bool short;

  String get _title => switch (user.role) {
    UserRole.systemAdmin => 'Sistem Yönetimi',
    UserRole.unitManager => 'Birim Yönetimi',
    UserRole.observer => 'Gözlemci Paneli',
    _ => 'Yönetici Paneli',
  };

  String get _scope => switch (user.role) {
    UserRole.unitManager => user.department ?? 'Birim atanmadı',
    UserRole.observer => 'Salt okunur · Tüm birimler',
    _ => 'Tüm birimler',
  };

  bool get _canManage =>
      user.can(Permission.manageUsers) ||
      user.can(Permission.manageRoles) ||
      user.can(Permission.manageDepartments);

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(18, short ? 6 : 16, 12, short ? 6 : 17),
    decoration: const BoxDecoration(
      color: _teal,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xFFDBF1E9),
          child: Icon(Icons.admin_panel_settings_outlined, color: _teal),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: short ? 18 : 20,
                  height: short ? 1.12 : null,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                short ? _scope : '${user.name} · $_scope',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        if (_canManage)
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminConsoleScreen(user: user),
              ),
            ),
            tooltip: 'Yönetim',
            icon: const Icon(
              Icons.manage_accounts_outlined,
              color: Colors.white,
            ),
          ),
        IconButton(
          onPressed: onLogout,
          tooltip: 'Çıkış Yap',
          icon: const Icon(Icons.logout_rounded, color: Colors.white),
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
    this.compact = false,
  });
  final String label, value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      key: ValueKey('stat-$label'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 14,
          vertical: compact ? 6 : 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE1EBE8)),
        ),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          value,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                      height: 1.18,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: color, size: 23),
                  const SizedBox(height: 9),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 2,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
      ),
    ),
  );
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    super.key,
    required this.activity,
    required this.ticket,
    required this.onTap,
  });
  final OperationActivity activity;
  final OperationTicket? ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: ticket == null ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE1F1ED),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                ticket?.kind == OperationKind.funeral
                    ? Icons.volunteer_activism_outlined
                    : Icons.history_rounded,
                color: _teal,
                size: 22,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Text(
                        activity.label,
                        style: const TextStyle(
                          color: _teal,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      if (activity.isSample)
                        const Text(
                          'ÖRNEK',
                          style: TextStyle(
                            color: _teal,
                            fontWeight: FontWeight.w800,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticket?.title ?? 'Kayıt artık bulunmuyor',
                    style: const TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (ticket != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      ticket!.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    _date(activity.time),
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            if (ticket != null)
              const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    ),
  );
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Text(text, style: const TextStyle(color: _muted)),
  );
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
