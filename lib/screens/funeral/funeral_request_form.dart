import 'package:flutter/material.dart';

import 'package:sehircep/core/theme/app_brand.dart';
import 'package:sehircep/models/funeral_request.dart';
import 'package:sehircep/providers/session_store.dart';
import 'package:sehircep/screens/citizen/my_requests_screen.dart';
import 'package:sehircep/screens/funeral/funeral_widgets.dart';
import 'package:sehircep/widgets/app_surfaces.dart';
import 'package:sehircep/widgets/report_status_chip.dart';

/// Cenaze ve defin talebi: vefat eden kişi, hizmetler, iletişim ve onay.
class FuneralRequestFormScreen extends StatefulWidget {
  const FuneralRequestFormScreen({super.key, required this.onSubmit});

  final ValueChanged<FuneralRequest> onSubmit;

  @override
  State<FuneralRequestFormScreen> createState() =>
      _FuneralRequestFormScreenState();
}

class _FuneralRequestFormScreenState extends State<FuneralRequestFormScreen> {
  static const _services = <(String, IconData, String)>[
    (
      'Cenaze nakil aracı',
      Icons.airport_shuttle_outlined,
      'Evden veya hastaneden camiye ve mezarlığa nakil',
    ),
    (
      'Defin işlemi / mezar yeri',
      Icons.landscape_outlined,
      'Mezar yeri tahsisi ve defin işlemleri',
    ),
    (
      'Taziye çadırı & sandalyesi',
      Icons.festival_outlined,
      'Taziye için çadır, masa ve sandalye kurulumu',
    ),
  ];
  static const _tentService = 'Taziye çadırı & sandalyesi';
  static const _relationships = [
    'Eşi',
    'Çocuğu',
    'Anne/Babası',
    'Kardeşi',
    'Yakını / Yetkili',
  ];
  static const _locations = <(String, IconData)>[
    ('Ev adresi', Icons.home_outlined),
    ('Hastane', Icons.local_hospital_outlined),
    ('Diğer', Icons.place_outlined),
  ];
  static const _stepLabels = ['Vefat Eden', 'Hizmetler', 'İletişim'];

  final _formKey = GlobalKey<FormState>();
  final _deceasedController = TextEditingController();
  final _addressController = TextEditingController();
  final _applicantController = TextEditingController(
    text: SessionStore.instance.user?.name ?? '',
  );
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _tentAddressController = TextEditingController();
  final _tentDetailsController = TextEditingController();
  final _selectedServices = <String>{};
  String? _relationship;
  String? _locationType;
  bool _publishNotice = false;
  bool _showChoiceErrors = false;
  bool _saved = false;
  int _step = 0;

  bool get _tentSelected => _selectedServices.contains(_tentService);

