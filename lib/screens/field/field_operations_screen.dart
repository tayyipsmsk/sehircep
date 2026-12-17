import 'package:flutter/material.dart';

import 'package:kentbag/core/access/access_rules.dart';
import 'package:kentbag/providers/operations_store.dart';

const _ink = Color(0xFF102F31);
const _teal = Color(0xFF07575E);
const _muted = Color(0xFF64797A);
const _bg = Color(0xFFF2F7F6);
const _line = Color(0xFFDDE9E6);

/// Varsayılan kullanıcı: birimi belirtilmemiş saha görevlisi, tüm ekiplerin
/// görevlerini görür (testler ve önizleme için).
const _allTeamsUser = AppUser(
  id: 'demo-field',
  name: 'Saha Görevlisi',
  email: 'usta@demo.com',
  role: UserRole.fieldTeam,
);

/// Saha ekibinin görev ekranı. Kullanıcı yalnızca kendi ekibine atanmış
/// görevleri görür ve yürütür. Veriler demo oturumundadır.
class FieldOperationsScreen extends StatelessWidget {
  const FieldOperationsScreen({
    super.key,
    required this.onLogout,
    this.user = _allTeamsUser,
  });
  final ValueChanged<BuildContext> onLogout;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final store = OperationsStore.instance;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Material(
              color: _teal,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 9, 8, 9),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFDBF1E9),
                      child: Icon(Icons.engineering_outlined, color: _teal),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Saha Görevlisi',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            user.department == null
                                ? 'Demo · Tüm ekipler'
                                : '${user.name} · ${user.department}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFC4E6DF),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Çıkış Yap',
                      onPressed: () => onLogout(context),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([store, AccessControl.instance]),
                builder: (context, _) {
                  final jobs = {
                    for (final t in store.ticketsFor(user))
                      if (t.assignedTeam.isNotEmpty) t.id: t,
                  };
                  final history = store.fieldActivities.where(
                    (a) => jobs.containsKey(a.ticketId),
                  );
                  final recent = history.take(5).toList();
                  // En son üzerinde çalışılan işi öne al; hazır örneklerde etkinlik olmayabilir.
                  final current =
                      history
                          .map((a) => jobs[a.ticketId]!)
                          .where((t) => t.status == OperationStatus.inProgress)
                          .firstOrNull ??
                      jobs.values
                          .where((t) => t.status == OperationStatus.inProgress)
                          .firstOrNull;
                  return LayoutBuilder(
                    builder: (context, box) {
                      final compact = box.maxHeight < 650;
                      final gap = compact ? 6.0 : 10.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Kısa ekranlarda ve büyük yazıda da alt listeye yer bırak.
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: box.maxHeight * .77,
                              ),
                              child: SingleChildScrollView(
                                primary: false,
                                physics: const ClampingScrollPhysics(),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(height: gap),
                                    const Text(
                                      'Görevlerine genel bakış',
                                      style: _sectionStyle,
                                    ),
                                    SizedBox(height: gap),
                                    for (final group in _TaskGroup.values) ...[
                                      _GroupTile(
                                        group: group,
                                        count: jobs.values
                                            .where(
                                              (t) => group.includes(t.status),
                                            )
                                            .length,
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                _GroupPage(group: group, user: user),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: gap),
                                    ],
                                    _CurrentTask(ticket: current, user: user),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: gap),
                            const Text('Son İşlemler', style: _sectionStyle),
                            const SizedBox(height: 4),
                            Expanded(
                              child: recent.isEmpty
                                  ? const Center(
                                      child: Text('Henüz görev işlemi yok.'),
                                    )
                                  : ListView.separated(
                                      key: const ValueKey('field-recent'),
                                      primary: false,
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      itemCount: recent.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 6),
                                      itemBuilder: (_, i) {
                                        final a = recent[i],
                                            t = jobs[a.ticketId]!;
                                        return _ActivityTile(
                                          ticket: t,
                                          activity: a,
                                          user: user,
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _sectionStyle = TextStyle(
  color: _ink,
  fontSize: 17,
  fontWeight: FontWeight.w800,
);

void _openTask(BuildContext context, OperationTicket ticket, AppUser user) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _TaskDetail(ticketId: ticket.id, user: user),
      ),
    );

enum _TaskGroup {
  active('Aktif', Icons.handyman_outlined, _teal),
  approval('Onayda', Icons.pending_actions_outlined, Color(0xFF926005)),
  done('Tamamlanan', Icons.task_alt_rounded, Color(0xFF278257));

  const _TaskGroup(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
  bool includes(OperationStatus s) => switch (this) {
    _TaskGroup.active =>
      s == OperationStatus.assigned || s == OperationStatus.inProgress,
    _TaskGroup.approval => s == OperationStatus.awaitingApproval,
    _TaskGroup.done => s == OperationStatus.completed,
  };
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.ticket,
    required this.activity,
    required this.user,
  });
  final OperationTicket ticket;
  final OperationActivity activity;
  final AppUser user;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openTask(context, ticket, user),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFE3F2EE),
              child: Icon(Icons.history_rounded, size: 18, color: _teal),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${activity.label}${activity.isSample ? ' · Örnek' : ''}',
                    style: const TextStyle(
                      color: _teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    ticket.title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (ticket.address.isNotEmpty)
                    Text(
                      ticket.address,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDate(activity.time),
                    style: const TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _muted, size: 18),
          ],
        ),
      ),
    ),
  );
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.group,
    required this.count,
    required this.onTap,
  });
  final _TaskGroup group;
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: _line),
    ),
    child: InkWell(
      key: ValueKey('field-group-${group.name}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: group.color.withValues(alpha: .10),
              child: Icon(group.icon, color: group.color, size: 17),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Text(
                '${group.label} ($count)',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: _ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              flex: 3,
              child: const Text(
                'Tümünü Gör',
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: _teal,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 17, color: _teal),
          ],
        ),
      ),
    ),
  );
}

