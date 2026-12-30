// P-14.3 – Vefat Bildir ve program

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:sehircep/core/date_texts.dart';
import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/funeral_plan.dart';
import 'package:sehircep/repositories/cemetery_repository.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/state_views.dart';

/// Cenaze programı alanlarının bilgileri. Vefat bildirirken ve programı
/// sonradan eklerken aynı alanlar kullanılır.
class FuneralPlanController extends ChangeNotifier {
  FuneralPlanController({this.initial, this.reportedAt})
    : _day = initial?.at,
      _time = initial == null ? null : TimeOfDay.fromDateTime(initial.at),
      _prayer = initial?.prayer,
      _cemeteryId = initial?.cemetery.id,
      mosque = TextEditingController(text: initial?.mosque) {
    mosque.addListener(notifyListeners);
  }

  /// Daha önce kaydedilen program.
  final FuneralPlan? initial;

  /// Programı sonradan eklenen duyurunun bildirildiği tarih. O günden sonraki
  /// geçmiş saatler de girilebilir; namaz kılındıktan sonra eklenebilir.
  final DateTime? reportedAt;
  final TextEditingController mosque;

  DateTime? _day;
  TimeOfDay? _time;
  String? _prayer;
  String? _cemeteryId;
  List<Cemetery>? _cemeteries;
  String? _loadError;
  bool _showErrors = false;
  bool _disposed = false;

  DateTime? get day => _day;
  TimeOfDay? get time => _time;
  String? get prayer => _prayer;
  String? get cemeteryId => _cemeteryId;

  /// Mezarlıklar; yüklenene kadar `null`.
  List<Cemetery>? get cemeteries => _cemeteries;
  String? get loadError => _loadError;

  /// Eksik alanların uyarıları ilk denemeden sonra görünür.
  bool get showErrors => _showErrors;

  void _set(VoidCallback change) {
    change();
    if (!_disposed) notifyListeners();
  }

  set day(DateTime? value) => _set(() => _day = value);
  set time(TimeOfDay? value) => _set(() => _time = value);
  set prayer(String? value) => _set(() => _prayer = value);
  set cemeteryId(String? value) => _set(() => _cemeteryId = value);

  Future<void> loadCemeteries() async {
    if (_cemeteries != null) return;
    if (_loadError != null) _set(() => _loadError = null);
    try {
      final cemeteries = await CemeteryRepository.instance.fetchCemeteries();
      _set(() => _cemeteries = cemeteries);
    } on AppFailure catch (failure) {
      _set(() => _loadError = failure.message);
    }
  }

  DateTime? get _at {
    final (day, time) = (_day, _time);
    if (day == null || time == null) return null;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  /// Gün ve saatle ilgili hata; sorun yoksa `null`.
  String? get timeError {
    final at = _at;
    if (at == null) return 'Gün ve saati seçin.';
    if (reportedAt == null && at.isBefore(DateTime.now())) {
      return 'Geçmiş bir saat seçtiniz.';
    }
    return null;
  }

  String? get mosqueError =>
      mosque.text.trim().length < 2 ? 'Cami adını girin.' : null;

  Cemetery? get _cemetery {
    for (final cemetery in _cemeteries ?? const <Cemetery>[]) {
      if (cemetery.id == _cemeteryId) return cemetery;
    }
    return null;
  }

  /// Bütün alanlar doluysa program; eksik varsa uyarılar açılır ve `null`
  /// döner.
  FuneralPlan? validate() {
    _set(() => _showErrors = true);
    return value;
  }

  FuneralPlan? get value {
    final (at, prayer, cemetery) = (_at, _prayer, _cemetery);
    if (at == null ||
        prayer == null ||
        cemetery == null ||
        timeError != null ||
        mosqueError != null) {
      return null;
    }
    return FuneralPlan(
      at: at,
      prayer: prayer,
      mosque: mosque.text.trim(),
      cemetery: cemetery,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    mosque.dispose();
    super.dispose();
  }
}

/// Programın alanları: gün, saat, namaz vakti, cami ve mezarlık.
class FuneralPlanFields extends StatefulWidget {
  const FuneralPlanFields({super.key, required this.controller});

  final FuneralPlanController controller;

  @override
  State<FuneralPlanFields> createState() => _FuneralPlanFieldsState();
}

class _FuneralPlanFieldsState extends State<FuneralPlanFields> {
  FuneralPlanController get _plan => widget.controller;

  @override
  void initState() {
    super.initState();
    _plan.loadCemeteries();
  }

  Future<void> _pickDay() async {
    final picked = await _pickFuneralDay(
      context,
      current: _plan.day,
      first: _plan.reportedAt,
    );
    if (picked != null && mounted) _plan.day = picked;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _plan.time ?? const TimeOfDay(hour: 13, minute: 0),
      helpText: 'Saat seçin',
    );
    if (picked != null && mounted) _plan.time = picked;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _plan,
    builder: (context, _) {
      final time = _plan.time;
      final cemeteries = _plan.cemeteries;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FuneralFieldLabel('Cenaze namazı'),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FuneralPickerTile(
                    key: const ValueKey('plan-day'),
                    icon: Icons.event_outlined,
                    text: _plan.day == null
                        ? 'Gün seçin'
                        : longDate(_plan.day!),
                    filled: _plan.day != null,
                    onTap: _pickDay,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FuneralPickerTile(
                    key: const ValueKey('plan-time'),
                    icon: Icons.schedule_rounded,
                    text: time == null
                        ? 'Saat seçin'
                        : clockTime(DateTime(0, 1, 1, time.hour, time.minute)),
                    filled: time != null,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
          ),
          _error(_plan.timeError),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final prayer in funeralPrayers)
                AppChoiceChip(
                  label: prayer,
                  selected: _plan.prayer == prayer,
                  onSelected: () => _plan.prayer = prayer,
                ),
            ],
          ),
          _error(_plan.prayer == null ? 'Namaz vaktini seçin.' : null),
          const SizedBox(height: 16),
          TextField(
            controller: _plan.mosque,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(120)],
            decoration: funeralInputDecoration('Cami *').copyWith(
              prefixIcon: const Icon(Icons.mosque_outlined),
              errorText: _plan.showErrors ? _plan.mosqueError : null,
            ),
          ),
          const SizedBox(height: 20),
          const FuneralFieldLabel('Defin yeri'),
          if (_plan.loadError case final message?)
            ErrorBanner(message: message, onRetry: _plan.loadCemeteries)
          else if (cemeteries == null)
            const LoadingView(message: 'Mezarlıklar yükleniyor…')
          else ...[
            for (final cemetery in cemeteries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CemeteryTile(
                  cemetery: cemetery,
                  selected: cemetery.id == _plan.cemeteryId,
                  onTap: () => _plan.cemeteryId = cemetery.id,
                ),
              ),
            _error(_plan.cemeteryId == null ? 'Mezarlığı seçin.' : null),
          ],
        ],
      );
    },
  );

  Widget _error(String? message) =>
      FuneralFieldError(_plan.showErrors ? message : null);
}

