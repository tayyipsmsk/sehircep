import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/operations_store.dart';
import 'package:kentbag/providers/organization_store.dart';
import 'package:kentbag/screens/admin/admin_console_screen.dart';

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

/// Belediye operasyon paneli. Sistem Yöneticisi, Birim Yöneticisi ve Gözlemci
/// aynı paneli kullanır; görünen talepler ve butonlar [user] yetkilerine göre
/// belirlenir. Veriler demo oturumundadır.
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
      builder: (_) => _ManagerTicketDetail(id: ticket.id, user: widget.user),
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
        builder: (_) => _ManagerRecordsPage(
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
                  onTap: () => _showRecords(status: OperationStatus.completed),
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

/// Özet kartından açılan, yalnızca seçilen kayıtlara odaklanan ayrı sayfa.
class _ManagerRecordsPage extends StatefulWidget {
  const _ManagerRecordsPage({
    required this.title,
    required this.status,
    required this.onlyOpen,
    required this.user,
  });
  final String title;
  final OperationStatus? status;
  final bool onlyOpen;
  final AppUser user;

  @override
  State<_ManagerRecordsPage> createState() => _ManagerRecordsPageState();
}

class _ManagerRecordsPageState extends State<_ManagerRecordsPage> {
  final _store = OperationsStore.instance;
  final _search = TextEditingController();
  int _kindFilter = 0;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<OperationTicket> _filtered(List<OperationTicket> all) {
    final text = _query.trim().toLowerCase();
    return all.where((ticket) {
      if (_kindFilter == 1 && ticket.kind != OperationKind.infrastructure) {
        return false;
      }
      if (_kindFilter == 2 && ticket.kind != OperationKind.funeral) {
        return false;
      }
      if (widget.onlyOpen && ticket.status == OperationStatus.completed) {
        return false;
      }
      if (widget.status != null && ticket.status != widget.status) {
        return false;
      }
      return text.isEmpty ||
          '${ticket.title} ${ticket.category} ${ticket.address}'
              .toLowerCase()
              .contains(text);
    }).toList();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _page,
    appBar: AppBar(backgroundColor: _page, title: Text(widget.title)),
    body: AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final tickets = _filtered(_store.ticketsFor(widget.user));
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            const Text(
              'Vatandaş bildirimleri ve cenaze talepleri',
              style: TextStyle(color: _muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Talep, kategori veya adres ara',
                prefixIcon: const Icon(Icons.search_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in [
                    (0, 'Tümü'),
                    (1, 'Altyapı'),
                    (2, 'Cenaze'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.$2),
                        selected: _kindFilter == entry.$1,
                        onSelected: (_) =>
                            setState(() => _kindFilter = entry.$1),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${tickets.length} talep',
              style: const TextStyle(
                color: _muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            if (tickets.isEmpty)
              const _EmptyNotice('Bu filtrelere uygun talep bulunamadı.')
            else
              for (final ticket in tickets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TicketCard(
                    ticket: ticket,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            _ManagerTicketDetail(id: ticket.id, user: widget.user),
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 8),
            const _DemoNotice(),
          ],
        );
      },
    ),
  );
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

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onTap});
  final OperationTicket ticket;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final funeral = ticket.kind == OperationKind.funeral;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: funeral
                      ? const Color(0xFFF2EDF8)
                      : const Color(0xFFE1F1ED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  funeral
                      ? Icons.volunteer_activism_outlined
                      : Icons.construction_outlined,
                  color: funeral ? const Color(0xFF705187) : _teal,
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
                      runSpacing: 5,
                      children: [
                        Text(
                          funeral ? 'Cenaze & Defin' : 'Altyapı',
                          style: const TextStyle(
                            color: _muted,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        if (ticket.isSample)
                          const Text(
                            'ÖRNEK',
                            style: TextStyle(
                              color: _teal,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.title,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ticket.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 9),
                    _StatusBadge(ticket.status),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _muted),
            ],
          ),
        ),
      ),
    );
  }
}

String _statusLabel(OperationStatus status) => switch (status) {
  OperationStatus.received => 'Atama Bekliyor',
  OperationStatus.assigned => 'Ekibe Atandı',
  OperationStatus.inProgress => 'İşlemde',
  OperationStatus.awaitingApproval => 'Onay Bekliyor',
  OperationStatus.completed => 'Tamamlandı',
};

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);
  final OperationStatus status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OperationStatus.received => const Color(0xFFAD7005),
      OperationStatus.assigned => const Color(0xFF32698A),
      OperationStatus.inProgress => const Color(0xFF977006),
      OperationStatus.awaitingApproval => const Color(0xFF795494),
      OperationStatus.completed => const Color(0xFF267B58),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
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

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFE2F1EE),
      borderRadius: BorderRadius.circular(13),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: _teal, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Demo oturumu: atama ve durum değişiklikleri yalnızca bu oturumda saklanır; vatandaş ekranına veya sunucuya iletilmez.',
            style: TextStyle(color: _ink, fontSize: 12, height: 1.3),
          ),
        ),
      ],
    ),
  );
}