class _CurrentTask extends StatelessWidget {
  const _CurrentTask({required this.ticket, required this.user});
  final OperationTicket? ticket;
  final AppUser user;
  @override
  Widget build(BuildContext context) {
    final t = ticket;
    return Material(
      color: const Color(0xFFE3F2EE),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: const ValueKey('field-current'),
        onTap: t == null ? null : () => _openTask(context, t, user),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.engineering_outlined,
                    size: 18,
                    color: _teal,
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      'Üzerinde çalışılan görev',
                      style: TextStyle(
                        color: _teal,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (t != null)
                    const Icon(Icons.chevron_right_rounded, color: _teal),
                ],
              ),
              const SizedBox(height: 10),
              if (t == null)
                const Text(
                  'Henüz başlanmış bir görev yok. Aktif listesinden atanmış bir görevi başlatabilirsin.',
                )
              else ...[
                Text(
                  t.title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                _FocusLine(
                  Icons.location_on_outlined,
                  t.address.isEmpty ? 'Adres belirtilmedi' : t.address,
                ),
                _FocusLine(Icons.groups_outlined, t.assignedTeam),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _StatusPill(t.status),
                    _SmallTag(t.category),
                    if (t.isSample) const _SmallTag('Örnek kayıt'),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FocusLine extends StatelessWidget {
  const _FocusLine(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        Icon(icon, size: 16, color: _teal),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: const TextStyle(color: _ink, fontSize: 13)),
        ),
      ],
    ),
  );
}