/// [first] gününden (verilmezse bugünden) başlayıp 30 gün sonrasına kadar gün
/// seçimi.
Future<DateTime?> _pickFuneralDay(
  BuildContext context, {
  DateTime? current,
  DateTime? first,
}) {
  final now = DateTime.now();
  final from = first ?? now;
  final firstDay = DateTime(from.year, from.month, from.day);
  final day = current ?? now;
  return showDatePicker(
    context: context,
    initialDate: day.isBefore(firstDay) ? firstDay : day,
    firstDate: firstDay,
    lastDate: DateTime(now.year, now.month, now.day + 30),
    helpText: 'Gün seçin',
  );
}

InputDecoration funeralInputDecoration(String label, {String? hint}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      filled: true,
      fillColor: AppBrand.card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppBrand.cardBorder),
      ),
    );

/// Taziye adresi; isteğe bağlıdır ve duyuruda görünür.
class CondolenceField extends StatelessWidget {
  const CondolenceField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    inputFormatters: [LengthLimitingTextInputFormatter(200)],
    decoration: funeralInputDecoration(
      'Taziye adresi (isteğe bağlı)',
      hint: 'Mahalle, sokak ve bina no',
    ),
  );
}

/// Alan grubunun başlığı.
class FuneralFieldLabel extends StatelessWidget {
  const FuneralFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        color: AppBrand.ink,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// Alanın altındaki uyarı; [message] `null` ise yer kaplamaz.
class FuneralFieldError extends StatelessWidget {
  const FuneralFieldError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            message!,
            style: const TextStyle(color: Color(0xFFB3261E), fontSize: 12),
          ),
        );
}

/// Gün ve saat seçimini açan kutu.
class FuneralPickerTile extends StatelessWidget {
  const FuneralPickerTile({
    super.key,
    required this.icon,
    required this.text,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _TappableCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppBrand.primaryDark),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: filled ? AppBrand.ink : AppBrand.muted,
              fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _CemeteryTile extends StatelessWidget {
  const _CemeteryTile({
    required this.cemetery,
    required this.selected,
    required this.onTap,
  });

  final Cemetery cemetery;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: _TappableCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.check_circle
                : Icons.radio_button_unchecked_rounded,
            color: selected ? AppBrand.primaryDark : AppBrand.fieldBorder,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cemetery.name,
                  style: const TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (cemetery.address.isNotEmpty)
                  Text(
                    cemetery.address,
                    style: const TextStyle(
                      color: AppBrand.muted,
                      fontSize: 12.5,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TappableCard extends StatelessWidget {
  const _TappableCard({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppBrand.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppBrand.cardBorder),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    ),
  );
}
