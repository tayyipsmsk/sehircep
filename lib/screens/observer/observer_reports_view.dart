// P-19.2 – Raporlar

import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/providers/organization_store.dart';
import 'package:sehircep/screens/manager/manager_records_page.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Gözlemcinin "Raporlar" sekmesi: talepleri süreç aşamasına, birime ve
/// kategoriye göre dağılımıyla gösterir. Her satır ilgili kayıtları salt
/// okunur bir listede açar.
class ObserverReportsView extends StatelessWidget {
  const ObserverReportsView({
    super.key,
    required this.user,
    required this.tickets,
  });

  final AppUser user;
  final List<OperationTicket> tickets;

  void _showRecords(
    BuildContext context,
    String title, {
    OperationStatus? status,
    String? department,
    String? category,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ManagerRecordsPage(
        title: title,
        status: status,
        onlyOpen: department != null,
        department: department,
        category: category,
        user: user,
      ),
    ),
  );

  /// Sayıya göre çoktan aza; eşitlikte ilk sıradaki önde kalır.
  static List<(String, int)> _sorted(Map<String, int> counts) {
    final names = counts.keys.toList();
    return [for (final name in names) (name, counts[name]!)]..sort((a, b) {
      final byCount = b.$2.compareTo(a.$2);
      return byCount != 0
          ? byCount
          : names.indexOf(a.$1).compareTo(names.indexOf(b.$1));
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = tickets.length;
    final byStatus = {
      for (final status in OperationStatus.process)
        status: tickets.where((t) => t.status == status).length,
    };
    final open = tickets
        .where((t) => t.status != OperationStatus.completed)
        .toList();

    // Birimler: tanımlı tüm birimler (açık talebi olmayanlar da) ve
    // listeden kaldırılmış olsa bile sorumlu görünen birimler.
    final byDepartment = <String, int>{
      for (final name in OrganizationStore.instance.departments) name: 0,
    };
    for (final ticket in open) {
      final name = responsibleDepartment(ticket);
      byDepartment[name] = (byDepartment[name] ?? 0) + 1;
    }
    final departments = _sorted(byDepartment);
    final departmentMax = departments.isEmpty || departments.first.$2 == 0
        ? 1
        : departments.first.$2;

    final byCategory = <String, int>{};
    for (final ticket in tickets) {
      byCategory[ticket.category] = (byCategory[ticket.category] ?? 0) + 1;
    }
    final categories = _sorted(byCategory);
    final categoryMax = categories.isEmpty ? 1 : categories.first.$2;

    String share(int count) =>
        total == 0 ? '%0' : '%${(count * 100 / total).round()}';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: const ValueKey('observer-reports-scroll'),
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          children: [
            const SizedBox(height: 8),
            const Text(
              'Raporlar',
              style: TextStyle(
                color: AppBrand.ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Belediye genelindeki taleplerin dağılımı',
              style: TextStyle(color: AppBrand.muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            _ReportCard(
              key: const ValueKey('report-status'),
              icon: Icons.timeline_rounded,
              title: 'Süreç durumu',
              trailing: '$total talep',
              children: [
                _StackedBar(
                  segments: [
                    for (final status in OperationStatus.process)
                      (byStatus[status]!, operationStatusColor(status)),
                  ],
                ),
                const SizedBox(height: 6),
                for (final status in OperationStatus.process)
                  _ReportRow(
                    key: ValueKey('report-status-${status.name}'),
                    label: operationStatusLabel(status),
                    value: byStatus[status]!,
                    dot: operationStatusColor(status),
                    share: share(byStatus[status]!),
                    onTap: () => _showRecords(
                      context,
                      operationStatusLabel(status),
                      status: status,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _ReportCard(
              key: const ValueKey('report-departments'),
              icon: Icons.account_tree_outlined,
              title: 'Birimlere göre açık talepler',
              trailing: '${open.length} açık',
              children: [
                for (final (name, count) in departments)
                  _ReportRow(
                    key: ValueKey('report-department-$name'),
                    label: name,
                    value: count,
                    fraction: count / departmentMax,
                    onTap: () => _showRecords(context, name, department: name),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _ReportCard(
              key: const ValueKey('report-categories'),
              icon: Icons.category_outlined,
              title: 'Kategorilere göre talepler',
              trailing: '${categories.length} kategori',
              children: [
                if (categories.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 2, 4, 8),
                    child: Text(
                      'Henüz talep bulunmuyor.',
                      style: TextStyle(color: AppBrand.muted, fontSize: 12.5),
                    ),
                  ),
                for (final (name, count) in categories)
                  _ReportRow(
                    key: ValueKey('report-category-$name'),
                    label: name,
                    value: count,
                    fraction: count / categoryMax,
                    onTap: () => _showRecords(context, name, category: name),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const SampleNote(
              'Raporlar, taleplerin güncel durumundan anlık hesaplanır.',
            ),
          ],
        ),
      ),
    );
  }
}

/// Başlıklı rapor kartı; Sistem Yöneticisi ana sayfasındaki birim kartıyla
/// aynı biçim.
class _ReportCard extends StatelessWidget {
  const _ReportCard({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 8, 6),
    decoration: BoxDecoration(
      color: AppBrand.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppBrand.cardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 0, 6, 8),
          child: Row(
            children: [
              Icon(icon, color: AppBrand.primaryDark, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                trailing,
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ...children,
      ],
    ),
  );
}

/// Süreç aşamalarının toplam içindeki payını gösteren tek parça çubuk.
class _StackedBar extends StatelessWidget {
  const _StackedBar({required this.segments});

  final List<(int, Color)> segments;

  @override
  Widget build(BuildContext context) {
    final filled = segments.where((s) => s.$1 > 0).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 12,
          child: filled.isEmpty
              ? const ColoredBox(color: AppBrand.softTint)
              : Row(
                  children: [
                    for (var i = 0; i < filled.length; i++)
                      Expanded(
                        flex: filled[i].$1,
                        child: Container(
                          margin: EdgeInsets.only(
                            right: i == filled.length - 1 ? 0 : 2,
                          ),
                          color: filled[i].$2,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Rapor satırı: ad, isteğe bağlı renk noktası ya da oran çubuğu, sayı ve
/// pay. Dokununca ilgili kayıtlar açılır.
class _ReportRow extends StatelessWidget {
  const _ReportRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.dot,
    this.fraction,
    this.share,
  });

  final String label;
  final int value;
  final VoidCallback onTap;
  final Color? dot;
  final double? fraction;
  final String? share;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 7, 0, 7),
      child: Row(
        children: [
          if (dot != null) ...[
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 5,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (fraction != null) ...[
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 8,
                  backgroundColor: AppBrand.softTint,
                  color: AppBrand.primary,
                ),
              ),
            ),
          ],
          SizedBox(
            width: 30,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppBrand.ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (share != null)
            SizedBox(
              width: 44,
              child: Text(
                share!,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: AppBrand.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppBrand.muted.withValues(alpha: .55),
          ),
        ],
      ),
    ),
  );
}
