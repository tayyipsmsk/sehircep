// P-14.3 – Vefat Bildir ve program

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/funeral/death_notice_detail.dart';
import 'package:sehircep/screens/funeral/funeral_plan_fields.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/screens/funeral/notice_card.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

/// Vefat bildirimi: kişinin adı ve cenaze programı girilir, duyuru önizlenip
/// yayımlanır.
class DeathNoticeFormScreen extends StatefulWidget {
  const DeathNoticeFormScreen({super.key});

  @override
  State<DeathNoticeFormScreen> createState() => _DeathNoticeFormScreenState();
}

class _DeathNoticeFormScreenState extends State<DeathNoticeFormScreen> {
  static const _stepLabels = ['Bilgiler', 'Önizleme'];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _condolenceController = TextEditingController();
  final _plan = FuneralPlanController();

  /// Cenaze programı belli mi? Seçim yapılana kadar `null`.
  bool? _planKnown;
  bool _showChoiceError = false;

  /// Göndermeden önce önizlenen duyuru; bilgi adımında `null`.
  DeathNoticeDraft? _preview;

  /// Duyuru gönderilirken düğme kapalıdır.
  bool _sending = false;

  @override
  void dispose() {
    _nameController.dispose();
    _condolenceController.dispose();
    _plan.dispose();
    super.dispose();
  }

  String? _validName(String? value) =>
      (value ?? '').trim().length < 2 ? 'Ad ve soyadı girin.' : null;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    final nameValid = _formKey.currentState!.validate();
    final known = _planKnown;
    final plan = (known ?? false) ? _plan.validate() : null;
    if (!nameValid || known == null || (known && plan == null)) {
      setState(() => _showChoiceError = known == null);
      _showMessage('Eksik bilgileri tamamlayın.');
      return;
    }
    // Eksik bilgi uyarısı önizlemeyi kapatmasın.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(
      () => _preview = DeathNoticeDraft(
        name: _nameController.text.trim(),
        plan: plan,
        condolence: _condolenceController.text.trim(),
      ),
    );
  }

  Future<void> _publish(DeathNoticeDraft notice) async {
    final ownerId = SessionStore.instance.user?.id;
    if (_sending || ownerId == null) return;
    setState(() => _sending = true);
    final String id;
    try {
      id = await DeathNoticeRepository.instance.create(
        notice,
        ownerId: ownerId,
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _sending = false);
      _showMessage(failure.message);
      return;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final openNotice = await showDialog<bool>(
      context: context,
      builder: (context) => _PublishedDialog(planKnown: notice.plan != null),
    );
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (openNotice ?? false) {
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DeathNoticeDetailScreen(noticeId: id),
        ),
      );
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return PopScope(
      // Önizlemeden geri dönünce bilgiler düzeltilebilir.
      canPop: preview == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_sending) setState(() => _preview = null);
      },
      child: Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          leading: IconButton(
            tooltip: 'Geri',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Vefat Bildir',
            style: TextStyle(
              color: AppBrand.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                // Ekran dışında kalan alanlar da denetlensin diye ListView
                // kullanılmaz; anahtar, her adımı sayfanın başından açar.
                child: SingleChildScrollView(
                  key: ValueKey(preview == null),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StepProgress(
                        step: preview == null ? 0 : 1,
                        labels: _stepLabels,
                      ),
                      const SizedBox(height: 22),
                      if (preview == null)
                        ..._detailsStep()
                      else
                        ..._previewStep(preview),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _sending
                    ? null
                    : preview == null
                    ? _continue
                    : () => _publish(preview),
                style: FilledButton.styleFrom(
                  backgroundColor: funeralTeal,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: _sending
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(preview == null ? 'Devam Et' : 'Duyuruyu Yayımla'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppBrand.ink,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(color: AppBrand.muted, height: 1.35),
        ),
      ],
    ),
  );

  List<Widget> _detailsStep() => [
    _heading(
      'Vefat Eden Kişi',
      'Başınız sağ olsun. Bilgiler, yakınlarınızın göreceği cenaze duyurusunda '
          'yer alır.',
    ),
    TextFormField(
      controller: _nameController,
      inputFormatters: [LengthLimitingTextInputFormatter(80)],
      textCapitalization: TextCapitalization.words,
      decoration: funeralInputDecoration('Vefat edenin adı soyadı *'),
      validator: _validName,
    ),
    const SizedBox(height: 22),
    const FuneralFieldLabel('Namazın saati ve yeri belli mi? *'),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (known, label) in [(true, 'Belli'), (false, 'Henüz değil')])
          AppChoiceChip(
            label: label,
            selected: _planKnown == known,
            onSelected: () => setState(() => _planKnown = known),
          ),
      ],
    ),
    FuneralFieldError(
      _showChoiceError && _planKnown == null ? 'Lütfen bir seçim yapın.' : null,
    ),
    const SizedBox(height: 20),
    if (_planKnown ?? false) ...[
      FuneralPlanFields(controller: _plan),
      const SizedBox(height: 12),
    ],
    if (_planKnown == false) ...[
      const _NoteRows([
        (
          Icons.update_rounded,
          'Duyuru şimdi yayımlanır. Namazın saati ve yeri belli olunca duyurunuzu '
              'açıp programı siz eklersiniz.',
        ),
      ]),
      const SizedBox(height: 20),
    ],
    CondolenceField(controller: _condolenceController),
  ];

  List<Widget> _previewStep(DeathNoticeDraft notice) => [
    _heading(
      'Duyurunuz böyle görünecek',
      'Bilgileri kontrol edin; düzeltmek için geri dönebilirsiniz.',
    ),
    NoticeCard(notice, now: DateTime.now(), preview: true),
    const SizedBox(height: 14),
    _NoteRows([
      const (
        Icons.public_rounded,
        'Duyuru hemen yayımlanır ve $noticesTitle ekranında herkese açık olur.',
      ),
      const (
        Icons.lock_outline_rounded,
        'Adınız ve telefonunuz duyuruda görünmez.',
      ),
      notice.plan == null
          ? const (
              Icons.update_rounded,
              'Program belli olunca duyuruya siz eklersiniz.',
            )
          : const (
              Icons.location_on_outlined,
              'Defin sonrası mezar yerini haritada siz işaretlersiniz.',
            ),
    ]),
  ];
}

