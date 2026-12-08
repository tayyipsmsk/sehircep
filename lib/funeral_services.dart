import 'package:flutter/material.dart';

const _teal = Color(0xFF07575E);
const _background = Color(0xFFF7FAFA);

/// A request stored only for the current demo session.
@immutable
class FuneralRequest {
  const FuneralRequest({
    required this.id,
    required this.deceasedName,
    required this.relationship,
    required this.locationType,
    required this.locationAddress,
    required this.services,
    required this.applicantName,
    required this.phone,
    required this.notes,
    required this.tentAddress,
    required this.tentDetails,
    required this.createdAt,
  });

  final String id;
  final String deceasedName;
  final String relationship;
  final String locationType;
  final String locationAddress;
  final List<String> services;
  final String applicantName;
  final String phone;
  final String notes;
  final String tentAddress;
  final String tentDetails;
  final DateTime createdAt;
}

class FuneralServicesScreen extends StatefulWidget {
  const FuneralServicesScreen({
    super.key,
    required this.onSubmit,
    this.showAnnouncements = false,
  });

  final ValueChanged<FuneralRequest> onSubmit;
  final bool showAnnouncements;

  @override
  State<FuneralServicesScreen> createState() => _FuneralServicesScreenState();
}

class _FuneralServicesScreenState extends State<FuneralServicesScreen> {
  static const _services = [
    'Cenaze nakil aracı',
    'Gasilhane & yıkama hizmeti',
    'Defin işlemi / mezar yeri',
    'Taziye çadırı & sandalyesi',
  ];

