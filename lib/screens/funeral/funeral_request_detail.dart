import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

/// Vatandaşın oluşturduğu cenaze talebinin ayrıntısı ve süreci.
class FuneralRequestDetailScreen extends StatefulWidget {
  const FuneralRequestDetailScreen({
    super.key,
    required this.title,
    required this.code,
    required this.date,
    required this.services,
    required this.status,
    this.location,
    this.initialNote,
    this.noticeRequested = false,
  });

  /// Vefat eden kişinin adı.
  final String title;
  final String code;
  final DateTime date;
  final List<String> services;
  final String status;
  final String? location;
  final String? initialNote;

  /// Aile vefat ilanı yayımlanmasını istedi.
  final bool noticeRequested;

  @override
  State<FuneralRequestDetailScreen> createState() =>
      _FuneralRequestDetailScreenState();
}

class _FuneralRequestDetailScreenState
    extends State<FuneralRequestDetailScreen> {
  static const _stages = [
    ('Talep Alındı', 'Alındı'),
    ('Ekip Yönlendirildi', 'Ekip Yönlendirildi'),
    ('Planlandı', 'Planlandı'),
    ('Tamamlandı', 'Tamamlandı'),
  ];

  late String? _note = widget.initialNote;

  String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}.${two(date.month)}.${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: _note);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Talep notu'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 250,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Eklemek istediğiniz not',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null) return;
    setState(() => _note = result);
  }

  @override
  Widget build(BuildContext context) {
    final currentStage = _stages.indexWhere((s) => s.$2 == widget.status);
    final hasNote = _note != null && _note!.isNotEmpty;
    return Scaffold(
      backgroundColor: AppBrand.background,
      appBar: AppBar(
        backgroundColor: AppBrand.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: const Text(
          'Cenaze Talebi Detayı',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ReportStatusChip(widget.status),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Cenaze ve defin talebi',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontSize: 23,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Talep No: ${widget.code}',
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppPanel(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Column(
                          children: [
                            InfoRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Vefat eden',
                              value: widget.title,
                            ),
                            if (widget.location != null &&
                                widget.location!.isNotEmpty)
                              InfoRow(
                                icon: Icons.location_on_outlined,
                                label: 'Bulunduğu yer',
                                value: widget.location!,
                              ),
                            InfoRow(
                              icon: Icons.event_outlined,
                              label: 'Oluşturulma',
                              value: _formatDate(widget.date),
                            ),
                            InfoRow(
                              icon: Icons.feed_outlined,
                              label: 'Vefat ilanı',
                              value: widget.noticeRequested
                                  ? 'Onaydan sonra yayımlanacak'
                                  : 'İstenmedi',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'İstenen Hizmetler',
                              style: TextStyle(
                                color: AppBrand.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final service in widget.services)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: funeralTeal,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        service,
                                        style: const TextStyle(
                                          color: AppBrand.ink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (hasNote) ...[
                        const SizedBox(height: 12),
                        AppPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.notes_rounded,
                                    size: 20,
                                    color: funeralTeal,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Not',
                                    style: TextStyle(
                                      color: funeralTeal,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _note!,
                                style: const TextStyle(
                                  color: AppBrand.ink,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      const Text(
                        'Süreç Takibi',
                        style: TextStyle(
                          color: AppBrand.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppPanel(
                        padding: const EdgeInsets.fromLTRB(14, 16, 14, 2),
                        child: Column(
                          children: [
                            for (var i = 0; i < _stages.length; i++)
                              _TimelineStep(
                                title: _stages[i].$1,
                                subtitle: i == 0
                                    ? _formatDate(widget.date)
                                    : i <= currentStage
                                    ? 'Tamamlandı'
                                    : 'Bekleniyor',
                                done: i <= currentStage,
                                lineDone: i < currentStage,
                                last: i == _stages.length - 1,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  decoration: const BoxDecoration(
                    color: AppBrand.card,
                    border: Border(top: BorderSide(color: AppBrand.cardBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => callFuneralHotline(context),
                          style: FilledButton.styleFrom(
                            backgroundColor: funeralTeal,
                            minimumSize: const Size(0, 48),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: const Icon(Icons.call_outlined, size: 19),
                          label: const FittedBox(
                            child: Text('Cenaze Hattını Ara'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _editNote,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: funeralTeal,
                            side: const BorderSide(color: funeralTeal),
                            minimumSize: const Size(0, 48),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.edit_note_rounded, size: 20),
                          label: FittedBox(
                            child: Text(hasNote ? 'Notu Düzenle' : 'Not Ekle'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.lineDone,
    required this.last,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool lineDone;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 26,
          child: Column(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: done ? funeralTeal : AppBrand.cardBorder,
                child: Icon(
                  done ? Icons.check : Icons.circle,
                  color: Colors.white,
                  size: done ? 15 : 8,
                ),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: lineDone ? funeralTeal : AppBrand.cardBorder,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: done ? AppBrand.ink : AppBrand.muted,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppBrand.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