/// Simgeli kısa açıklama satırları.
class _NoteRows extends StatelessWidget {
  const _NoteRows(this.rows);

  final List<(IconData, String)> rows;

  @override
  Widget build(BuildContext context) => AppPanel(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    child: Column(
      children: [
        for (final (icon, text) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: funeralTeal),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: AppBrand.ink,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.labels});

  final int step;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: i <= step ? funeralTeal : AppBrand.cardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            CircleAvatar(
              radius: 12,
              backgroundColor: i <= step ? funeralTeal : AppBrand.cardBorder,
              child: i < step
                  ? const Icon(Icons.check, color: Colors.white, size: 15)
                  : Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: i == step ? Colors.white : AppBrand.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Text(
                labels[i],
                textAlign: i == 0
                    ? TextAlign.left
                    : i < labels.length - 1
                    ? TextAlign.center
                    : TextAlign.right,
                style: TextStyle(
                  fontSize: 11.5,
                  color: i <= step ? AppBrand.ink : AppBrand.muted,
                  fontWeight: i == step ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// Yayımlandıktan sonraki bilgi; `true`, duyuruyu açmak istendiğini belirtir.
class _PublishedDialog extends StatelessWidget {
  const _PublishedDialog({required this.planKnown});

  final bool planKnown;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppBrand.card,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    icon: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: reportStatusColor('Çözüldü').withValues(alpha: .14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.check_rounded,
        color: reportStatusColor('Çözüldü'),
        size: 32,
      ),
    ),
    title: const Text(
      'Duyurunuz yayımlandı',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppBrand.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    content: Text(
      planKnown
          ? 'Duyuruyu yakınlarınızla paylaşabilirsiniz. Defin sonrası Cenaze '
                'Hizmetleri ekranından duyurunuzu açıp mezar yerini haritada '
                'işaretleyin.'
          : 'Namazın saati ve yeri belli olunca Cenaze Hizmetleri ekranından '
                'duyurunuzu açıp programı ekleyin.',
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppBrand.muted, height: 1.35),
    ),
    actionsAlignment: MainAxisAlignment.center,
    actionsOverflowDirection: VerticalDirection.up,
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Tamam'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: funeralTeal),
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Duyurumu Aç'),
      ),
    ],
  );
}
