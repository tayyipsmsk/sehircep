// P-14.4 – Cenaze Duyuruları ve duyuru ayrıntısı

import 'package:flutter/material.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/death_notice.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/services/share_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/city_map.dart';

/// Cenaze duyurularının listelendiği ekranın adı.
const noticesTitle = 'Cenaze Duyuruları';

/// Duyuruyu metin olarak paylaşır; paylaşım açılamazsa panoya kopyalar.
Future<void> shareNotice(BuildContext context, DeathNoticeDraft notice) async {
  final messenger = ScaffoldMessenger.of(context);
  final box = context.findRenderObject() as RenderBox?;
  final plan = notice.plan;
  final shared = await ShareService.instance.shareText(
    [
      'Cenaze duyurusu: ${notice.name}',
      if (plan == null)
        'Cenaze programı henüz belli değil.'
      else ...[
        'Cenaze namazı: ${dateAndTime(plan.at)}, ${plan.prayerText}',
        'Defin yeri: ${plan.cemetery.name}',
      ],
      if (notice.condolence.isNotEmpty) 'Taziye: ${notice.condolence}',
    ].join('\n'),
    subject: 'Cenaze duyurusu',
    origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
  );
  if (shared) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Duyuru metni panoya kopyalandı.')),
    );
}

/// Bildirenin ve Sistem Yöneticisinin duyuruyu kaldırmadan önceki onayı.
Future<bool> confirmNoticeRemoval(
  BuildContext context,
  DeathNotice notice,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppBrand.card,
      surfaceTintColor: Colors.transparent,
      title: const Text('Duyuru kaldırılsın mı?'),
      content: Text(
        notice.graveLocation == null
            ? '${notice.name} için yayımlanan duyuru herkesten kalkar. '
                  'Bu işlem geri alınamaz.'
            : '${notice.name} için yayımlanan duyuru ve mezar yeri kaydı '
                  'silinir. Bu işlem geri alınamaz.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: noticeRemoveColor),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Kaldır'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

const noticeRemoveColor = Color(0xFFB3261E);

/// Cenaze duyurusu kartı. Duyuru listesinde ve bildirimi göndermeden
/// önceki önizlemede aynı görünür.
class NoticeCard extends StatelessWidget {
  const NoticeCard(
    this.notice, {
    super.key,
    required this.now,
    this.preview = false,
    this.manage = false,
    this.onRemove,
    this.onUpdate,
  });

  final DeathNoticeDraft notice;
  final DateTime now;

  /// Önizlemede yol tarifi ve paylaşma düğmeleri gösterilmez.
  final bool preview;

  /// Sistem Yöneticisinin listesinde yol tarifi ve paylaşma yerine
  /// "Duyuruyu Kaldır" düğmesi bulunur; [onRemove] boşken düğme kapalıdır.
  final bool manage;
  final VoidCallback? onRemove;

  /// Verilirse duyuru bu kişinindir; programı ve mezar yerini eklemek için
  /// "Güncelle" düğmesi bulunur.
  final VoidCallback? onUpdate;

  @override
  Widget build(BuildContext context) {
    final plan = notice.plan;
    final (reportedAt, grave) = switch (notice) {
      DeathNotice(:final createdAt, :final graveLocation) => (
        createdAt,
        graveLocation,
      ),
      _ => (now, null),
    };
    return AppPanel(
      margin: EdgeInsets.only(bottom: preview ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (plan == null)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: _Badge(
                          'Program bekleniyor',
                          color: Color(0xFFB07A00),
                        ),
                      ),
                    Text(
                      notice.name,
                      style: const TextStyle(
                        color: AppBrand.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan == null
                          ? '${longDate(reportedAt)} günü bildirildi'
                          : dateAndTime(plan.at),
                      style: const TextStyle(color: AppBrand.muted),
                    ),
                  ],
                ),
              ),
              if (plan != null) ...[
                const SizedBox(width: 8),
                _Badge(nearDay(plan.at, now), color: funeralTeal),
              ],
            ],
          ),
          const Divider(height: 24, color: AppBrand.cardBorder),
          if (plan == null)
            const Text(
              'Cenaze programı henüz belli değil. Belli olunca bu duyuruda '
              'yazacak.',
              style: TextStyle(color: AppBrand.ink, height: 1.4),
            )
          else ...[
            InfoRow(
              icon: Icons.mosque_outlined,
              label: 'Cenaze namazı',
              value: plan.prayerText,
            ),
            InfoRow(
              icon: Icons.landscape_outlined,
              label: 'Defin yeri',
              value: plan.cemetery.name,
            ),
          ],
          if (notice.condolence.isNotEmpty)
            InfoRow(
              icon: Icons.home_outlined,
              label: 'Taziye',
              value: notice.condolence,
            ),
          if (grave != null)
            const InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Mezar yeri',
              value: 'Haritada işaretlendi',
            ),
          if (manage) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FuneralOutlinedButton(
                icon: Icons.delete_outline_rounded,
                label: 'Duyuruyu Kaldır',
                color: noticeRemoveColor,
                onPressed: onRemove,
              ),
            ),
          ] else if (!preview) ...[
            const SizedBox(height: 12),
            if (onUpdate != null) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onUpdate,
                  style: FilledButton.styleFrom(
                    backgroundColor: funeralTeal,
                    minimumSize: const Size(0, 44),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Güncelle'),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                if (plan != null) ...[
                  Expanded(
                    child: FuneralOutlinedButton(
                      icon: Icons.directions_outlined,
                      label: grave == null ? 'Yol Tarifi' : 'Mezara Yol Tarifi',
                      onPressed: () => openDirections(
                        context,
                        grave ?? plan.cemetery.location,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Builder(
                    builder: (context) => FuneralOutlinedButton(
                      icon: Icons.share_outlined,
                      label: 'Paylaş',
                      onPressed: () => shareNotice(context, notice),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Törenin günü ya da programın beklendiği.
class _Badge extends StatelessWidget {
  const _Badge(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