  final _formKey = GlobalKey<FormState>();
  final _deceasedController = TextEditingController();
  final _addressController = TextEditingController();
  final _applicantController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _tentAddressController = TextEditingController();
  final _tentDetailsController = TextEditingController();
  final _searchController = TextEditingController();
  final _selectedServices = <String>{};
  String? _relationship;
  String? _locationType;
  String _dateFilter = 'Bugün';
  String _search = '';
  int _tab = 0;
  bool _serviceError = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.showAnnouncements ? 1 : 0;
  }

  @override
  void dispose() {
    _deceasedController.dispose();
    _addressController.dispose();
    _applicantController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _tentAddressController.dispose();
    _tentDetailsController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Bu alan zorunludur.' : null;

  void _later(String what) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what henüz bağlantılı değil.')));
  }

  Future<void> _reviewRequest() async {
    FocusScope.of(context).unfocus();
    final fieldsValid = _formKey.currentState!.validate();
    setState(() => _serviceError = _selectedServices.isEmpty);
    if (!fieldsValid || _selectedServices.isEmpty) {
      if (_selectedServices.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('En az bir hizmet seçin.')),
        );
      }
      return;
    }

    final request = FuneralRequest(
      id: 'CNZ-${DateTime.now().microsecondsSinceEpoch}',
      deceasedName: _deceasedController.text.trim(),
      relationship: _relationship!,
      locationType: _locationType!,
      locationAddress: _addressController.text.trim(),
      services: List.unmodifiable(_services.where(_selectedServices.contains)),
      applicantName: _applicantController.text.trim(),
      phone: _phoneController.text.trim(),
      notes: _notesController.text.trim(),
      tentAddress: _selectedServices.contains(_services.last)
          ? _tentAddressController.text.trim()
          : '',
      tentDetails: _selectedServices.contains(_services.last)
          ? _tentDetailsController.text.trim()
          : '',
      createdAt: DateTime.now(),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Talep özeti'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryItem('Vefat eden', request.deceasedName),
              _SummaryItem('Yakınlık derecesi', request.relationship),
              _SummaryItem(
                'Bulunduğu yer',
                '${request.locationType} · ${request.locationAddress}',
              ),
              _SummaryItem(
                'Talep edilen hizmetler',
                request.services.join('\n'),
              ),
              if (request.tentAddress.isNotEmpty)
                _SummaryItem('Taziye adresi', request.tentAddress),
              if (request.tentDetails.isNotEmpty)
                _SummaryItem('Taziye bilgisi', request.tentDetails),
              _SummaryItem('Başvuran', request.applicantName),
              _SummaryItem('Telefon', request.phone),
              if (request.notes.isNotEmpty)
                _SummaryItem('Zaman / not', request.notes),
              const SizedBox(height: 8),
              const Text(
                'Demo: Talep yalnızca bu oturumda görüntülenir, belediyeye gönderilmez.',
                style: TextStyle(fontSize: 12, color: Color(0xFF627576)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Düzenle'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    widget.onSubmit(request);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        titleSpacing: 0,
        title: const Text(
          'Cenaze, Defin & Vefat Hizmeti',
          maxLines: 2,
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'ŞEHİR',
                style: TextStyle(color: _teal, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Cenaze nakli, gasilhane, defin ve taziye desteği için başvuru oluşturabilir veya ilanları inceleyebilirsiniz.',
                        style: TextStyle(
                          color: Color(0xFF526A6C),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _HotlineCard(
                        onCall: () => _later('Cenaze hizmetleri hattı'),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _TabButton(
                              label: 'Cenaze & Defin Talebi',
                              selected: _tab == 0,
                              onTap: () => setState(() => _tab = 0),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _TabButton(
                              label: 'Vefat İlanları',
                              selected: _tab == 1,
                              onTap: () => setState(() => _tab = 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: _tab == 0 ? _buildForm() : _buildAnnouncements(),
                ),
                if (_tab == 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _reviewRequest,
                        style: FilledButton.styleFrom(backgroundColor: _teal),
                        child: const Text('Talep Oluştur'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() => Form(
    key: _formKey,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle('Vefat eden kişi bilgileri'),
          const SizedBox(height: 10),
          TextFormField(
            controller: _deceasedController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Vefat edenin adı soyadı *',
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _relationship,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Yakınlık derecesi *'),
            items: const [
              DropdownMenuItem(value: 'Eşi', child: Text('Eşi')),
              DropdownMenuItem(value: 'Çocuğu', child: Text('Çocuğu')),
              DropdownMenuItem(
                value: 'Anne/Babası',
                child: Text('Anne/Babası'),
              ),
              DropdownMenuItem(value: 'Kardeşi', child: Text('Kardeşi')),
              DropdownMenuItem(
                value: 'Yakını / Yetkili',
                child: Text('Yakını / Yetkili'),
              ),
            ],
            validator: _required,
            onChanged: (value) => setState(() => _relationship = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _locationType,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Bulunduğu yer *'),
            items: const [
              DropdownMenuItem(value: 'Ev adresi', child: Text('Ev adresi')),
              DropdownMenuItem(value: 'Hastane', child: Text('Hastane')),
              DropdownMenuItem(value: 'Diğer', child: Text('Diğer')),
            ],
            validator: _required,
            onChanged: (value) => setState(() => _locationType = value),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Adres veya kurum bilgisi *',
            ),
            validator: _required,
          ),
          const SizedBox(height: 22),
          const _SectionTitle('Talep edilen hizmetler'),
          const SizedBox(height: 4),
          for (final service in _services)
            CheckboxListTile(
              value: _selectedServices.contains(service),
              title: Text(service),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              dense: true,
              onChanged: (selected) => setState(() {
                if (selected == true) {
                  _selectedServices.add(service);
                  _serviceError = false;
                } else {
                  _selectedServices.remove(service);
                }
              }),
            ),
          if (_serviceError)
            const Text(
              'En az bir hizmet seçin.',
              style: TextStyle(color: Color(0xFFB3261E), fontSize: 12),
            ),
          if (_selectedServices.contains(_services.last)) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: _tentAddressController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Taziye çadırı adresi *',
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tentDetailsController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tahmini kişi / alan bilgisi',
              ),
            ),
          ],
          const SizedBox(height: 22),
          const _SectionTitle('İletişim ve zaman'),
          const SizedBox(height: 10),
          TextFormField(
            controller: _applicantController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Başvuran adı soyadı *',
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Telefon numarası *'),
            validator: (value) {
              if (_required(value) != null) return 'Telefon numarası girin.';
              final digits = value!.replaceAll(RegExp(r'[^0-9]'), '');
              return digits.length >= 10 && digits.length <= 15
                  ? null
                  : 'Geçerli bir telefon numarası girin.';
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Tercih edilen zaman / not',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildAnnouncements() {
    final examples = <_Announcement>[
      const _Announcement(
        name: 'Örnek ilan 1',
        district: 'Merkez Mahallesi',
        prayer: 'İkindi namazı · Merkez Camii',
        cemetery: 'Merkez Mezarlığı',
        date: 'Bugün',
      ),
      const _Announcement(
        name: 'Örnek ilan 2',
        district: 'Güven Mahallesi',
        prayer: 'Öğle namazı · Mahalle Camii',
        cemetery: 'Şehir Mezarlığı',
        date: 'Dün',
      ),
    ];
    final query = _search.trim().toLowerCase();
    final filtered = examples
        .where(
          (item) =>
              item.date == _dateFilter &&
              (query.isEmpty ||
                  '${item.name} ${item.district}'.toLowerCase().contains(
                    query,
                  )),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
      children: [
        const Text(
          'Örnek ilanlar gösterilmektedir.',
          style: TextStyle(color: Color(0xFF627576), fontSize: 12),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _dateFilter,
          decoration: const InputDecoration(
            labelText: 'Tarih',
            prefixIcon: Icon(Icons.calendar_today_outlined),
          ),
          items: const [
            DropdownMenuItem(value: 'Bugün', child: Text('Bugün')),
            DropdownMenuItem(value: 'Dün', child: Text('Dün')),
          ],
          onChanged: (value) => setState(() => _dateFilter = value ?? 'Bugün'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(
            labelText: 'Mahalle veya isim ara',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Bu ölçütlere uygun örnek ilan bulunamadı.',
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final item in filtered)
            _AnnouncementCard(
              item: item,
              onDirections: () => _later('Yol tarifi'),
              onShare: () => _later('Paylaşım'),
            ),
      ],
    );
  }
}

class _HotlineCard extends StatelessWidget {
  const _HotlineCard({required this.onCall});
  final VoidCallback onCall;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFE2F0ED),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Icons.phone_outlined, color: _teal),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cenaze Hizmetleri Hattı',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 3),
              Text(
                'Telefon numarası henüz tanımlanmadı',
                style: TextStyle(fontSize: 11, color: Color(0xFF526A6C)),
              ),
            ],
          ),
        ),
        TextButton(onPressed: onCall, child: const Text('Ara')),
      ],
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? _teal : const Color(0xFFECEFEF),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF314746),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
  );
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
        const SizedBox(height: 3),
        Text(value),
      ],
    ),
  );
}

class _Announcement {
  const _Announcement({
    required this.name,
    required this.district,
    required this.prayer,
    required this.cemetery,
    required this.date,
  });
  final String name;
  final String district;
  final String prayer;
  final String cemetery;
  final String date;
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    required this.onDirections,
    required this.onShare,
  });
  final _Announcement item;
  final VoidCallback onDirections;
  final VoidCallback onShare;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFDCE5E4)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(item.district, style: const TextStyle(color: Color(0xFF627576))),
        const Divider(height: 22),
        Text('Cenaze namazı: ${item.prayer}'),
        const SizedBox(height: 5),
        Text('Defin yeri: ${item.cemetery}'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDirections,
                icon: const Icon(Icons.near_me_outlined, size: 18),
                label: const FittedBox(child: Text('Yol Tarifi')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const FittedBox(child: Text('Paylaş')),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
