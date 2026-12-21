import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/screens/field/field_task_detail.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Saha ekibinin görevlerini durumlarına göre üç gruba ayırır.
enum FieldTaskGroup {
  active(
    'Aktif',
    'Aktif Görevler',
    'Başlanmayı bekleyen ve üzerinde çalışılan görevler',
    'Yeni görev atandığında burada görünecek.',
    Icons.handyman_outlined,
  ),
  approval(
    'Onayda',
    'Onay Bekleyen Görevler',
    'Yönetici onayına gönderdiğiniz görevler',
    'Onaya gönderdiğiniz görevler burada görünür.',
    Icons.pending_actions_outlined,
  ),
  done(
    'Tamamlanan',
    'Tamamlanan Görevler',
    'Yöneticinin onaylayarak kapattığı görevler',
    'Onaylanan görevler burada listelenir.',
    Icons.task_alt_rounded,
  );

  const FieldTaskGroup(
    this.label,
    this.title,
    this.description,
    this.emptyMessage,
    this.icon,
  );

  final String label;
  final String title;
  final String description;
  final String emptyMessage;
  final IconData icon;

  bool includes(OperationStatus status) => switch (this) {
    FieldTaskGroup.active =>
      status == OperationStatus.assigned ||
          status == OperationStatus.inProgress,
    FieldTaskGroup.approval => status == OperationStatus.awaitingApproval,
    FieldTaskGroup.done => status == OperationStatus.completed,
  };
}

/// Yöneticinin düzeltme isteyip geri gönderdiği görevlerin vurgu rengi.
const fieldReturnColor = Color(0xFFAD7005);

/// Kullanıcının ekibine atanmış görevler; henüz atanmamış talepler saha
/// ekibine görünmez.
List<OperationTicket> fieldTasksFor(AppUser user) => OperationsStore.instance
    .ticketsFor(user)
    .where((t) => t.assignedTeam.isNotEmpty)
    .toList(growable: false);

/// Yönetici düzeltme notuyla geri gönderdiyse ve görev hâlâ ekipteyse true.
bool fieldTaskReturned(OperationTicket ticket) =>
    ticket.managerNote.isNotEmpty &&
    (ticket.status == OperationStatus.assigned ||
        ticket.status == OperationStatus.inProgress);

void openFieldTask(
  BuildContext context,
  OperationTicket ticket,
  AppUser user,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => FieldTaskDetail(id: ticket.id, user: user),
  ),
);

int _rank(OperationStatus status) => switch (status) {
  OperationStatus.inProgress => 0,
  OperationStatus.assigned => 1,
  OperationStatus.awaitingApproval => 2,
  OperationStatus.completed => 3,
  OperationStatus.received => 4,
};

/// Ana sayfadaki "Görev durumu" şeridinden açılan, tek gruplu sayfa.
class FieldTaskListPage extends StatelessWidget {
  const FieldTaskListPage({super.key, required this.group, required this.user});

  final FieldTaskGroup group;
  final AppUser user;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(group.title),
    body: SafeArea(
      top: false,
      child: FieldTaskListView(
        user: user,
        initialGroup: group,
        showGroupChips: false,
      ),
    ),
  );
}

/// Aranabilir görev listesi. "Görevlerim" sekmesinde grup seçimiyle, ayrı
/// sayfada tek grupla kullanılır.
class FieldTaskListView extends StatefulWidget {
  const FieldTaskListView({
    super.key,
    required this.user,
    this.initialGroup = FieldTaskGroup.active,
    this.showGroupChips = true,
    this.title,
    this.intro,
  });

  final AppUser user;
  final FieldTaskGroup initialGroup;
  final bool showGroupChips;

  /// Verilirse listenin en üstünde büyük başlık olarak gösterilir (sekme).
  final String? title;

  /// Verilmezse seçili grubun açıklaması yazılır.
  final String? intro;

  @override
  State<FieldTaskListView> createState() => _FieldTaskListViewState();
}

class _FieldTaskListViewState extends State<FieldTaskListView> {
  final _search = TextEditingController();
  late FieldTaskGroup _group = widget.initialGroup;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: AnimatedBuilder(
        animation: OperationsStore.instance,
        builder: (context, _) {
          final all = fieldTasksFor(widget.user);
          final text = searchKey(_query);
          final tasks =
              all
                  .where(
                    (t) =>
                        _group.includes(t.status) &&
                        (text.isEmpty ||
                            searchKey('${t.title} ${t.category} ${t.address}')
                                .contains(text)),
                  )
                  .toList()
                ..sort((a, b) {
                  final order = _rank(a.status).compareTo(_rank(b.status));
                  return order != 0
                      ? order
                      : b.createdAt.compareTo(a.createdAt);
                });
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
            children: [
              if (widget.title != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.title!,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                widget.intro ?? _group.description,
                style: const TextStyle(color: AppBrand.muted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Görev, kategori veya adres ara',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                  isDense: true,
                  filled: true,
                  fillColor: AppBrand.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppBrand.cardBorder),
                  ),
                ),
              ),
              if (widget.showGroupChips) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final group in FieldTaskGroup.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: AppChoiceChip(
                            key: ValueKey('field-chip-${group.name}'),
                            label:
                                '${group.label} (${all.where((t) => group.includes(t.status)).length})',
                            icon: group.icon,
                            selected: _group == group,
                            onSelected: () => setState(() => _group = group),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                '${tasks.length} görev',
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (tasks.isEmpty)
                AppPanel(
                  padding: EdgeInsets.zero,
                  child: EmptyStateView(
                    icon: text.isEmpty ? _group.icon : Icons.search_off_rounded,
                    title: text.isEmpty
                        ? 'Bu grupta görev yok'
                        : 'Görev bulunamadı',
                    message: text.isEmpty
                        ? _group.emptyMessage
                        : 'Aramayı değiştirmeyi deneyin.',
                  ),
                )
              else
                for (final task in tasks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FieldTaskCard(
                      ticket: task,
                      onTap: () => openFieldTask(context, task, widget.user),
                    ),
                  ),
              const SizedBox(height: 6),
              const SampleNote(
                'Görev durumları şimdilik yalnızca bu oturumda saklanır.',
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// Görev kartı: tür ikonu, kategori, başlık, adres, durum ve tarih.
class FieldTaskCard extends StatelessWidget {
  const FieldTaskCard({super.key, required this.ticket, required this.onTap});

  final OperationTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final funeral = ticket.kind == OperationKind.funeral;
    return OperationCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintedIcon(operationIcon(ticket), size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        funeral ? 'Cenaze & Defin' : ticket.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (ticket.isSample) ...[
                      const SizedBox(width: 6),
                      const OperationSampleTag(),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  ticket.title,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ticket.address.isEmpty
                      ? 'Adres belirtilmedi'
                      : ticket.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OperationStatusBadge(ticket.status),
                    if (fieldTaskReturned(ticket))
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: fieldReturnColor.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Düzeltme istendi',
                          style: TextStyle(
                            color: fieldReturnColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    Text(
                      operationDate(ticket.createdAt),
                      style: const TextStyle(
                        color: AppBrand.muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppBrand.muted),
        ],
      ),
    );
  }
}