class _GroupPage extends StatefulWidget {
  const _GroupPage({required this.group, required this.user});
  final _TaskGroup group;
  final AppUser user;
  @override
  State<_GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<_GroupPage> {
  String _query = '';
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      title: Text(
        widget.group == _TaskGroup.approval
            ? 'Onay Bekleyen Görevler'
            : '${widget.group.label} Görevler',
      ),
    ),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: OperationsStore.instance,
        builder: (context, _) {
          final jobs =
              OperationsStore.instance
                  .ticketsFor(widget.user)
                  .where(
                    (t) =>
                        t.assignedTeam.isNotEmpty &&
                        widget.group.includes(t.status) &&
                        '${t.title} ${t.category} ${t.address} ${t.id} ${t.assignedTeam}'
                            .toLowerCase()
                            .contains(_query.trim().toLowerCase()),
                  )
                  .toList()
                ..sort((a, b) {
                  final priority = _rank(a.status).compareTo(_rank(b.status));
                  return priority != 0
                      ? priority
                      : b.createdAt.compareTo(a.createdAt);
                });
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            children: [
              TextField(
                onChanged: (s) => setState(() => _query = s),
                decoration: InputDecoration(
                  hintText: 'Görev, adres veya ekip ara',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (jobs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  child: Text(
                    _query.trim().isEmpty
                        ? 'Bu durumda görev yok.'
                        : 'Aramanla eşleşen görev yok.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final ticket in jobs) ...[
                _TaskCard(
                  ticket: ticket,
                  onTap: () => _openTask(context, ticket, widget.user),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    ),
  );
}

int _rank(OperationStatus status) => switch (status) {
  OperationStatus.inProgress => 0,
  OperationStatus.assigned => 1,
  OperationStatus.awaitingApproval => 2,
  OperationStatus.completed => 3,
  OperationStatus.received => 4,
};

String _statusText(OperationStatus status) => switch (status) {
  OperationStatus.received => 'Alındı',
  OperationStatus.assigned => 'Atandı',
  OperationStatus.inProgress => 'Devam Ediyor',
  OperationStatus.awaitingApproval => 'Onay Bekliyor',
  OperationStatus.completed => 'Tamamlandı',
};

Color _statusColor(OperationStatus status) => switch (status) {
  OperationStatus.received => const Color(0xFF627B7A),
  OperationStatus.assigned => const Color(0xFF1C6D94),
  OperationStatus.inProgress => const Color(0xFFAB7300),
  OperationStatus.awaitingApproval => const Color(0xFF9A6D00),
  OperationStatus.completed => const Color(0xFF278257),
};

String _formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final OperationStatus status;
  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusText(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.ticket, required this.onTap});
  final OperationTicket ticket;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F2EE),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    ticket.kind == OperationKind.funeral
                        ? Icons.volunteer_activism_outlined
                        : Icons.handyman_outlined,
                    color: _teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.kind == OperationKind.funeral
                            ? 'Cenaze & Defin'
                            : 'Saha & Altyapı',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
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
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _StatusPill(ticket.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 17, color: _muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    ticket.address.isEmpty
                        ? 'Adres belirtilmedi'
                        : ticket.address,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _SmallTag(
                  ticket.assignedTeam.isEmpty
                      ? 'Ekip belirtilmedi'
                      : ticket.assignedTeam,
                ),
                if (ticket.isSample) const _SmallTag('Örnek kayıt'),
                Text(
                  _formatDate(ticket.createdAt),
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Görevi incele  ›',
                style: TextStyle(
                  color: _teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SmallTag extends StatelessWidget {
  const _SmallTag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: const Color(0xFFF1F6F5),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: const TextStyle(
        color: _teal,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _TaskDetail extends StatefulWidget {
  const _TaskDetail({required this.ticketId, required this.user});
  final String ticketId;
  final AppUser user;
  @override
  State<_TaskDetail> createState() => _TaskDetailState();
}

class _TaskDetailState extends State<_TaskDetail> {
  final _store = OperationsStore.instance;
  final _note = TextEditingController();
  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(OperationTicket ticket) async {
    final text = _note.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen yapılan iş için kısa bir not ekleyin.'),
        ),
      );
      return;
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yönetici onayına gönder'),
        content: const Text(
          'Görev notunuz yöneticiye iletilmek üzere demo oturumuna kaydedilecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    final sent = _store.submitForApproval(ticket.id, text, by: widget.user);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Görev demo oturumunda onaya gönderildi.'
              : 'Görev durumu değişti; işlem kaydedilemedi.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'Görev Detayı',
        style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
      ),
      foregroundColor: _ink,
    ),
    body: SafeArea(
      child: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final matches = _store
              .ticketsFor(widget.user)
              .where((item) => item.id == widget.ticketId);
          if (matches.isEmpty) {
            return const Center(child: Text('Görev bulunamadı.'));
          }
          final ticket = matches.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatusPill(ticket.status),
                        _SmallTag(
                          ticket.kind == OperationKind.funeral
                              ? 'Cenaze & Defin'
                              : 'Saha & Altyapı',
                        ),
                        if (ticket.isSample) const _SmallTag('Örnek kayıt'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ticket.title,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Görev kodu: ${ticket.id}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Oluşturulma: ${_formatDate(ticket.createdAt)}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _InfoSection(
                title: 'Görev bilgileri',
                children: [
                  _InfoRow(
                    icon: Icons.groups_outlined,
                    label: 'Atanan ekip',
                    value: ticket.assignedTeam.isEmpty
                        ? 'Belirtilmedi'
                        : ticket.assignedTeam,
                  ),
                  _InfoRow(
                    icon: Icons.category_outlined,
                    label: 'Kategori',
                    value: ticket.category,
                  ),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Adres',
                    value: ticket.address.isEmpty
                        ? 'Belirtilmedi'
                        : ticket.address,
                  ),
                  if (ticket.description.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.notes_rounded,
                      label: 'Açıklama',
                      value: ticket.description,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.services.isNotEmpty)
                    _InfoRow(
                      icon: Icons.volunteer_activism_outlined,
                      label: 'Talep edilen hizmetler',
                      value: ticket.services.join('\n'),
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.deceasedName.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Vefat eden kişi',
                      value: ticket.deceasedName,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.relationship.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.people_outline_rounded,
                      label: 'Başvuranın yakınlığı',
                      value: ticket.relationship,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.locationType.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Bulunduğu yer',
                      value: ticket.locationType,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.tentAddress.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Taziye çadırı adresi',
                      value: ticket.tentAddress,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.tentDetails.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.notes_rounded,
                      label: 'Çadır / alan bilgisi',
                      value: ticket.tentDetails,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.contactName.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'İletişim kişisi',
                      value: ticket.contactName,
                    ),
                  if (ticket.kind == OperationKind.funeral &&
                      ticket.contactPhone.trim().isNotEmpty)
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Telefon',
                      value: ticket.contactPhone,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F1ED),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, size: 20, color: _teal),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Demo: Yol tarifi, fotoğraf ve gerçek ekip bağlantısı henüz etkin değil. Durumlar vatandaş ekranına aktarılmaz.',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (ticket.staffNote.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                _InfoSection(
                  title: 'Ekip notu',
                  children: [
                    Text(
                      ticket.staffNote,
                      style: const TextStyle(color: _ink, height: 1.4),
                    ),
                  ],
                ),
              ],
              if (ticket.managerNote.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                _InfoSection(
                  title: 'Yönetici notu',
                  children: [
                    Text(
                      ticket.managerNote,
                      style: const TextStyle(color: _ink, height: 1.4),
                    ),
                  ],
                ),
              ],
              if (ticket.status == OperationStatus.inProgress) ...[
                const SizedBox(height: 14),
                _InfoSection(
                  title: 'Yapılan çalışma',
                  children: [
                    const Text(
                      'Yöneticiye göndermeden önce yapılan işi kısaca açıklayın.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 9),
                    TextField(
                      controller: _note,
                      minLines: 3,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Çalışma notu ekleyin',
                        filled: true,
                        fillColor: _bg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: _line),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              if (!widget.user.can(Permission.workOnTasks))
                const Center(
                  child: Text(
                    'Bu rolün görev üzerinde işlem yetkisi yok.',
                    style: TextStyle(color: _muted, fontWeight: FontWeight.w700),
                  ),
                )
              else if (ticket.status == OperationStatus.assigned)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final started = _store.start(ticket.id, by: widget.user);
                      if (!started) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Görev durumu değişti; işlem kaydedilemedi.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Görevi Başlat'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                )
              else if (ticket.status == OperationStatus.inProgress)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _submit(ticket),
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Yönetici Onayına Gönder'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                )
              else if (ticket.status == OperationStatus.awaitingApproval)
                const Center(
                  child: Text(
                    'Yönetici onayı bekleniyor.',
                    style: TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else if (ticket.status == OperationStatus.completed)
                const Center(
                  child: Text(
                    'Görev tamamlandı.',
                    style: TextStyle(color: _teal, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          );
        },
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
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: _teal),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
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
