import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sehircep/core/access/access_rules.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/operations_store.dart';
import 'package:sehircep/screens/field/field_task_list.dart';
import 'package:sehircep/screens/staff/operation_widgets.dart';
import 'package:sehircep/services/photo_service.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/empty_state_view.dart';
import 'package:sehircep/widgets/photo_source_sheet.dart';

/// Saha görevlisinin görev ayrıntısı. Görevi başlatma ve yönetici onayına
/// gönderme düğmeleri ekranın altında sabit durur.
class FieldTaskDetail extends StatefulWidget {
  const FieldTaskDetail({super.key, required this.id, required this.user});

  final String id;
  final AppUser user;

  @override
  State<FieldTaskDetail> createState() => _FieldTaskDetailState();
}

class _FieldTaskDetailState extends State<FieldTaskDetail> {
  final _store = OperationsStore.instance;
  final _note = TextEditingController();
  final _scroll = ScrollController();

  /// Çalışma bittikten sonra çekilen, isteğe bağlı fotoğraf.
  Uint8List? _photo;

  /// İşlem kaydedilirken düğme kapalıdır.
  bool _busy = false;

  @override
  void dispose() {
    _scroll.dispose();
    _note.dispose();
    super.dispose();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _run(
    Future<String?> Function() action, {
    required String success,
  }) async {
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return false;
    setState(() => _busy = false);
    _notify(error ?? success);
    return error == null;
  }

  Future<void> _start(OperationTicket ticket) => _run(
    () => _store.start(ticket.id, by: widget.user),
    success: 'Görev başlatıldı. Kolay gelsin!',
  );

  Future<void> _addPhoto() async {
    try {
      final photo = await pickPhotoWithSheet(context);
      if (photo != null && mounted) setState(() => _photo = photo);
    } on AppFailure catch (failure) {
      if (mounted) _notify(failure.message);
    }
  }

  Future<void> _submit(OperationTicket ticket) async {
    final text = _note.text.trim();
    if (text.isEmpty) {
      _notify('Lütfen yapılan iş için kısa bir not ekleyin.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppBrand.card,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Yönetici Onayına Gönder',
          style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Çalışma notunuz birim yöneticisine iletilecek. Yönetici onaylayınca '
          'görev tamamlanmış sayılır; notunuz ve fotoğrafınız vatandaşa '
          'gösterilir.',
          style: TextStyle(color: AppBrand.muted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppBrand.primary),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final sent = await _run(
      () => _store.submitForApproval(
        ticket.id,
        text,
        by: widget.user,
        afterPhoto: _photo,
      ),
      success: 'Görev yönetici onayına gönderildi.',
    );
    if (!sent) return;
    _note.clear();
    setState(() => _photo = null);
    // Sayfanın başında görevin yeni durumu görünsün.
    _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_store, AccessControl.instance]),
    builder: (context, _) {
      final matches = _store
          .ticketsFor(widget.user)
          .where((t) => t.id == widget.id);
      if (matches.isEmpty) {
        return Scaffold(
          backgroundColor: AppBrand.background,
          appBar: screenAppBar('Görev Detayı'),
          body: const Center(
            child: EmptyStateView(
              icon: Icons.search_off_rounded,
              title: 'Görev bulunamadı.',
              message: 'Görev kaldırılmış ya da başka bir ekibe aktarılmış olabilir.',
            ),
          ),
        );
      }
      final ticket = matches.first;
      final canWork = canActOnTicket(
        widget.user,
        ticket,
        Permission.workOnTasks,
      );
      final returned = fieldTaskReturned(ticket);
      final actions = <Widget>[
        if (canWork && ticket.status == OperationStatus.assigned)
          OperationActionButton.filled(
            icon: Icons.play_arrow_rounded,
            label: 'Görevi Başlat',
            busy: _busy,
            onPressed: () => _start(ticket),
          ),
        if (canWork && ticket.status == OperationStatus.inProgress)
          OperationActionButton.filled(
            icon: Icons.send_outlined,
            label: 'Yönetici Onayına Gönder',
            busy: _busy,
            onPressed: () => _submit(ticket),
          ),
      ];
      final statusNotice = !widget.user.can(Permission.workOnTasks)
          ? const OperationNotice(
              icon: Icons.visibility_outlined,
              text: 'Bu rolün görev üzerinde işlem yetkisi yok.',
            )
          : ticket.status == OperationStatus.awaitingApproval
          ? OperationNotice(
              icon: Icons.hourglass_top_rounded,
              color: operationStatusColor(ticket.status),
              text: 'Yönetici onayı bekleniyor.',
            )
          : ticket.status == OperationStatus.completed
          ? OperationNotice(
              icon: Icons.task_alt_rounded,
              color: operationStatusColor(ticket.status),
              text: 'Görev tamamlandı ve yönetici tarafından onaylandı.',
            )
          : null;
      return Scaffold(
        backgroundColor: AppBrand.background,
        appBar: screenAppBar('Görev Detayı'),
        body: SafeArea(
          top: false,
          bottom: actions.isEmpty,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  OperationTicketHeader(ticket: ticket),
                  if (returned) ...[
                    const SizedBox(height: 12),
                    OperationNotice(
                      key: const ValueKey('field-return-note'),
                      icon: Icons.reply_rounded,
                      color: fieldReturnColor,
                      title: 'Yönetici düzeltme istedi',
                      text: ticket.managerNote,
                    ),
                  ],
                  if (statusNotice != null) ...[
                    const SizedBox(height: 12),
                    statusNotice,
                  ],
                  const SizedBox(height: 12),
                  OperationSection(
                    title: 'Görev Bilgileri',
                    children: operationDetailLines(ticket),
                  ),
                  if (ticket.kind == OperationKind.infrastructure) ...[
                    const SizedBox(height: 12),
                    OperationMediaSection(ticket: ticket),
                  ],
                  const SizedBox(height: 12),
                  OperationSection(
                    title: 'Süreç',
                    children: [
                      OperationProcessSteps(status: ticket.status),
                      const SizedBox(height: 16),
                      OperationInfoLine(
                        icon: Icons.groups_outlined,
                        label: 'Görevli ekip',
                        value: ticket.assignedTeam,
                      ),
                      if (ticket.staffNote.isNotEmpty)
                        OperationInfoLine(
                          icon: Icons.engineering_outlined,
                          label: 'Çalışma notunuz',
                          value: ticket.staffNote,
                        ),
                      if (ticket.managerNote.isNotEmpty && !returned)
                        OperationInfoLine(
                          icon: Icons.note_alt_outlined,
                          label: 'Yönetici notu',
                          value: ticket.managerNote,
                        ),
                    ],
                  ),
                  if (canWork &&
                      ticket.status == OperationStatus.inProgress) ...[
                    const SizedBox(height: 12),
                    OperationSection(
                      title: 'Yapılan Çalışma',
                      children: [
                        const Text(
                          'Onaya göndermeden önce yapılan işi kısaca yazın.',
                          style: TextStyle(
                            color: AppBrand.muted,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          key: const ValueKey('field-work-note'),
                          controller: _note,
                          minLines: 3,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Örn. Hasarlı taşlar değiştirildi, alan temizlendi.',
                            filled: true,
                            fillColor: AppBrand.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppBrand.fieldBorder,
                              ),
                            ),
                          ),
                        ),
                        if (ticket.kind == OperationKind.infrastructure) ...[
                          const SizedBox(height: 10),
                          _WorkPhoto(
                            photo: _photo,
                            onAdd: _busy ? null : _addPhoto,
                            onRemove: _busy
                                ? null
                                : () => setState(() => _photo = null),
                          ),
                        ],
                        const SizedBox(height: 14),
                      ],
                    ),
                  ],
                  if (ticket.kind == OperationKind.funeral) ...[
                    const SizedBox(height: 14),
                    const SampleNote(funeralSessionNote),
                  ],
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: actions.isEmpty
            ? null
            : OperationActionBar(children: actions),
      );
    },
  );
}

/// Çalışma sonrası fotoğrafı: ekleme düğmesi ya da küçük önizleme.
class _WorkPhoto extends StatelessWidget {
  const _WorkPhoto({
    required this.photo,
    required this.onAdd,
    required this.onRemove,
  });

  final Uint8List? photo;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    if (photo == null) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          key: const ValueKey('field-add-photo'),
          onPressed: onAdd,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(46),
            foregroundColor: AppBrand.primaryDark,
            side: const BorderSide(color: AppBrand.cardBorder),
          ),
          icon: const Icon(Icons.add_a_photo_outlined, size: 19),
          label: const FittedBox(
            child: Text('Çalışma sonrası fotoğraf ekle (isteğe bağlı)'),
          ),
        ),
      );
    }
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(photo, width: 84, height: 84, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Çalışma sonrası fotoğraf eklendi',
            style: TextStyle(color: AppBrand.ink, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: 'Fotoğrafı kaldır',
          onPressed: onRemove,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }
}