class _ManagerTicketDetail extends StatelessWidget {
  const _ManagerTicketDetail({required this.id, required this.user});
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
          title: const Text('Ekip Görevlendir'),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          contentPadding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kategoriye uygun öneriyi değiştirebilirsiniz.'),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selected,
                decoration: const InputDecoration(
                  labelText: 'Görevli birim',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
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
              const SizedBox(height: 12),
              const Text(
                'Atama yalnızca demo oturumunda saklanır.',
                style: TextStyle(color: _muted, fontSize: 12),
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
              child: const Text('Ekip Ata'),
            ),
          ],
        ),
      ),
    );
    if (team != null) OperationsStore.instance.assign(id, team, by: user);
  }

  Future<void> _returnForWork(BuildContext context) async {
    var noteText = '';
    final formKey = GlobalKey<FormState>();
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ekibe Geri Gönder'),
        content: Form(
          key: formKey,
          child: TextFormField(
            onChanged: (value) => noteText = value,
            maxLines: 3,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Düzeltme notu girin.'
                : null,
            decoration: const InputDecoration(labelText: 'Düzeltme notu'),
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
            child: const Text('Geri Gönder'),
          ),
        ],
      ),
    );
    if (note != null && note.isNotEmpty) {
      OperationsStore.instance.returnForWork(id, note, by: user);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _page,
    appBar: AppBar(backgroundColor: _page, title: const Text('Talep Detayı')),
    body: AnimatedBuilder(
      animation: Listenable.merge([
        OperationsStore.instance,
        AccessControl.instance,
      ]),
      builder: (context, _) {
        final matches = OperationsStore.instance
            .ticketsFor(user)
            .where((t) => t.id == id);
        if (matches.isEmpty) {
          return const Center(child: Text('Talep bulunamadı.'));
        }
        final ticket = matches.first;
        final funeral = ticket.kind == OperationKind.funeral;
        final canAssign = canActOnTicket(user, ticket, Permission.assignTickets);
        final canReview = canActOnTicket(user, ticket, Permission.reviewTickets);
        final readOnly =
            !user.can(Permission.assignTickets) &&
            !user.can(Permission.reviewTickets);
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatusBadge(ticket.status),
                if (ticket.isSample) const _SmallTag('Örnek kayıt'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              ticket.title,
              style: const TextStyle(
                color: _ink,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              funeral ? 'Cenaze & Defin Talebi' : ticket.category,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 18),
            _InfoSection(
              title: 'Talep Bilgileri',
              children: [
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
                  value: _date(ticket.createdAt),
                ),
                if (!funeral &&
                    ticket.previousReportTitle?.trim().isNotEmpty == true)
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
              ],
            ),
            const SizedBox(height: 14),
            _InfoSection(
              title: 'Ekip ve Süreç',
              children: [
                _InfoLine(
                  icon: Icons.groups_outlined,
                  label: 'Görevli ekip',
                  value: ticket.assignedTeam.isEmpty
                      ? 'Henüz atanmadı'
                      : ticket.assignedTeam,
                ),
                _InfoLine(
                  icon: Icons.pending_actions_outlined,
                  label: 'Durum',
                  value: _statusLabel(ticket.status),
                ),
                if (ticket.staffNote.isNotEmpty)
                  _InfoLine(
                    icon: Icons.note_alt_outlined,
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
            const SizedBox(height: 16),
            if (readOnly)
              const _ReadOnlyNotice()
            else if (canAssign &&
                (ticket.status == OperationStatus.received ||
                    ticket.status == OperationStatus.assigned))
              FilledButton.icon(
                onPressed: () => _assign(context, ticket),
                icon: const Icon(Icons.group_add_outlined),
                label: const Text('Ekip Görevlendir'),
              ),
            if (canReview &&
                ticket.status == OperationStatus.awaitingApproval) ...[
              FilledButton.icon(
                onPressed: () => OperationsStore.instance.approve(id, by: user),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Tamamlanmayı Onayla'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _returnForWork(context),
                icon: const Icon(Icons.reply_outlined),
                label: const Text('Ekibe Geri Gönder'),
              ),
            ],
            const SizedBox(height: 12),
            const _DemoNotice(),
          ],
        );
      },
    ),
  );
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFE2F1EE),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: _teal,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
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
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _teal, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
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
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFD5E4E1)),
    ),
    child: const Row(
      children: [
        Icon(Icons.visibility_outlined, color: _teal, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Bu rol yalnızca görüntüleme yetkisine sahiptir; talepte değişiklik yapamaz.',
            style: TextStyle(color: _ink, fontSize: 12, height: 1.3),
          ),
        ),
      ],
    ),
  );
}
