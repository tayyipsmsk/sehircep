// P-11.3 – Birim Yöneticisi paneli ve talep listesi

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/search_text.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/screens/manager/manager_ticket_detail.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';

/// Özet kutusundan açılan, yalnızca seçilen durumdaki kayıtları gösteren sayfa.
class ManagerRecordsPage extends StatelessWidget {
  const ManagerRecordsPage({
    super.key,
    required this.title,
    required this.status,
    required this.onlyOpen,
    required this.user,
    this.department,
    this.category,
  });

  final String title;
  final OperationStatus? status;
  final bool onlyOpen;
  final AppUser user;

  /// Verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir.
  final String? department;

  /// Verilirse yalnızca bu kategorideki talepler listelenir (raporlar).
  final String? category;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(title),
    body: SafeArea(
      top: false,
      child: TicketRecordsView(
        user: user,
        status: status,
        onlyOpen: onlyOpen,
        department: department,
        category: category,
      ),
    ),
  );
}

/// Aranabilir talep listesi. Hem ayrı sayfada hem de personel panellerinin
/// "Talepler" sekmesinde kullanılır. Durum ana sayfadan seçilir; burada
/// yalnızca arama ve (kullanıcı iki türü de görüyorsa) tür seçimi vardır.
class TicketRecordsView extends StatefulWidget {
  const TicketRecordsView({
    super.key,
    required this.user,
    this.status,
    this.onlyOpen = false,
    this.department,
    this.category,
    this.title,
    this.intro,
  });

  final AppUser user;
  final OperationStatus? status;
  final bool onlyOpen;

  /// Verilirse yalnızca bu birimin sorumlu olduğu talepler listelenir.
  final String? department;

  /// Verilirse yalnızca bu kategorideki talepler listelenir.
  final String? category;

  /// Verilirse listenin en üstünde büyük başlık olarak gösterilir (sekmeler).
  final String? title;

  /// Verilmezse listenin süzgecine göre yazılır.
  final String? intro;

  @override
  State<TicketRecordsView> createState() => _TicketRecordsViewState();
}

class _TicketRecordsViewState extends State<TicketRecordsView> {
  final _store = OperationsStore.instance;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<OperationTicket> _filtered(List<OperationTicket> all) {
    final text = searchKey(_query);
    return all.where((ticket) {
      if (widget.onlyOpen && ticket.status == OperationStatus.completed) {
        return false;
      }
      if (widget.status != null && ticket.status != widget.status) {
        return false;
      }
      if (widget.department != null &&
          responsibleDepartment(ticket) != widget.department) {
        return false;
      }
      if (widget.category != null && ticket.category != widget.category) {
        return false;
      }
      return text.isEmpty ||
          searchKey(
            '${ticket.title} ${ticket.category} ${ticket.address} '
            '${ticket.assignedTeam}',
          ).contains(text);
    }).toList();
  }

  void _open(OperationTicket ticket) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ManagerTicketDetail(id: ticket.id, user: widget.user),
    ),
  );

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final tickets = _filtered(_store.ticketsFor(widget.user));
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
                widget.intro ??
                    (widget.department != null
                        ? 'Bu birimin sorumlu olduğu talepler'
                        : widget.category != null
                        ? 'Bu kategorideki talepler'
                        : 'Vatandaşların arıza bildirimleri'),
                style: const TextStyle(color: AppBrand.muted, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Talep, kategori, adres veya ekip ara',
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
              const SizedBox(height: 14),
              Text(
                '${tickets.length} talep',
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (tickets.isEmpty)
                const AppPanel(
                  padding: EdgeInsets.zero,
                  child: EmptyStateView(
                    icon: Icons.inbox_outlined,
                    title: 'Talep bulunamadı',
                    message:
                        'Bu listede kayıt yok ya da aramanıza uyan kayıt '
                        'bulunmuyor.',
                  ),
                )
              else
                for (final ticket in tickets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TicketCard(
                      ticket: ticket,
                      onTap: () => _open(ticket),
                    ),
                  ),
            ],
          );
        },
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
                Text(
                  ticket.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppBrand.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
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
                  ticket.address,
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.groups_outlined,
                          size: 15,
                          color: AppBrand.muted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            ticket.assignedTeam.isEmpty
                                ? 'Ekip atanmadı'
                                : ticket.assignedTeam,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppBrand.muted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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