  @override
  void dispose() {
    _deceasedController.dispose();
    _addressController.dispose();
    _applicantController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _tentAddressController.dispose();
    _tentDetailsController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Bu alan zorunludur.' : null;

  String? _phone(String? value) {
    if (_required(value) != null) return 'Telefon numarası girin.';
    final digits = value!.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 10 && digits.length <= 15
        ? null
        : 'Geçerli bir telefon numarası girin.';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    final fieldsValid = _formKey.currentState!.validate();
    if (_step == 0) {
      if (!fieldsValid || _relationship == null || _locationType == null) {
        setState(() => _showChoiceErrors = true);
        return;
      }
    } else if (_step == 1) {
      if (_selectedServices.isEmpty) {
        setState(() => _showChoiceErrors = true);
        _showMessage('En az bir hizmet seçin.');
        return;
      }
      if (!fieldsValid) return;
    } else {
      if (fieldsValid) await _submit();
      return;
    }
    setState(() {
      _step++;
      _showChoiceErrors = false;
    });
  }

  String _newCode(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    final suffix = (now.millisecondsSinceEpoch % 10000).toString().padLeft(
      4,
      '0',
    );
    return 'CNZ-${two(now.year % 100)}${two(now.month)}${two(now.day)}-$suffix';
  }

  Future<void> _submit() async {
    if (_saved) return;
    final now = DateTime.now();
    widget.onSubmit(
      FuneralRequest(
        id: _newCode(now),
        ownerId: SessionStore.instance.user?.id ?? '',
        deceasedName: _deceasedController.text.trim(),
        relationship: _relationship!,
        locationType: _locationType!,
        locationAddress: _addressController.text.trim(),
        services: List.unmodifiable(
          _services.map((s) => s.$1).where(_selectedServices.contains),
        ),
        applicantName: _applicantController.text.trim(),
        phone: _phoneController.text.trim(),
        notes: _notesController.text.trim(),
        tentAddress: _tentSelected ? _tentAddressController.text.trim() : '',
        tentDetails: _tentSelected ? _tentDetailsController.text.trim() : '',
        publishNotice: _publishNotice,
        createdAt: now,
      ),
    );
    setState(() => _saved = true);
    final openRequests = await showDialog<bool>(
      context: context,
      builder: (context) => const _RequestSentDialog(),
    );
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (openRequests ?? false) {
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const MyRequestsScreen(initialTab: 1),
        ),
      );
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _step > 0) setState(() => _step--);
      },
      child: Scaffold(
        backgroundColor: AppBrand.background,
        appBar: AppBar(
          backgroundColor: AppBrand.background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          leading: IconButton(
            tooltip: 'Geri',
            onPressed: _back,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Cenaze ve Defin Talebi',
            style: TextStyle(
              color: AppBrand.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    _StepProgress(step: _step, labels: _stepLabels),
                    const SizedBox(height: 22),
                    if (_step == 0) ..._deceasedStep(),
                    if (_step == 1) ..._servicesStep(),
                    if (_step == 2) ..._contactStep(),
                  ],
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
                onPressed: _saved ? null : _continue,
                style: FilledButton.styleFrom(
                  backgroundColor: funeralTeal,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(_step == 2 ? 'Talebi Gönder' : 'Devam Et'),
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

  Widget _groupLabel(String text) => Padding(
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

  Widget _choiceError(bool show) => show
      ? const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Lütfen bir seçim yapın.',
            style: TextStyle(color: Color(0xFFB3261E), fontSize: 12),
          ),
        )
      : const SizedBox.shrink();

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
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

  List<Widget> _deceasedStep() => [
    _heading(
      'Vefat Eden Kişi',
      'Ekiplerin doğru adrese yönlendirilmesi için bilgileri girin.',
    ),
    TextFormField(
      controller: _deceasedController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      decoration: _decoration('Vefat edenin adı soyadı *'),
      validator: _required,
    ),
    const SizedBox(height: 20),
    _groupLabel('Yakınlık derecesi *'),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final relationship in _relationships)
          AppChoiceChip(
            label: relationship,
            selected: _relationship == relationship,
            onSelected: () => setState(() => _relationship = relationship),
          ),
      ],
    ),
    _choiceError(_showChoiceErrors && _relationship == null),
    const SizedBox(height: 20),
    _groupLabel('Bulunduğu yer *'),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (location, icon) in _locations)
          AppChoiceChip(
            label: location,
            icon: icon,
            selected: _locationType == location,
            onSelected: () => setState(() => _locationType = location),
          ),
      ],
    ),
    _choiceError(_showChoiceErrors && _locationType == null),
    const SizedBox(height: 16),
    TextFormField(
      controller: _addressController,
      textInputAction: TextInputAction.done,
      decoration: _decoration(
        'Adres veya kurum bilgisi *',
        hint: _locationType == 'Hastane'
            ? 'Hastane adı ve servis'
            : 'Mahalle, sokak ve bina no',
      ),
      validator: _required,
    ),
  ];

  List<Widget> _servicesStep() => [
    _heading('İstenen Hizmetler', 'Birden fazla hizmet seçebilirsiniz.'),
    for (final (service, icon, description) in _services)
      _ServiceTile(
        title: service,
        icon: icon,
        description: description,
        selected: _selectedServices.contains(service),
        onTap: () => setState(() {
          if (!_selectedServices.remove(service)) {
            _selectedServices.add(service);
            _showChoiceErrors = false;
          }
        }),
      ),
    if (_showChoiceErrors && _selectedServices.isEmpty)
      const Text(
        'En az bir hizmet seçin.',
        style: TextStyle(color: Color(0xFFB3261E), fontSize: 12),
      ),
    if (_tentSelected) ...[
      const SizedBox(height: 10),
      TextFormField(
        controller: _tentAddressController,
        textInputAction: TextInputAction.next,
        decoration: _decoration('Taziye çadırı adresi *'),
        validator: _required,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _tentDetailsController,
        decoration: _decoration(
          'Tahmini kişi / alan bilgisi',
          hint: 'Ör. 50 kişi, bahçe',
        ),
      ),
    ],
  ];

  List<Widget> _contactStep() => [
    _heading(
      'İletişim ve Onay',
      'Ekipler bu bilgilerle size ulaşır. Göndermeden önce özeti kontrol '
          'edin.',
    ),
    TextFormField(
      controller: _applicantController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      decoration: _decoration('Başvuran adı soyadı *'),
      validator: _required,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      decoration: _decoration('Telefon numarası *'),
      validator: _phone,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _notesController,
      minLines: 2,
      maxLines: 4,
      decoration: _decoration(
        'Not (isteğe bağlı)',
        hint: 'Tercih ettiğiniz zaman veya eklemek istedikleriniz',
      ),
    ),
    const SizedBox(height: 14),
    AppPanel(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      child: Row(
        children: [
          const TintedIcon(Icons.feed_outlined, size: 40),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vefat ilanı yayımlansın',
                  style: TextStyle(
                    color: AppBrand.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Talebiniz onaylandığında ilan Vefat İlanları bölümünde '
                  'yayımlanır.',
                  style: TextStyle(
                    color: AppBrand.muted,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _publishNotice,
            activeTrackColor: funeralTeal,
            onChanged: (value) => setState(() => _publishNotice = value),
          ),
        ],
      ),
    ),
    const SizedBox(height: 14),
    AppPanel(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Talep özeti',
            style: TextStyle(
              color: AppBrand.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          InfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Vefat eden',
            value: _deceasedController.text.trim(),
          ),
          InfoRow(
            icon: Icons.family_restroom_outlined,
            label: 'Yakınlık',
            value: _relationship ?? '',
          ),
          InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Bulunduğu yer',
            value: '$_locationType · ${_addressController.text.trim()}',
          ),
          InfoRow(
            icon: Icons.checklist_rounded,
            label: 'Hizmetler',
            value: _services
                .map((s) => s.$1)
                .where(_selectedServices.contains)
                .join('\n'),
          ),
          if (_tentSelected)
            InfoRow(
              icon: Icons.festival_outlined,
              label: 'Taziye adresi',
              value: _tentAddressController.text.trim(),
            ),
        ],
      ),
    ),
  ];
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.title,
    required this.icon,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppBrand.softTint : AppBrand.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? funeralTeal : AppBrand.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected ? funeralTeal : AppBrand.softTint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? Colors.white : funeralTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppBrand.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: const TextStyle(
                          color: AppBrand.muted,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? funeralTeal : AppBrand.cardBorder,
                ),
              ],
            ),
          ),
        ),
      ),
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

/// Gönderim sonrası onay; `true` İşlemlerim'e geçilmek istendiğini belirtir.
class _RequestSentDialog extends StatelessWidget {
  const _RequestSentDialog();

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
      'Talebiniz alındı',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppBrand.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    content: const Text(
      'Talebiniz Cenaze Hizmetleri birimine iletildi. Durumunu İşlemlerim '
      'ekranından takip edebilirsiniz. Acil durumlarda Cenaze Hizmetleri '
      'Hattı’nı arayın.',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppBrand.muted, height: 1.35),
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
        child: const Text('İşlemlerime Git'),
      ),
    ],
  );
}
