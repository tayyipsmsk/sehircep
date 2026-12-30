// P-14.3 – Vefat Bildir ve program

import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/repositories/death_notice_repository.dart';
import 'package:sehircep/screens/funeral/funeral_plan_fields.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';

/// Yayımlanan duyuruya cenaze programını ekleme ya da programı değiştirme.
class DeathNoticePlanScreen extends StatefulWidget {
  const DeathNoticePlanScreen({super.key, required this.notice});

  final DeathNotice notice;

  @override
  State<DeathNoticePlanScreen> createState() => _DeathNoticePlanScreenState();
}

class _DeathNoticePlanScreenState extends State<DeathNoticePlanScreen> {
  late final _plan = FuneralPlanController(
    initial: widget.notice.plan,
    reportedAt: widget.notice.createdAt,
  );
  late final _condolence = TextEditingController(
    text: widget.notice.condolence,
  );
  bool _saving = false;

  @override
  void dispose() {
    _plan.dispose();
    _condolence.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final plan = _plan.validate();
    if (plan == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Programdaki eksik bilgileri tamamlayın.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await DeathNoticeRepository.instance.savePlan(
        widget.notice.id,
        plan,
        condolence: _condolence.text.trim(),
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Cenaze programı duyurunuza eklendi.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppBrand.background,
    appBar: screenAppBar(
      widget.notice.plan == null ? 'Programı Ekle' : 'Programı Düzenle',
    ),
    body: SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.notice.name,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Kaydettiğinizde cenaze duyurusu hemen yenilenir.',
                  style: TextStyle(color: AppBrand.muted, height: 1.35),
                ),
                const SizedBox(height: 18),
                FuneralPlanFields(controller: _plan),
                const SizedBox(height: 12),
                CondolenceField(controller: _condolence),
              ],
            ),
          ),
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: funeralTeal,
            minimumSize: const Size.fromHeight(54),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: _saving
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Text('Kaydet'),
        ),
      ),
    ),
  );
}
